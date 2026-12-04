#!/usr/bin/env python3
"""Measure a verified C++/Carbon migration on a local Linux toolchain."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import hashlib
import json
import os
import platform
import re
import shutil
import subprocess
import tempfile
import time
from collections import Counter
from collections.abc import Mapping, Sequence
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from report import MODES, VARIANTS, comparisons, table

# Four-trial crossover. Each condition occupies each position once and
# follows every other condition once within these four orders.
RUNTIME_ORDERS = (
    ("cpp_tile", "mixed_tile", "mixed_row", "cpp_row"),
    ("mixed_tile", "cpp_row", "cpp_tile", "mixed_row"),
    ("cpp_row", "mixed_row", "mixed_tile", "cpp_tile"),
    ("mixed_row", "cpp_tile", "cpp_row", "mixed_tile"),
)
SOURCES = (
    "CMakeLists.txt",
    "CheckOutput.cmake",
    "expected.txt",
    "main.cpp",
    "mandelbrot.cpp",
    "mandelbrot.hpp",
    "mandelbrot.carbon",
    "suite.cpp",
    "suite.hpp",
)
KERNEL = {"cpp": "mandelbrot.cpp", "mixed": "mandelbrot.carbon"}
TIMING = re.compile(
    r"kernel_elapsed_ns=(\d+) callbacks=(\d+) mode=(tile|row)\n"
)
STEP = re.compile(r"^\[\d+/\d+\] (.+)$", re.MULTILINE)
EXPECTED_ACTIONS = {
    "cpp": {
        "clean": [
            "C++ suite.cpp",
            "C++ main.cpp",
            "C++ mandelbrot.cpp",
            "Archive driver",
            "Link C++",
        ],
        "incremental_kernel": ["C++ mandelbrot.cpp", "Link C++"],
        "incremental_header": [
            "C++ suite.cpp",
            "C++ main.cpp",
            "Archive driver",
            "Link C++",
        ],
    },
    "mixed": {
        "clean": [
            "C++ suite.cpp",
            "Archive driver",
            "Carbon mandelbrot.carbon",
            "Link Carbon",
        ],
        "incremental_kernel": ["Carbon mandelbrot.carbon", "Link Carbon"],
        "incremental_header": [
            "C++ suite.cpp",
            "Archive driver",
            "Carbon mandelbrot.carbon",
            "Link Carbon",
        ],
    },
}
ENV = dict(
    os.environ,
    LC_ALL="C",
    NINJA_STATUS="[%f/%t] ",
    CCACHE_DISABLE="1",
    SCCACHE_DISABLE="1",
)
for key in ("CC", "CXX", "CFLAGS", "CXXFLAGS", "LDFLAGS", "CXXFLAGS_RELEASE"):
    ENV.pop(key, None)


def measure(
    argv: Sequence[str | Path], env: Mapping[str, str] = ENV
) -> tuple[int, str, str]:
    start = time.perf_counter_ns()
    proc = subprocess.run(argv, env=env, capture_output=True, text=True)
    elapsed_ns = time.perf_counter_ns() - start
    if proc.returncode:
        raise RuntimeError(
            f"{argv!r} failed with {proc.returncode}\n"
            f"{proc.stdout}{proc.stderr}"
        )
    return elapsed_ns, proc.stdout, proc.stderr


def output(*argv: str | Path) -> str:
    return measure(argv)[1].strip()


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def actions_from(stdout: str) -> list[str]:
    actions = []
    for command in STEP.findall(stdout):
        if " compile --optimize=" in command:
            action = "Carbon mandelbrot.carbon"
        elif " link --output=" in command:
            action = "Link Carbon"
        elif source := re.search(
            r" -c .*[/\\]((?:suite|main|mandelbrot)\.cpp)$", command
        ):
            action = f"C++ {source[1]}"
        elif " qc libbenchmark_driver.a " in command:
            action = "Archive driver"
        elif " -o mandelbrot_bench " in command:
            action = "Link C++"
        else:
            raise RuntimeError(f"Unexpected Ninja command: {command}")
        actions.append(action)
    return actions


def build(tree: Path, jobs: int, variant: str, phase: str) -> dict[str, Any]:
    ns, stdout, stderr = measure(("ninja", "-C", tree, "-v", "-j", str(jobs)))
    actions = actions_from(stdout)
    expected = EXPECTED_ACTIONS[variant].get(phase, [])
    if Counter(actions) != Counter(expected):
        raise RuntimeError(
            f"{variant} {phase}: {actions!r} != {expected!r}\n{stdout}{stderr}"
        )
    if not expected and "ninja: no work to do." not in stdout:
        raise RuntimeError(
            f"Ninja did not confirm the no-op state:\n{stdout}{stderr}"
        )
    return {"wall_ns": ns, "actions": actions, "commands": STEP.findall(stdout)}


def run_case(
    binary: Path,
    expected: str,
    cpu: int | None,
    mode: str,
    callback_counts: dict[str, int],
) -> dict[str, int]:
    if cpu is not None:
        previous = os.sched_getaffinity(0)
        os.sched_setaffinity(0, {cpu})
    try:
        ns, stdout, stderr = measure(
            (binary,), dict(ENV, BENCH_CALLBACK_MODE=mode)
        )
    finally:
        if cpu is not None:
            os.sched_setaffinity(0, previous)
    if stdout != expected:
        raise RuntimeError(f"{binary} produced wrong checksums:\n{stdout}")
    timing = TIMING.fullmatch(stderr)
    if not timing or not 0 < int(timing[1]) <= ns:
        raise RuntimeError(f"{binary} produced invalid timing: {stderr!r}")
    if timing[3] != mode or int(timing[2]) != callback_counts[mode]:
        raise RuntimeError(
            f"{binary} produced invalid callback metadata: {stderr!r}"
        )
    return {
        "kernel_ns": int(timing[1]),
        "process_wall_ns": ns,
        "callbacks": int(timing[2]),
    }


def binary_metadata(carbon: str | Path, binary: Path) -> dict[str, Any]:
    parts = output(carbon, "llvm", "size", "--", binary).splitlines()[1].split()
    sections = dict(zip(("text", "data", "bss"), map(int, parts[:3])))
    dynamic = output(carbon, "llvm", "readelf", "--", "-d", binary)
    return {
        "file_bytes": binary.stat().st_size,
        "sections_bytes": sections,
        "needed": re.findall(r"\(NEEDED\).*\[([^\]]+)\]", dynamic),
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--carbon",
        default="carbon",
        help="Carbon executable path or name on PATH",
    )
    parser.add_argument("--build-runs", default=7, type=int)
    parser.add_argument(
        "--runtime-runs",
        default=16,
        type=int,
        help="Number of complete four-condition runtime trials (multiple of 4)",
    )
    parser.add_argument("--jobs", default=2, type=int)
    parser.add_argument(
        "--cpu", type=int, help="Pin only runtime runs to this Linux CPU"
    )
    parser.add_argument(
        "--scratch", type=Path, help="Parent for disposable build trees"
    )
    parser.add_argument(
        "--output", type=Path, default=Path("results-callbacks.json")
    )
    args = parser.parse_args()
    if (
        args.build_runs < 3
        or args.runtime_runs < 4
        or args.runtime_runs % 4
        or args.jobs < 1
    ):
        parser.error(
            "Use at least three build trials, a positive multiple of four "
            "runtime trials, and at least one build job."
        )
    if not hasattr(os, "sched_getaffinity"):
        parser.error("This benchmark targets Linux, including WSL.")
    allowed = sorted(os.sched_getaffinity(0))
    if args.cpu is not None and args.cpu not in allowed:
        parser.error(
            f"Runtime CPU {args.cpu} is not in the allowed CPU set {allowed}."
        )
    carbon = shutil.which(os.path.expanduser(args.carbon))
    if not carbon:
        parser.error(
            "Set --carbon to the installed Carbon toolchain's bin/carbon."
        )
    carbon = os.path.abspath(
        carbon
    )  # Keep the symlink basename for carbon-busybox.
    config = json.loads(output(carbon, "config", "--json"))
    cxx = Path(config["LLVM_BINDIR"]) / "clang++"
    if not cxx.is_file():
        parser.error(f"The toolchain did not provide clang++ at {cxx}.")

    src = Path(__file__).absolute().parent
    expected = (src / "expected.txt").read_text()
    heights = []
    for line in expected.splitlines():
        match = re.fullmatch(r"\d+x(\d+) cap=\d+ checksum=\d+", line)
        if match is None:
            raise ValueError(f"Unexpected reference output: {line}")
        heights.append(int(match[1]))
    callback_counts = {"tile": len(heights), "row": sum(heights)}
    artifacts = {}
    builds = {variant: {} for variant in VARIANTS}
    runtime_trials = []
    configured = {}
    archive_pairs = []
    scratch = args.scratch.absolute() if args.scratch else None
    if scratch is not None:
        scratch.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(
        prefix="carbon-migration-", dir=scratch
    ) as root:
        work = Path(root)
        sources, trees = {}, {}
        # Untimed preflight ensures dependencies and Carbon's runtime cache are
        # ready.
        for variant in VARIANTS:
            sources[variant], trees[variant] = (
                work / variant / "src",
                work / variant / "build",
            )
            sources[variant].mkdir(parents=True)
            for name in SOURCES:
                shutil.copyfile(src / name, sources[variant] / name)
            ns, _, _ = measure(
                (
                    "cmake",
                    "-S",
                    sources[variant],
                    "-B",
                    trees[variant],
                    "-G",
                    "Ninja",
                    "-DCMAKE_BUILD_TYPE=Release",
                    "-DCMAKE_CXX_FLAGS_RELEASE=-O3 -DNDEBUG",
                    f"-DCMAKE_CXX_COMPILER={cxx}",
                    f"-DVARIANT={variant}",
                    *(
                        (f"-DCARBON_EXECUTABLE={carbon}",)
                        if variant == "mixed"
                        else ()
                    ),
                )
            )
            configured[variant] = ns
            measure(("ninja", "-C", trees[variant], "-j", str(args.jobs)))
            measure(
                ("ctest", "--test-dir", trees[variant], "--output-on-failure")
            )
        print(
            "Verified tile and row checksums and callback counts.",
            flush=True,
        )

        build_orders = []
        load_before_builds = os.getloadavg()
        for trial in range(args.build_runs):
            order = VARIANTS if trial % 2 == 0 else VARIANTS[::-1]
            build_orders.append(order)
            archive_digests = {}
            for variant in order:
                tree, variant_src = trees[variant], sources[variant]
                driver_archive = tree / "libbenchmark_driver.a"
                for name in (KERNEL[variant], "suite.hpp"):
                    shutil.copyfile(src / name, variant_src / name)
                measure(("ninja", "-C", tree, "-t", "clean"))
                for stale in (".ninja_log", ".ninja_deps"):
                    (tree / stale).unlink(missing_ok=True)
                if (
                    tree / "mandelbrot_bench"
                ).exists() or driver_archive.exists():
                    raise RuntimeError(
                        f"Build outputs remain after cleaning {tree}."
                    )

                def record(phase: str) -> None:
                    result = build(tree, args.jobs, variant, phase)
                    builds[variant].setdefault(phase, []).append(result)

                record("clean")
                archive_digests[variant] = sha256(driver_archive)
                record("noop_after_clean")
                with (variant_src / KERNEL[variant]).open("a") as source:
                    source.write("\n// Benchmark-only kernel edit.\n")
                record("incremental_kernel")
                record("noop_after_kernel")
                with (variant_src / "suite.hpp").open("a") as header:
                    header.write("\n// Benchmark-only driver interface edit.\n")
                record("incremental_header")
                record("noop_after_header")
                for mode in MODES:
                    run_case(
                        tree / "mandelbrot_bench",
                        expected,
                        args.cpu,
                        mode,
                        callback_counts,
                    )
            if archive_digests["cpp"] != archive_digests["mixed"]:
                raise RuntimeError(
                    f"Shared C++ inputs built differently: {archive_digests}"
                )
            archive_pairs.append(archive_digests)
            print(
                f"Verified build trial {trial + 1}/{args.build_runs}.",
                flush=True,
            )

        for variant in VARIANTS:
            artifacts[variant] = binary_metadata(
                carbon, trees[variant] / "mandelbrot_bench"
            )
            for mode in MODES:
                run_case(
                    trees[variant] / "mandelbrot_bench",
                    expected,
                    args.cpu,
                    mode,
                    callback_counts,
                )
        load_before_runtime = os.getloadavg()
        for trial in range(args.runtime_runs):
            order = RUNTIME_ORDERS[trial % len(RUNTIME_ORDERS)]
            samples = {}
            for condition in order:
                variant, mode = condition.split("_")
                samples[condition] = run_case(
                    trees[variant] / "mandelbrot_bench",
                    expected,
                    args.cpu,
                    mode,
                    callback_counts,
                )
            runtime_trials.append({"order": order, "samples": samples})
        load_after_runtime = os.getloadavg()

    cpuinfo = Path("/proc/cpuinfo").read_text()
    model = re.search(r"^model name\s*:\s*(.+)$", cpuinfo, re.MULTILINE)
    metadata = {
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        "platform": platform.platform(),
        "os_release": platform.freedesktop_os_release(),
        "libc": platform.libc_ver(),
        "cpu_model": model[1] if model else platform.machine(),
        "available_cpus": allowed,
        "runtime_cpu": args.cpu,
        "load_average_1_5_15min": {
            "before_builds": load_before_builds,
            "before_runtime": load_before_runtime,
            "after_runtime": load_after_runtime,
        },
        "compiler": output(cxx, "--version"),
        "carbon_config": config,
        "cmake": output("cmake", "--version").splitlines()[0],
        "ninja": output("ninja", "--version"),
        "linker": output(Path(config["LLVM_BINDIR"]) / "ld.lld", "--version"),
        "python": platform.python_version(),
        "configuration": "CMake Ninja Release; bundled Clang "
        "-std=c++17 -O3 -DNDEBUG; "
        "Carbon --optimize=speed; LLD; no LTO or -march flag",
        "build_jobs": args.jobs,
        "compiler_cache": "No cache launcher; ccache and sccache disabled",
        "carbon_runtime_cache": str(
            Path(ENV.get("XDG_CACHE_HOME", Path.home() / ".cache"))
            / "carbon_runtimes"
        ),
        "cache_policy": "Untimed per-variant preflight; "
        "warm toolchain/runtime/OS caches; "
        "no prior Ninja outputs or logs kept for each clean trial",
        "scratch_path": str(work),
        "scratch_filesystem": output("stat", "-f", "-c", "%T", work.parent),
        "sources_sha256": {name: sha256(src / name) for name in SOURCES},
        "harness_sha256": sha256(Path(__file__)),
        "report_sha256": sha256(src / "report.py"),
        "reference_sha256": sha256(src / "verify_reference.py"),
    }
    result = {
        "metadata": metadata,
        "expected_stdout": expected,
        "configure_wall_ns_excluded": configured,
        "artifacts": artifacts,
        "build_trial_orders": build_orders,
        "runtime_trials": runtime_trials,
        "shared_archive_sha256_before_edits": archive_pairs,
        "build_samples": builds,
        "expected_callback_counts": callback_counts,
    }
    result["summary_ns"] = comparisons(result)
    args.output.absolute().write_text(json.dumps(result, indent=2) + "\n")
    table(result["summary_ns"])
    print(f"Raw samples and executed Ninja commands: {args.output.absolute()}")


if __name__ == "__main__":
    main()

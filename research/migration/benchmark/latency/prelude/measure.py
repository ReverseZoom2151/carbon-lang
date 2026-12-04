#!/usr/bin/env python3
"""Compare two installed compilers and their upstream prelude benchmarks."""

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
import random
import shutil
import subprocess
import tempfile
import time
from pathlib import Path
from typing import Any

SOURCE = Path(__file__).resolve().parents[2]
FILES = (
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
ARMS = ("baseline", "candidate")


def run(*args: str | Path, cwd: Path | None = None) -> str:
    return subprocess.check_output(
        args, cwd=cwd, text=True, stderr=subprocess.STDOUT
    )


def balanced_orders(pairs: int, seed: int) -> list[tuple[str, str]]:
    if pairs < 2 or pairs % 2:
        raise ValueError("use an even number of pairs")
    orders = [ARMS, ARMS[::-1]] * (pairs // 2)
    random.Random(seed).shuffle(orders)
    return orders


def digest(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def rebuild(tree: Path) -> dict[str, float]:
    ninja_log = tree / ".ninja_log"
    with ninja_log.open() as log:
        log.seek(0, 2)
        start = time.perf_counter_ns()
        run("ninja", "-C", tree, "-j2")
        elapsed = (time.perf_counter_ns() - start) / 1e6
        actions = {}
        for line in log:
            begin, end, _, output, _ = line.rstrip().split("\t")
            key = Path(output).name
            interval = (int(begin), int(end))
            if key in actions and actions[key] != interval:
                raise RuntimeError(f"multiple actions for {output}")
            actions[key] = interval
    if actions.keys() != {"mandelbrot.carbon.o", "mandelbrot_bench"}:
        raise RuntimeError(f"unexpected kernel rebuild actions: {actions}")
    if actions["mandelbrot.carbon.o"][1] > actions["mandelbrot_bench"][0]:
        raise RuntimeError(
            f"link started before the object was available: {actions}"
        )
    if "no work to do" not in run("ninja", "-C", tree, "-j2"):
        raise RuntimeError("an immediate rebuild was not idle")
    return {"wall_ms": elapsed, **{k: b - a for k, (a, b) in actions.items()}}


def prelude(launcher: Path, path: Path) -> dict[str, Any]:
    run(
        launcher,
        "--benchmark_min_time=3x",
        f"--benchmark_out={path}",
        "--benchmark_out_format=json",
    )
    records = json.loads(path.read_text())["benchmarks"]
    if {r["name"] for r in records} != {
        "BM_PreludeCompile/" + case
        for case in (
            "Nothing",
            "SingleType",
            "ManyTypesManyImpls",
            "NonTrivialAmount",
        )
    }:
        raise ValueError("unexpected upstream benchmark cases")
    return {
        r["name"]: {
            k: r[k]
            for k in ("iterations", "real_time", "cpu_time", "time_unit")
        }
        for r in records
    }


def profile(
    compiler: Path, source: Path, tmp: Path, *compile_options: str
) -> dict[str, Any]:
    run(
        "valgrind",
        "--tool=callgrind",
        f"--callgrind-out-file={tmp}",
        compiler,
        "compile",
        *compile_options,
        source,
        cwd=source.parent,
    )
    names = {}
    calls = {}
    caller = callee = None
    instructions = None
    for line in tmp.read_text().splitlines():
        if line.startswith("summary: "):
            instructions = int(line.partition(": ")[2])
        elif line.startswith(("fn=(", "cfn=(")):
            ident, _, name = line.partition("(")[2].partition(")")
            if name.strip():
                names[ident] = name.strip()
            if line.startswith("fn="):
                caller = ident
            else:
                callee = ident
        elif line.startswith("calls="):
            if caller is None or callee is None:
                raise ValueError("Call count without a caller and callee")
            key = (caller, callee)
            calls[key] = calls.get(key, 0) + int(line[6:].split()[0])
    count = sum(
        n
        for (a, b), n in calls.items()
        if names[a].startswith("Carbon::Check::CollectCandidateImplsForQuery(")
        and names[b].startswith("Carbon::Check::ImportImpl(")
    )
    if instructions is None or count == 0:
        raise RuntimeError("unexpected Callgrind output")
    resize_calls = sum(
        n
        for (_, b), n in calls.items()
        if all(
            part in names[b] for part in ("ValueStore", "ConstantId", "Resize")
        )
    )
    return {
        "instructions": instructions,
        "import_calls_from_candidate_lookup": count,
        "constant_store_resize_calls": resize_calls,
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    for arm in ARMS:
        parser.add_argument(
            "--" + arm, type=Path, required=True, help="installed bin/carbon"
        )
        parser.add_argument(
            "--bench-" + arm,
            type=Path,
            required=True,
            help="Bazelisk --script_path launcher for the prelude benchmark",
        )
    parser.add_argument("--clang", type=Path, required=True)
    parser.add_argument(
        "--common-linker",
        type=Path,
        help="use this exact Carbon driver for both link commands",
    )
    parser.add_argument(
        "--rebuilds-only",
        action="store_true",
        help="skip the upstream benchmark and Callgrind",
    )
    parser.add_argument("--scratch", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--pairs", type=int, default=64)
    parser.add_argument("--prelude-pairs", type=int, default=24)
    parser.add_argument("--seed", type=int, default=61204)
    parser.add_argument("--cpu", type=int, default=24)
    opts = parser.parse_args()
    os.sched_setaffinity(0, {opts.cpu})
    compilers = {a: getattr(opts, a).absolute() for a in ARMS}
    benches = {a: getattr(opts, "bench_" + a).absolute() for a in ARMS}
    facts = {
        a: {"version": run(c, "version").strip(), "sha256": digest(c)}
        for a, c in compilers.items()
    }
    result = {
        "system": platform.uname()._asdict(),
        "cpu": opts.cpu,
        "seed": opts.seed,
        "compilers": facts,
        "source_sha256": {f: digest(SOURCE / f) for f in FILES},
        "rebuilds": [],
        "prelude": [],
        "callgrind": {},
        "correctness": {},
    }
    with tempfile.TemporaryDirectory(dir=opts.scratch) as root:
        base = Path(root)
        src = base / "src"
        src.mkdir()
        for f in FILES:
            shutil.copyfile(SOURCE / f, src / f)
        args = []
        if opts.common_linker:
            config = src / "CMakeLists.txt"
            cmake = config.read_text()
            original = 'COMMAND "${CARBON_EXECUTABLE}" link'
            if cmake.count(original) != 1:
                raise ValueError("the CMake linker command changed")
            config.write_text(
                cmake.replace(original, 'COMMAND "${COMPARISON_LINKER}" link')
            )
            linker = opts.common_linker.absolute()
            args.append(f"-DCOMPARISON_LINKER={linker}")
            result["common_linker"] = {
                "path": str(linker),
                "sha256": digest(linker),
            }
        trees = {a: base / a for a in ARMS}
        for a in ARMS:
            run(
                "cmake",
                "-S",
                src,
                "-B",
                trees[a],
                "-G",
                "Ninja",
                "-DVARIANT=mixed",
                "-DCMAKE_BUILD_TYPE=Release",
                "-DCMAKE_CXX_FLAGS_RELEASE=-O3 -DNDEBUG",
                f"-DCMAKE_CXX_COMPILER={opts.clang}",
                f"-DCARBON_EXECUTABLE={compilers[a]}",
                *args,
            )
            run("ninja", "-C", trees[a], "-j2")
            run("ctest", "--test-dir", trees[a], "--output-on-failure")
        for i, arms in enumerate(balanced_orders(opts.pairs, opts.seed)):
            with (src / "mandelbrot.carbon").open("a") as f:
                f.write(f"\n// Kernel edit {i}\n")
            result["rebuilds"].append(
                {"order": arms, **{a: rebuild(trees[a]) for a in arms}}
            )
        for a in ARMS:
            run("ctest", "--test-dir", trees[a], "--output-on-failure")
            result["correctness"][a] = {
                "object_sha256": digest(trees[a] / "mandelbrot.carbon.o"),
                "ctest": ["known_checksums_tile", "known_checksums_row"],
            }
        if (
            result["correctness"]["baseline"]
            != result["correctness"]["candidate"]
        ):
            raise ValueError("compiled kernels or checksums differ")
        if not opts.rebuilds_only:
            for arms in balanced_orders(opts.prelude_pairs, opts.seed + 1):
                values = {
                    a: prelude(benches[a], base / "iteration.json")
                    for a in arms
                }
                result["prelude"].append({"order": arms, **values})
            (src / "empty.carbon").write_text("fn F() {}\n")
            for a in ARMS:
                result["callgrind"][a] = profile(
                    compilers[a],
                    src / "empty.carbon",
                    base / (a + ".cg"),
                    "--phase=check",
                )
    opts.output.write_text(json.dumps(result, indent=2) + "\n")


if __name__ == "__main__":
    main()

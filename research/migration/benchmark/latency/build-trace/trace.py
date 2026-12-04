#!/usr/bin/env python3
"""Reproduce the two-job build timelines and compiler traces from Linux."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import gzip
import itertools
import json
import os
import platform
import re
import shutil
import statistics
import sys
import tempfile
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, TypedDict

HERE = Path(__file__).resolve().parent
SOURCE = HERE.parents[1]
sys.dont_write_bytecode = True
sys.path.insert(0, str(SOURCE))
import benchmark as bench  # noqa: E402 (benchmark directory added above)

PHASES = ("clean", "incremental_kernel", "incremental_header")
ARMS = ("cpp", "mixed", "mixed_parallel")
OUTPUTS = {
    "suite.cpp.o": "C++ suite.cpp",
    "main.cpp.o": "C++ main.cpp",
    "mandelbrot.cpp.o": "C++ mandelbrot.cpp",
    "libbenchmark_driver.a": "Archive driver",
    "mandelbrot.carbon.o": "Carbon mandelbrot.carbon",
}


def configure(
    parent: Path, arm: str, carbon: str | Path, clang: str | Path, traced: bool
) -> tuple[Path, Path, list[str]]:
    source, tree = parent / arm / "src", parent / arm / "build"
    source.mkdir(parents=True)
    for name in bench.SOURCES:
        shutil.copyfile(SOURCE / name, source / name)
    config = source / "CMakeLists.txt"
    if arm == "mixed_parallel":
        bench.measure(
            (
                "patch",
                "--directory",
                source,
                "-p1",
                "--input",
                HERE / "parallel-kernel.patch",
            )
        )
    if traced:
        contents = config.read_text().replace(
            "add_library(benchmark_driver",
            "add_compile_options(-ftime-trace)\n\nadd_library(benchmark_driver",
        )
        config.write_text(
            contents.replace(
                "--optimize=speed ", "--optimize=speed --dump-timings "
            )
        )
    language = "cpp" if arm == "cpp" else "mixed"
    bench.measure(
        (
            "cmake",
            "-S",
            source,
            "-B",
            tree,
            "-G",
            "Ninja",
            "-DCMAKE_BUILD_TYPE=Release",
            "-DCMAKE_CXX_FLAGS_RELEASE=-O3 -DNDEBUG",
            f"-DCMAKE_CXX_COMPILER={clang}",
            f"-DVARIANT={language}",
            *(
                (f"-DCARBON_EXECUTABLE={carbon}",)
                if language == "mixed"
                else ()
            ),
        )
    )
    rules = [
        line
        for line in (tree / "build.ninja").read_text().splitlines()
        if line.startswith("build ")
        and not line.startswith("build build.ninja:")
        and (
            "CMakeFiles/benchmark_driver.dir/suite.cpp.o:" in line
            or "CMakeFiles/mandelbrot_bench.dir/" in line
            or line.startswith(
                (
                    "build mandelbrot",
                    "build libbenchmark_driver",
                    "build carbon_kernel:",
                    "build benchmark_build:",
                )
            )
        )
    ]
    if language == "mixed":
        kernel_rule = next(
            r for r in rules if r.startswith("build mandelbrot.carbon.o ")
        )
        depends_on_archive = (
            "libbenchmark_driver.a" in kernel_rule.partition(" || ")[2]
        )
        assert depends_on_archive == (arm == "mixed"), kernel_rule
        link_rule = next(
            r for r in rules if r.startswith("build mandelbrot_bench ")
        )
        assert "mandelbrot.carbon.o libbenchmark_driver.a" in link_rule
    bench.measure(("ninja", "-C", tree, "-j2"))
    return source, tree, rules


def log_lines(tree: Path) -> list[str]:
    log = tree / ".ninja_log"
    return log.read_text().splitlines() if log.exists() else []


class BuildEvent(TypedDict):
    start_ms: int
    end_ms: int
    command_hash: str


def timeline(
    lines: list[str], arm: str
) -> tuple[dict[str, BuildEvent], dict[str, Any]]:
    events: dict[str, BuildEvent] = {}
    link = "Link C++" if arm == "cpp" else "Link Carbon"
    for line in lines:
        if line.startswith("#"):
            continue
        start, end, _, output, signature = line.split("\t")
        name = Path(output).name
        action = link if name == "mandelbrot_bench" else OUTPUTS[name]
        entry: BuildEvent = {
            "start_ms": int(start),
            "end_ms": int(end),
            "command_hash": signature,
        }
        # CMake custom commands log the relative and absolute alias of each
        # output.
        if action in events:
            assert events[action] == entry
        else:
            events[action] = entry
    if not events:
        return events, {}
    deps = {
        "Archive driver": ["C++ suite.cpp"],
        "Carbon mandelbrot.carbon": ["Archive driver"]
        if arm == "mixed"
        else [],
        link: [
            "Archive driver",
            "C++ main.cpp",
            "C++ mandelbrot.cpp",
            "Carbon mandelbrot.carbon",
        ],
    }

    def path(action: str) -> tuple[int, list[str]]:
        parents = [p for p in deps.get(action, []) if p in events]
        event = events[action]
        assert all(events[p]["end_ms"] <= event["start_ms"] for p in parents)
        weight, chain = max((path(p) for p in parents), default=(0, []))
        return weight + event["end_ms"] - event["start_ms"], chain + [action]

    intervals = sorted((v["start_ms"], v["end_ms"]) for v in events.values())
    start = intervals[0][0]
    stop = start
    occupied = 0
    for lo, hi in intervals:
        occupied += max(0, hi - max(lo, stop))
        stop = max(stop, hi)
    span = stop - start
    critical_ms, critical_actions = path(link)
    return events, {
        "ninja_span_ms": span,
        "sum_action_ms": sum(b - a for a, b in intervals),
        "any_action_active_ms": occupied,
        "dependency_path_ms": critical_ms,
        "dependency_path": critical_actions,
        "scheduling_and_gaps_ms": span - critical_ms,
    }


def traces(tree: Path, stdout: str, events: dict[str, Any]) -> dict[str, Any]:
    clang = {}
    for action in events:
        if action.startswith("C++ "):
            name = action.removeprefix("C++ ")
            (file,) = tree.glob(f"CMakeFiles/*/{name}.json")
            clang[name] = json.loads(file.read_text())
    carbon = {}
    if "Carbon mandelbrot.carbon" in events:
        for unit, fields in re.findall(
            r"^filename:\s*([^\n]+)\nnanoseconds:\n((?:  [^\n]+\n)+)",
            stdout,
            re.MULTILINE,
        ):
            unit = unit.strip("'")
            phases = dict(
                re.findall(r"^  (\w+):\s*(\d+)$", fields, re.MULTILINE)
            )
            carbon[unit] = {k: int(v) for k, v in phases.items()}
        assert any(p.endswith("/mandelbrot.carbon") for p in carbon)
    return {"clang_time_traces": clang, "carbon_unit_phases_ns": carbon}


def build(
    tree: Path, arm: str, phase: str, traced: bool
) -> tuple[dict[str, Any], dict[str, Any] | None]:
    old = log_lines(tree)
    ns, stdout, stderr = bench.measure(("ninja", "-C", tree, "-j2", "-v"))
    now = log_lines(tree)
    assert now[: len(old)] == old
    events, critical = timeline(now[len(old) :], arm)
    lang = "cpp" if arm == "cpp" else "mixed"
    if phase == "driver_edit":
        expected = ["C++ suite.cpp", "Archive driver", "Link Carbon"]
    else:
        expected = bench.EXPECTED_ACTIONS[lang].get(phase, [])
    assert (
        Counter(expected)
        == Counter(bench.actions_from(stdout))
        == Counter(list(events))
    ), stdout
    if not expected:
        assert "ninja: no work to do." in stdout
    record = {"wall_ns": ns, "events": events, "summary": critical}
    if traced and events:
        return record, traces(tree, stdout + stderr, events)
    return record, None


def triplet(
    source: Path, tree: Path, arm: str, traced: bool
) -> tuple[dict[str, Any], dict[str, Any]]:
    kernel = bench.KERNEL["cpp" if arm == "cpp" else "mixed"]
    for name in (kernel, "suite.hpp"):
        shutil.copyfile(SOURCE / name, source / name)
    bench.measure(("ninja", "-C", tree, "-t", "clean"))
    for name in (".ninja_log", ".ninja_deps"):
        (tree / name).unlink(missing_ok=True)
    records, captures = {}, {}
    for phase in PHASES:
        if phase != "clean":
            changed = kernel if phase == "incremental_kernel" else "suite.hpp"
            with (source / changed).open("a") as out:
                out.write("\n// Controlled build trace edit.\n")
        record, capture = build(tree, arm, phase, traced)
        no_work, _ = build(tree, arm, "noop", False)
        _, tests, _ = bench.measure(
            ("ctest", "--test-dir", tree, "--output-on-failure")
        )
        assert "100% tests passed, 0 tests failed out of 2" in tests
        record.update(noop_ns=no_work["wall_ns"], validated_ctests=2)
        records[phase] = record
        if capture:
            captures[phase] = capture
    return records, captures


def check_driver_relink(
    parent: Path, carbon: str | Path, clang: str | Path
) -> dict[str, Any]:
    source, tree, _ = configure(parent, "mixed_parallel", carbon, clang, False)
    binary, archive = tree / "mandelbrot_bench", tree / "libbenchmark_driver.a"
    kernel = tree / "mandelbrot.carbon.o"
    driver = source / "suite.cpp"
    original = driver.read_text()
    before = {p.name: bench.sha256(p) for p in (binary, archive, kernel)}
    marker = "driver-only edit reached the linked executable"
    assert original.count("  return 0;") == 1
    driver.write_text(
        original.replace(
            "  return 0;", f'  std::puts("{marker}");\n  return 0;'
        )
    )
    edit, _ = build(tree, "mixed_parallel", "driver_edit", False)
    after = {p.name: bench.sha256(p) for p in (binary, archive, kernel)}
    assert after[kernel.name] == before[kernel.name]
    assert all(after[p.name] != before[p.name] for p in (archive, binary))
    expected = (source / "expected.txt").read_text()
    for mode in ("tile", "row"):
        _, stdout, _ = bench.measure(
            (binary,), dict(bench.ENV, BENCH_CALLBACK_MODE=mode)
        )
        assert stdout == expected + marker + "\n"
    driver.write_text(original)
    restored, _ = build(tree, "mixed_parallel", "driver_edit", False)
    _, tests, _ = bench.measure(
        ("ctest", "--test-dir", tree, "--output-on-failure")
    )
    assert "100% tests passed, 0 tests failed out of 2" in tests
    noop, _ = build(tree, "mixed_parallel", "noop", False)
    return {
        "before": before,
        "after": after,
        "edit": edit,
        "restore": restored,
        "noop": noop,
        "runtime_stdout_marker_confirmed_in_both_modes": marker,
        "restored_ctests": 2,
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--carbon", required=True, type=Path)
    parser.add_argument(
        "--cpus", required=True, help="Two Linux CPU IDs on distinct cores"
    )
    parser.add_argument("--scratch", type=Path, default=Path("/tmp"))
    parser.add_argument(
        "--blocks",
        type=int,
        default=2,
        help="Six uninstrumented trials per block",
    )
    parser.add_argument("--trace-pairs", type=int, default=4)
    parser.add_argument(
        "--output", type=Path, required=True, help="New results directory"
    )
    args = parser.parse_args()
    cpus = {int(s) for s in args.cpus.split(",")}
    if len(cpus) != 2 or args.blocks < 1 or args.trace_pairs < 2:
        parser.error(
            "Use two CPU IDs, one full block, and at least two trace pairs."
        )
    os.sched_setaffinity(0, cpus)
    args.output.mkdir(parents=True, exist_ok=False)
    carbon = args.carbon.expanduser().absolute()
    clang = (
        Path(
            json.loads(bench.output(carbon, "config", "--json"))["LLVM_BINDIR"]
        )
        / "clang++"
    )
    data: dict[str, Any] = {
        "meta": {
            "utc": datetime.now(timezone.utc).isoformat(),
            "platform": platform.platform(),
            "cpus": sorted(cpus),
            "ninja_jobs": 2,
            "cpu_model": next(
                iter(
                    re.findall(
                        r"^model name\s*:\s*(.+)$",
                        Path("/proc/cpuinfo").read_text(),
                        re.M,
                    )
                ),
                "unknown",
            ),
            "smt_siblings": {
                c: (
                    Path(
                        f"/sys/devices/system/cpu/cpu{c}/topology/thread_siblings_list"
                    )
                    .read_text()
                    .strip()
                )
                for c in sorted(cpus)
            },
            "filesystem": bench.output(
                "findmnt", "-no", "FSTYPE", "-T", args.scratch
            ),
            "carbon": bench.output(carbon, "version"),
            "clang": bench.output(clang, "--version"),
            "ninja": bench.output("ninja", "--version"),
            "cmake": bench.output("cmake", "--version"),
            "source_hashes": {
                s: bench.sha256(SOURCE / s) for s in bench.SOURCES
            },
        },
        "ninja_rules": {},
        "uninstrumented": [],
        "instrumented": [],
    }
    captured = []
    with tempfile.TemporaryDirectory(
        prefix="carbon-build-trace-", dir=args.scratch
    ) as root:
        for label in ("uninstrumented", "instrumented"):
            traced = label == "instrumented"
            arms = ARMS[:2] if traced else ARMS
            setups = {
                arm: configure(Path(root) / label, arm, carbon, clang, traced)
                for arm in arms
            }
            data["ninja_rules"][label] = {a: v[2] for a, v in setups.items()}
            if traced:
                orders = [
                    arms if n % 2 == 0 else arms[::-1]
                    for n in range(args.trace_pairs)
                ]
            else:
                orders = list(itertools.permutations(arms)) * args.blocks
            for idx, order in enumerate(orders):
                samples, trial_traces = {}, {}
                for arm in order:
                    source, tree, _ = setups[arm]
                    samples[arm], trial_traces[arm] = triplet(
                        source, tree, arm, traced
                    )
                data[label].append({"order": order, "arms": samples})
                if traced:
                    captured.append(trial_traces)
                print(f"{label} {idx + 1}/{len(orders)}", flush=True)
        edge_check = check_driver_relink(
            Path(root) / "driver_only", carbon, clang
        )
        (args.output / "driver-relink.json").write_text(
            json.dumps(edge_check, indent=2) + "\n"
        )
    data["meta"]["platform_load_after"] = os.getloadavg()
    (args.output / "timelines.json").write_text(
        json.dumps(data, indent=2) + "\n"
    )
    with gzip.open(
        args.output / "compiler-traces.json.gz", "wt", encoding="utf-8"
    ) as file:
        json.dump(captured, file, separators=(",", ":"))
    for phase in PHASES:
        med = {
            arm: round(
                statistics.median(
                    t["arms"][arm][phase]["wall_ns"] / 1e6
                    for t in data["uninstrumented"]
                ),
                2,
            )
            for arm in ARMS
        }
        print(phase, med)


if __name__ == "__main__":
    main()

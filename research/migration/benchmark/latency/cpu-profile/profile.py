#!/usr/bin/env python3
"""Profile the benchmark's original scalar callbacks on Linux x86-64."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import csv
import hashlib
import json
import os
import platform
import re
import shutil
import subprocess
import tempfile
from collections import Counter
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]
VARIANTS = ("cpp", "mixed")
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
SYMBOL = {
    "cpp": "_Z14MandelbrotRowsiiiii",
    "mixed": "_ZN6Carbon4MainL14MandelbrotRowsEiiiii",
}
# The relative offsets below were assigned by reading both linked callbacks.
# Check their entire machine-code hash before applying the map.
CODE_HASH = {
    "cpp": "d19364a64c9914913c2c2b62dd3fa4fc92827b4820be474714dd8cf839a5bbf8",
    "mixed": "65605437201f3ad4843686d143f7909b9b0ef98597cda5fc126c750e7dd9866d",
}
COUNTERS = ("cycles:u", "instructions:u", "branches:u", "branch-misses:u")


def group(variant: str, offset: int) -> str:
    recurrence_end = 0x128 if variant == "cpp" else 0x12B
    row_weight_end = 0x8A if variant == "cpp" else 0x88
    if 0xBF <= offset < recurrence_end or 0x90 <= offset < 0x93:
        return "recurrence"
    if 0x4C <= offset < 0x63 or 0xAE <= offset < 0xBF:
        return "coordinates"
    if 0x63 <= offset < row_weight_end or 0x96 <= offset < 0xA9:
        return "checksum"
    return "kernel_control"


def run(*arguments: str | Path) -> subprocess.CompletedProcess[str]:
    return subprocess.run(arguments, check=True, capture_output=True, text=True)


def digest(contents: bytes) -> str:
    return hashlib.sha256(contents).hexdigest()


def machine_code(variant: str, exe: Path) -> dict[int, dict[str, str]]:
    name = SYMBOL[variant]
    disassembly = run(
        "objdump", "-dw", "-Mintel", "--disassemble=" + name, exe
    ).stdout
    rows = re.findall(
        r"^\s*([0-9a-f]+):\s*\t([0-9a-f ]+)\t([^\n]+)", disassembly, re.M
    )
    encoded = b"".join(bytes.fromhex(raw) for _, raw, _ in rows)
    if digest(encoded) != CODE_HASH[variant]:
        raise ValueError(
            f"{variant}: update the instruction map for this disassembly"
        )
    entry = run("objdump", "-dw", "-Mintel", "--disassemble=main", exe).stdout
    if "<" + name + ">" not in entry or "_Z8RunSuite" not in entry:
        raise ValueError(f"{variant}: unexpected callback at entry\n{entry}")
    base = int(rows[0][0], 16)
    return {
        int(addr, 16) - base: {
            "assembly": instruction,
            "region": group(variant, int(addr, 16) - base),
        }
        for addr, _, instruction in rows
    }


def checked_time(
    result: subprocess.CompletedProcess[str], expected: str
) -> int:
    if result.stdout != expected:
        raise ValueError(f"Incorrect benchmark output: {result.stdout}")
    timing = re.search(
        r"^kernel_elapsed_ns=(\d+) callbacks=4 mode=tile$", result.stderr, re.M
    )
    if not timing:
        raise ValueError(
            f"Missing timing and callback validation: {result.stderr}"
        )
    return int(timing[1])


def sample(
    perf: str | Path,
    exe: Path,
    variant: str,
    mode: str,
    work: Path,
    expected: str,
    code: dict[int, dict[str, str]],
) -> tuple[dict[str, Any], dict[str, Any]]:
    event, flags = (
        ("cycles:u", ["-c", "400009"])
        if mode == "cycles"
        else ("cpu-clock:u", ["-F", "1997"])
    )
    data = work / "run.data"
    result = run(
        perf,
        "record",
        "-q",
        "--no-buildid-cache",
        "-e",
        event,
        *flags,
        "-o",
        data,
        "--",
        exe,
    )
    elapsed = checked_time(result, expected)
    stats = run(perf, "report", "--stats", "--stdio", "-i", data).stdout
    if re.search(r"\b(?:LOST(?:_SAMPLES)?|UNTHROTTLE|THROTTLE) events:", stats):
        raise RuntimeError(f"Lost samples or throttling in {mode}\n{stats}")
    match = re.search(r"\bSAMPLE events:\s*(\d+)", stats)
    if match is None:
        raise ValueError(f"Missing sample count in perf output: {stats}")
    total = int(match[1])
    samples = run(
        perf,
        "script",
        "--no-demangle",
        "-F",
        "event,ip,sym,symoff,dso",
        "-i",
        data,
    ).stdout
    ips, regions, outside = Counter(), Counter(), Counter()
    for line in samples.splitlines():
        _, _, symbol, dso = line.split(maxsplit=3)
        name, _, offset = symbol.partition("+0x")
        if name == SYMBOL[variant] and dso == f"({exe})":
            address = int(offset or "0", 16)
            ips[address] += 1
            regions[code[address]["region"]] += 1
        else:
            regions["outside_callback"] += 1
            outside[name] += 1
    if sum(regions.values()) != total or not ips:
        raise ValueError(f"Missing or incorrectly resolved samples\n{stats}")
    return {
        "event": event,
        "kernel_elapsed_ns": elapsed,
        "samples": total,
        "regions": regions,
        "outside_symbols": outside,
    }, ips


def stat(
    perf: str | Path, exe: Path, work: Path, expected: str
) -> dict[str, Any]:
    path = work / "stat.csv"
    result = run(
        perf, "stat", "-x,", "-e", ",".join(COUNTERS), "-o", path, "--", exe
    )
    counters = {}
    with path.open() as stream:
        for row in csv.reader(stream):
            if len(row) > 4 and row[2] in COUNTERS:
                counters[row[2]] = int(row[0])
                if float(row[4]) < 99:
                    raise ValueError(f"Counter multiplexing: {row}")
    if set(counters) != set(COUNTERS):
        raise ValueError(f"Incomplete hardware counters: {counters}")
    return {
        "kernel_elapsed_ns": checked_time(result, expected),
        "process_counters": counters,
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--carbon", required=True, type=Path)
    parser.add_argument("--perf", default="perf")
    parser.add_argument("--cpu", default=12, type=int)
    parser.add_argument("--pairs", default=16, type=int)
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    if args.pairs < 2:
        parser.error("--pairs must be at least two")
    # Keep the symlink's basename for Carbon's multi-call driver.
    carbon = args.carbon.absolute()
    clang = (
        Path(json.loads(run(carbon, "config", "--json").stdout)["LLVM_BINDIR"])
        / "clang++"
    )
    os.sched_setaffinity(0, {args.cpu})
    os.environ.update(LC_ALL="C", BENCH_CALLBACK_MODE="tile")
    expected = (ROOT / "expected.txt").read_text()
    trials = []
    binaries, maps, elf_hashes = {}, {}, {}
    samples_by_offset = {
        v: {m: Counter() for m in ("cycles", "clock")} for v in VARIANTS
    }
    with tempfile.TemporaryDirectory(prefix="carbon-cpu-profile-") as scratch:
        work = Path(scratch)
        source = work / "src"
        source.mkdir()
        for name in FILES:
            shutil.copyfile(ROOT / name, source / name)
        for v in VARIANTS:
            build = work / v
            extra = [f"-DCARBON_EXECUTABLE={carbon}"] if v == "mixed" else []
            run(
                "cmake",
                "-S",
                source,
                "-B",
                build,
                "-G",
                "Ninja",
                "-DCMAKE_BUILD_TYPE=Release",
                f"-DCMAKE_CXX_COMPILER={clang}",
                f"-DVARIANT={v}",
                *extra,
            )
            run("cmake", "--build", build, "--parallel", "2")
            run("ctest", "--test-dir", build, "--output-on-failure")
            binaries[v] = build / "mandelbrot_bench"
            maps[v] = machine_code(v, binaries[v])
            elf_hashes[v] = digest(binaries[v].read_bytes())
            checked_time(run(binaries[v]), expected)
        for i in range(args.pairs):
            for mode in ("cycles", "clock", "stat"):
                order = VARIANTS if i % 2 == 0 else tuple(reversed(VARIANTS))
                trial: dict[str, Any] = {
                    "pair": i + 1,
                    "mode": mode,
                    "order": order,
                }
                for v in order:
                    if mode == "stat":
                        trial[v] = stat(args.perf, binaries[v], work, expected)
                    else:
                        trial[v], counts = sample(
                            args.perf,
                            binaries[v],
                            v,
                            mode,
                            work,
                            expected,
                            maps[v],
                        )
                        samples_by_offset[v][mode].update(counts)
                trials.append(trial)
    for v in VARIANTS:
        for offset, instruction in maps[v].items():
            instruction["samples"] = {
                mode: offsets[offset]
                for mode, offsets in samples_by_offset[v].items()
            }
    results = {
        "carbon": run(carbon, "version").stdout.strip(),
        "clang": run(clang, "--version").stdout.splitlines()[0],
        "perf": run(args.perf, "version").stdout.strip(),
        "system": platform.platform(),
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
        "cpu": args.cpu,
        "thread_siblings": Path(
            f"/sys/devices/system/cpu/cpu{args.cpu}/topology/thread_siblings_list"
        )
        .read_text()
        .strip(),
        "sample_options": {
            "cycles": ["-e", "cycles:u", "-c", "400009"],
            "clock": ["-e", "cpu-clock:u", "-F", "1997"],
        },
        "sources_sha256": {n: digest((ROOT / n).read_bytes()) for n in FILES},
        "binaries_sha256": elf_hashes,
        "expected": expected.splitlines(),
        "callback_symbol": SYMBOL,
        "callback_code_sha256": CODE_HASH,
        "instruction_map_by_offset": maps,
        "trials": trials,
    }
    args.output.write_text(json.dumps(results, indent=2) + "\n")
    print(f"Verified {len(trials) * 2} executions and wrote {args.output}")


if __name__ == "__main__":
    main()

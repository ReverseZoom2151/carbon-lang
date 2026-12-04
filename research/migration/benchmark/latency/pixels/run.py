#!/usr/bin/env python3
"""Build six kernels and measure two groups of images in balanced trials."""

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
import re
import shutil
import statistics
import subprocess
import tempfile
import time
from collections.abc import Sequence
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from reference import BASE, HERE, pixel_counts, weighted_sum

VARIANTS = [f"{lang}{n}" for n in (1, 2, 4) for lang in ("cpp", "mixed")]
CPP_FLAGS = ["-std=c++17", "-O3", "-DNDEBUG"]


def command(
    args: Sequence[str | Path], **options: Any
) -> subprocess.CompletedProcess[str]:
    p = subprocess.run(args, text=True, capture_output=True, **options)
    if p.returncode:
        raise RuntimeError(
            f"{args} returned {p.returncode}\n{p.stdout}{p.stderr}"
        )
    return p


def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def build(compiler: Path, root: Path) -> tuple[dict[str, Any], str]:
    clang = (
        Path(
            json.loads(command([compiler, "config", "--json"]).stdout)[
                "LLVM_BINDIR"
            ]
        )
        / "clang++"
    )
    for header in ("mandelbrot.hpp", "suite.hpp"):
        shutil.copyfile(BASE / header, root / header)
    command(
        [
            clang,
            *CPP_FLAGS,
            "-I",
            root,
            "-c",
            HERE / "driver.cpp",
            "-o",
            root / "driver.o",
        ]
    )
    command(
        [
            clang,
            *CPP_FLAGS,
            "-I",
            root,
            "-c",
            BASE / "main.cpp",
            "-o",
            root / "main.o",
        ]
    )
    command(
        [compiler, "llvm", "ar", "rcs", root / "driver.a", root / "driver.o"]
    )
    sources = {}
    for label in VARIANTS:
        n = int(label[-1])
        is_cpp = label.startswith("cpp")
        ext = "cpp" if is_cpp else "carbon"
        baseline = (BASE / f"mandelbrot.{ext}").read_text()
        kernel = (
            baseline if n == 1 else (HERE / f"grouped.{ext}.in").read_text()
        )
        kernel = kernel.replace("@LANES@", str(n)).replace(
            "@ZEROES@", "(" + ", ".join(["0"] * n) + ")"
        )
        for observed in (False, True):
            folder = root / (label + ("-counts" if observed else ""))
            folder.mkdir()
            source = folder / f"mandelbrot.{ext}"
            text = kernel
            if observed:
                # The probe is placed immediately before each checksum
                # contribution.
                observer = "RecordPixel" if is_cpp else "Cpp.RecordPixel"
                if n == 1:
                    assert text.count("checksum +=") == 1
                    text = text.replace(
                        "checksum +=",
                        f"{observer}(row, column, iterations);\n"
                        "      checksum +=",
                    )
                else:
                    assert text.count("// @OBSERVE@") == 2
                    text = text.replace(
                        "// @OBSERVE@", f"{observer}(row, col, iterations);"
                    )
                if is_cpp:
                    text = "void RecordPixel(int, int, int);\n" + text
                else:
                    (folder / "suite.hpp").write_text(
                        (root / "suite.hpp").read_text()
                        + "\nvoid RecordPixel(int, int, int);\n"
                    )
            source.write_text(text)
            obj, exe = folder / "kernel.o", folder / "bench"
            if is_cpp:
                command(
                    [clang, *CPP_FLAGS, "-I", root, "-c", source, "-o", obj]
                )
                command(
                    [
                        clang,
                        *CPP_FLAGS,
                        "-fuse-ld=lld",
                        root / "main.o",
                        obj,
                        root / "driver.a",
                        "-o",
                        exe,
                    ]
                )
            else:
                command(
                    [
                        compiler,
                        "compile",
                        "--optimize=speed",
                        f"--clang-arg=-I{folder}",
                        f"--clang-arg=-I{root}",
                        f"--output={obj}",
                        source,
                    ]
                )
                command(
                    [
                        compiler,
                        "link",
                        f"--output={exe}",
                        obj,
                        "--",
                        root / "driver.a",
                    ]
                )
            if not observed:
                sources[label] = {
                    "source_sha256": sha(source),
                    "binary_sha256": sha(exe),
                }
    return sources, command([clang, "--version"]).stdout.splitlines()[0]


def invoke(
    exe: Path, cases: list[dict[str, Any]]
) -> tuple[dict[str, Any], list[tuple[int, int, int]]]:
    stdin = "".join(" ".join(map(str, c["args"])) + "\n" for c in cases)
    start = time.perf_counter_ns()
    p = command([exe], input=stdin)
    wall = time.perf_counter_ns() - start
    counts, results = [], []
    for line in p.stdout.splitlines():
        kind, *numbers = line.split()
        if kind == "case":
            results.append(list(map(int, numbers)))
        elif kind == "pixel":
            counts.append(tuple(map(int, numbers)))
        else:
            raise ValueError(f"Unknown record: {line}")
    assert len(results) == len(cases)
    for case, (total, reduced, ns) in zip(cases, results):
        assert (total, reduced) == (case["sum"], case["checksum"]), (
            exe,
            case,
            total,
            reduced,
        )
        assert ns >= 0
    match = re.fullmatch(r"elapsed_ns=(\d+)\n", p.stderr)
    assert match, p.stderr
    inner = int(match[1])
    assert 0 < inner <= wall and sum(r[2] for r in results) <= inner
    return {
        "inner_ns": inner,
        "wall_ns": wall,
        "image_ns": [r[2] for r in results],
    }, counts


def verify_pixels(root: Path) -> dict[str, Any]:
    # Includes empty ranges, a zero cap, partial final groups and widths smaller
    # than the group. Global row coordinates are essential for the subranges.
    cases, expected = [], []
    shapes = [
        (w, 13, cap, 2, 12)
        for w in (2, 3, 4, 5, 6, 7, 9, 17)
        for cap in (0, 1, 31)
    ]
    shapes += [(29, 21, 65, 3, 3), (29, 21, 65, 0, 21), (33, 25, 129, 10, 23)]
    for index, shape in enumerate(shapes):
        counts = list(pixel_counts(*shape))
        total = weighted_sum(counts)
        cases.append(
            {"args": shape, "sum": total, "checksum": total % (2**31 - 1)}
        )
        expected.extend((index, row, col, count) for row, col, count in counts)
    for label in VARIANTS:
        _, got = invoke(root / (label + "-counts") / "bench", cases)
        assert got == expected, label
        _, got = invoke(root / label / "bench", cases)
        assert not got
    return {
        "cases": len(cases),
        "pixels_per_variant": len(expected),
        "shapes": shapes,
    }


def orders(rng: random.Random) -> list[list[str]]:
    # Even-sized Williams design. Each treatment occupies each position, and
    # each ordered pair of distinct successive treatments occurs once.
    first = (0, 1, 5, 2, 4, 3)
    block = [[VARIANTS[(x + shift) % 6] for x in first] for shift in range(6)]
    rng.shuffle(block)
    return block


def main(args: argparse.Namespace, root: Path) -> None:
    os.sched_setaffinity(0, {args.cpu})
    tool = Path(shutil.which(args.carbon) or args.carbon).absolute()
    sources, clang = build(tool, root)
    controls = verify_pixels(root)
    cases = json.loads((HERE / "expected.json").read_text())
    for group in cases.values():
        for label in VARIANTS:
            invoke(root / label / "bench", group)
    print(
        f"Verified {controls['pixels_per_variant']} pixel counts "
        "per variant and all seven images.",
        flush=True,
    )

    start = datetime.now(timezone.utc).isoformat()
    load = os.getloadavg()
    rng = random.Random(args.seed)
    samples = []
    for _ in range(args.trials // 6):
        original, additional = orders(rng), orders(rng)
        for a, b in zip(original, additional):
            tasks = [("original", a), ("additional", b)]
            if len(samples) % 2:
                tasks.reverse()
            trial: dict[str, Any] = {}
            for group, order in tasks:
                metrics = {}
                for label in order:
                    values, counts = invoke(
                        root / label / "bench", cases[group]
                    )
                    assert not counts
                    metrics[label] = values
                trial[group] = {"order": order, "samples": metrics}
            samples.append(trial)
        print(
            f"Recorded {len(samples)}/{args.trials} trials for each image set.",
            flush=True,
        )
    record = {
        "started_utc": start,
        "finished_utc": datetime.now(timezone.utc).isoformat(),
        "carbon": command([tool, "version"]).stdout.strip()
        or tool.parent.parent.name,
        "clang": clang,
        "platform": platform.platform(),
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
        "logical_cpu": args.cpu,
        "cpp_flags": CPP_FLAGS,
        "carbon_flags": ["--optimize=speed"],
        "seed": args.seed,
        "loadavg_start": load,
        "loadavg_end": os.getloadavg(),
        "build_dir": str(root),
        "driver_sha256": sha(root / "driver.o"),
        "inputs_sha256": {
            p.name: sha(p)
            for p in (
                HERE / "driver.cpp",
                HERE / "run.py",
                HERE / "reference.py",
                HERE / "expected.json",
                BASE / "suite.hpp",
                BASE / "mandelbrot.hpp",
                BASE / "main.cpp",
            )
        },
        "kernels": sources,
        "correctness_controls": controls,
        "cases": cases,
        "trials": samples,
    }
    args.output.write_text(json.dumps(record, indent=2) + "\n")
    for group in cases:
        for label in VARIANTS:
            vals = [t[group]["samples"][label]["inner_ns"] for t in samples]
            print(f"{group} {label}: {statistics.median(vals) / 1e6:.2f} ms")


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--carbon", default=os.environ.get("CARBON", "carbon"))
    p.add_argument("--cpu", type=int, default=8)
    p.add_argument("--seed", type=int, required=True)
    p.add_argument("--trials", type=int, default=24)
    p.add_argument("--output", type=Path, required=True)
    p.add_argument(
        "--build-dir",
        type=Path,
        help="Create and retain a fresh build directory",
    )
    args = p.parse_args()
    if args.trials < 6 or args.trials % 6:
        p.error("--trials must be a positive multiple of six")
    if args.build_dir:
        args.build_dir.mkdir(exist_ok=False, parents=True)
        main(args, args.build_dir.absolute())
    else:
        with tempfile.TemporaryDirectory(prefix="carbon-pixels-") as work:
            main(args, Path(work))

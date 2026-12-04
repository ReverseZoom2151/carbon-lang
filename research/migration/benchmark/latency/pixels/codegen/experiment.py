#!/usr/bin/env python3
"""Build, disassemble, check, and time the full and reduced kernels."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import gzip
import hashlib
import json
import os
import platform
import random
import re
import shutil
import subprocess
import sys
import tempfile
from collections.abc import Sequence
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

HERE = Path(__file__).resolve().parent
PIXELS = HERE.parent
sys.path.insert(0, str(PIXELS))
from reference import BASE, escape_count  # noqa: E402
from run import invoke  # noqa: E402

TRIPLE = "x86_64-unknown-linux-gnu"
MODES = {
    "cpp": [],
    "cpp-no-slp": ["-fno-slp-vectorize"],
    "cpp-no-loop": ["-fno-vectorize"],
    "carbon": [],
    "carbon-inline": [],
}


def command(
    args: Sequence[str | Path], cwd: Path, stdin: str | None = None
) -> str:
    p = subprocess.run(
        args, cwd=cwd, input=stdin, text=True, capture_output=True
    )
    if p.returncode:
        raise RuntimeError(
            f"{args} returned {p.returncode}\n{p.stdout}{p.stderr}"
        )
    return p.stdout


def sha(content: bytes) -> str:
    return hashlib.sha256(content).hexdigest()


def build(
    compiler: Path, cpu: str, root: Path, artifacts: Path | None
) -> tuple[dict[str, Any], str]:
    bindir = Path(
        json.loads(command([compiler, "config", "--json"], root))["LLVM_BINDIR"]
    )
    clang = bindir / "clang++"
    cpp = [
        clang,
        "--target=" + TRIPLE,
        "-march=" + cpu,
        "-mtune=generic",
        "-std=c++17",
        "-O3",
        "-DNDEBUG",
    ]
    carb = [
        compiler,
        "compile",
        "--target=" + TRIPLE,
        "--target-cpu=" + cpu,
        "--target-cpu-tune=generic",
        "--optimize=speed",
        "--clang-arg=-I..",
    ]
    for src in (
        BASE / "mandelbrot.hpp",
        BASE / "suite.hpp",
        BASE / "main.cpp",
        HERE / "pair_driver.hpp",
        HERE / "pair_driver.cpp",
    ):
        shutil.copyfile(src, root / src.name)
    (root / "pair_main.cpp").write_text(
        '#include "pair_driver.hpp"\nint PairCount(int, int, int, int);\n'
        "int main() { return RunPairs(&PairCount); }\n"
    )
    command([*cpp, "-c", PIXELS / "driver.cpp", "-o", "driver.o"], root)
    for name in ("main", "pair_main", "pair_driver"):
        command([*cpp, "-c", name + ".cpp", "-o", name + ".o"], root)

    records = {}
    for kind in ("pair", "image"):
        variants = (
            list(MODES)
            if kind == "pair"
            else [
                "cpp",
                "cpp-no-slp",
                "cpp-no-loop",
                "carbon",
                "cpp4",
                "carbon4",
            ]
        )
        for variant in variants:
            is_cpp = variant.startswith("cpp")
            ext = "cpp" if is_cpp else "carbon"
            work = root / (kind + "-" + variant)
            work.mkdir()
            name = "pair." + ext if kind == "pair" else "image." + ext
            if kind == "pair":
                shutil.copyfile(HERE / name, work / name)
                if variant == "carbon-inline":
                    command(
                        ["patch", "--batch", name],
                        work,
                        (HERE / "inline-tail.patch").read_text(),
                    )
            else:
                n = 4 if variant.endswith("4") else 2
                src = (PIXELS / ("grouped." + ext + ".in")).read_text()
                (work / name).write_text(
                    src.replace("@LANES@", str(n)).replace(
                        "@ZEROES@", "(" + ", ".join(["0"] * n) + ")"
                    )
                )
            main, driver = (
                ("pair_main", "pair_driver")
                if kind == "pair"
                else ("main", "driver")
            )
            if is_cpp:
                args = [*cpp, "-I", root, *MODES.get(variant, [])]
                command([*args, "-c", name, "-o", "kernel.o"], work)
                ir = command([*args, "-S", "-emit-llvm", name, "-o", "-"], work)
                command(
                    [
                        *cpp,
                        "-fuse-ld=lld",
                        "../" + main + ".o",
                        "kernel.o",
                        "../" + driver + ".o",
                        "-o",
                        "bench",
                    ],
                    work,
                )
                symbol = (
                    "_Z9PairCountiiii"
                    if kind == "pair"
                    else "_Z14MandelbrotRowsiiiii"
                )
            else:
                command([*carb, "--output=kernel.o", name], work)
                ir = command(
                    [
                        *carb,
                        "--phase=optimize",
                        "--dump-llvm-ir",
                        "--output-last-input-only",
                        name,
                    ],
                    work,
                )
                command(
                    [
                        compiler,
                        "link",
                        "--output=bench",
                        "kernel.o",
                        "--",
                        "../" + driver + ".o",
                    ],
                    work,
                )
                symbol = (
                    "_CPairCount.Main"
                    if kind == "pair"
                    else "_CMandelbrotRows.Main"
                )
            asm = command(
                [
                    bindir / "llvm-objdump",
                    "-d",
                    "--no-show-raw-insn",
                    "--disassemble-symbols=" + symbol,
                    "kernel.o",
                ],
                work,
            )
            match = re.search(
                r"^define [^\n]*@" + re.escape(symbol) + r"\(.*?^\}",
                ir,
                re.S | re.M,
            )
            if not match or "<" + symbol + ">:" not in asm:
                raise ValueError(
                    f"Missing function {symbol} in compiler output"
                )
            ir_body = match[0]
            body = asm.split("<" + symbol + ">:", 1)[1]
            ops = re.findall(r"^\s*[0-9a-f]+:\s+(\w+)", body, flags=re.M)
            signatures = (
                "pshuf",
                "pmul",
                "vpshuf",
                "vpmul",
                "imul",
                "pextr",
                "vpextr",
            )
            label = work.name
            records[label] = {
                "symbol": symbol,
                "source_sha256": sha((work / name).read_bytes()),
                "object_sha256": sha((work / "kernel.o").read_bytes()),
                "assembly_sha256": sha(asm.encode()),
                "module_sha256": sha(ir.encode()),
                "ir_shufflevector_count": len(
                    re.findall(r"\bshufflevector\b", ir_body)
                ),
                "ir_vector_multiply_count": len(
                    re.findall(r"\bmul\b[^\n]*?<\d+ x i32>", ir_body)
                ),
                "assembly_selected_opcodes": {
                    op: ops.count(op)
                    for op in sorted(set(ops))
                    if op.startswith(signatures)
                },
            }
            if artifacts is not None:
                (artifacts / (label + ".s")).write_text(asm)
                (artifacts / (label + ".ll.gz")).write_bytes(
                    gzip.compress(ir.encode(), mtime=0)
                )
    return records, command([clang, "--version"], root).splitlines()[0]


def pair_inputs() -> list[tuple[int, int, int, int]]:
    cases = [
        (0, 0, 0, 0),
        (0, 0, 0, 1),
        (-8192, 4096, -4608, 201),
        (4096, -8192, -4608, 201),
        (-8192, -8192, 0, 201),
        (0, 0, 0, 201),
        (0, 4096, 0, 201),
        (4096, 0, 0, 201),
    ]
    rng = random.Random(127)
    for width, height, cap in (
        (480, 320, 96),
        (768, 512, 128),
        (960, 640, 160),
    ):
        for _ in range(24):
            col = 2 * rng.randrange(width // 2)
            row = rng.randrange(height)
            cases.append(
                (
                    -8192 + col * 12288 // (width - 1),
                    -8192 + (col + 1) * 12288 // (width - 1),
                    -4608 + row * 9216 // (height - 1),
                    cap,
                )
            )
    return cases


def balanced_orders(
    names: Sequence[str], trials: int, rng: random.Random
) -> list[list[str]]:
    if trials % len(names):
        raise ValueError(f"Trials must be divisible by {len(names)}")
    orders = []
    for _ in range(trials // len(names)):
        names = rng.sample(names, len(names))
        shifts = rng.sample(range(len(names)), len(names))
        orders.extend(names[i:] + names[:i] for i in shifts)
    return orders


def run(args: argparse.Namespace, compiler: Path, root: Path) -> None:
    os.sched_setaffinity(0, {args.cpu})
    if args.artifacts:
        args.artifacts.mkdir(parents=True, exist_ok=False)
    code, clang = build(compiler, args.target_cpu, root, args.artifacts)
    groups = json.loads((PIXELS / "expected.json").read_text())
    images = groups["original"] + groups["additional"]
    pairs = pair_inputs()
    expected = [
        escape_count(x0, y, cap) + 2 * escape_count(x1, y, cap)
        for x0, x1, y, cap in pairs
    ]
    repeats = 3000
    inputs = (
        str(repeats)
        + "\n"
        + "".join(" ".join(map(str, p)) + "\n" for p in pairs)
    )

    def measure(label: str) -> dict[str, Any]:
        folder = root / label
        if label.startswith("pair-"):
            lines = command(["./bench"], folder, inputs).splitlines()
            total, ns = map(int, lines[-1].split())
            if (
                list(map(int, lines[:-1])) != expected
                or total != repeats * sum(expected)
                or ns <= 0
            ):
                raise ValueError(f"{label} failed pair checks")
            return {"ns": ns}
        values, counts = invoke(folder / "bench", images)
        if counts:
            raise ValueError(f"{label} emitted unexpected pixel records")
        return {"image_ns": values["image_ns"]}

    for name in code:
        measure(name)
    start = datetime.now(timezone.utc).isoformat()
    load = os.getloadavg()
    rng = random.Random(args.seed)
    orders = {
        group: balanced_orders(
            [k for k in code if k.startswith(group)], args.trials, rng
        )
        for group in ("pair", "image")
    }
    timings = []
    for trial in range(args.trials):
        groups_in_trial = (
            ("pair", "image") if trial % 2 == 0 else ("image", "pair")
        )
        order = [k for g in groups_in_trial for k in orders[g][trial]]
        timings.append({k: measure(k) for k in order})
    record = {
        "started_utc": start,
        "finished_utc": datetime.now(timezone.utc).isoformat(),
        "carbon": command([compiler, "version"], root).strip(),
        "clang": clang,
        "platform": platform.platform(),
        "target": TRIPLE,
        "target_cpu": args.target_cpu,
        "tune_cpu": "generic",
        "cpp_opt": "-O3",
        "carbon_opt": "--optimize=speed",
        "cpp_control_flags": {
            k: v for k, v in MODES.items() if k.startswith("cpp")
        },
        "host_cpu": next(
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
        "loadavg_start": load,
        "loadavg_end": os.getloadavg(),
        "seed": args.seed,
        "image_cases": images,
        "pair_cases": pairs,
        "pair_expected": expected,
        "pair_repeats": repeats,
        "code": code,
        "timings": timings,
        "experiment_sha256": sha(Path(__file__).read_bytes()),
    }
    args.output.write_text(json.dumps(record, indent=2) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--carbon", default=os.environ.get("CARBON", "carbon"))
    parser.add_argument("--cpu", type=int, default=8)
    parser.add_argument(
        "--target-cpu", choices=("x86-64", "x86-64-v3"), default="x86-64"
    )
    parser.add_argument("--trials", type=int, default=30)
    parser.add_argument("--seed", type=int, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument(
        "--artifacts",
        type=Path,
        help="New directory for IR and object disassembly",
    )
    args = parser.parse_args()
    if args.trials < 1 or args.trials % 30:
        parser.error("--trials must be a positive multiple of 30")
    compiler = Path(shutil.which(args.carbon) or args.carbon).absolute()
    with tempfile.TemporaryDirectory(
        prefix="carbon-pair-codegen-"
    ) as build_dir:
        run(args, compiler, Path(build_dir))

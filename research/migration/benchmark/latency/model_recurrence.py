#!/usr/bin/env python3
"""Model one continuing iteration of each original x86-64 Mandelbrot kernel."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import json
import re
import subprocess
import tempfile
from pathlib import Path


def output(*args: str | Path) -> str:
    return subprocess.check_output(args, text=True)


def recurrence(disassembly: str) -> str:
    # The mixed object also defines a Carbon-native entry. Analyze the entry
    # whose address the shared C++ driver receives.
    (block,) = (
        b
        for b in disassembly.split("\n\n")
        if re.match(r"^[0-9a-f]+ <(?:Carbon::Main::)?MandelbrotRows\(int", b)
    )
    instructions = {}
    for line in block.splitlines()[1:]:
        match = re.match(r"\s*([0-9a-f]+):\s+(\S+)\s*(.*)", line)
        if match:
            address, opcode, operands = match.groups()
            instructions[int(address, 16)] = (opcode, operands.strip())

    loops = []
    for end, (opcode, operands) in instructions.items():
        if not opcode.startswith("j") or opcode == "jmp":
            continue
        start = int(operands.split()[0], 16)
        if start >= end or start not in instructions:
            continue
        body = [
            inst
            for address, inst in instructions.items()
            if start <= address <= end
        ]
        opcodes = [op for op, _ in body]
        if opcodes.count("imul") != 3 or "idiv" in opcodes or "call" in opcodes:
            continue
        # llvm-mca processes the sequence as a repeated block. Give both branch
        # instructions labels while preserving their positions and opcodes.
        lines = [".intel_syntax noprefix", "again:"]
        for op, operand in body:
            if op.startswith("j"):
                operand = (
                    "again"
                    if int(operand.split()[0], 16) == start
                    else "escaped"
                )
            lines.append(f"  {op} {operand}".rstrip())
        lines.append("escaped:")
        loops.append("\n".join(lines) + "\n")
    if len(loops) != 1:
        raise ValueError(f"Expected one scalar recurrence, found {len(loops)}.")
    return loops[0]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--carbon",
        required=True,
        help="Path to the installed nightly bin/carbon",
    )
    parser.add_argument("--mca", default="llvm-mca-22")
    parser.add_argument(
        "--output",
        type=Path,
        help="Optional JSON with assembly and model output",
    )
    args = parser.parse_args()
    src = Path(__file__).resolve().parents[1]
    clang = (
        Path(json.loads(output(args.carbon, "config", "--json"))["LLVM_BINDIR"])
        / "clang++"
    )
    result = {
        "cpu_model": "znver3",
        "iterations": 1000,
        "carbon": output(args.carbon, "version").strip(),
        "mca": output(args.mca, "--version").splitlines()[0],
        "kernels": {},
    }
    with tempfile.TemporaryDirectory() as work:
        obj = Path(work) / "kernel.o"
        for variant in ("cpp", "mixed"):
            if variant == "cpp":
                output(
                    clang,
                    "-std=c++17",
                    "-O3",
                    "-DNDEBUG",
                    "-c",
                    src / "mandelbrot.cpp",
                    "-o",
                    obj,
                )
            else:
                output(
                    args.carbon,
                    "compile",
                    "--optimize=speed",
                    f"--clang-arg=-I{src}",
                    f"--output={obj}",
                    src / "mandelbrot.carbon",
                )
            assembly = recurrence(
                output("objdump", "-drwC", "-Mintel", "--no-show-raw-insn", obj)
            )
            model = subprocess.run(
                [
                    args.mca,
                    "-mtriple=x86_64",
                    "-mcpu=znver3",
                    "-iterations=1000",
                    "-instruction-info=false",
                    "-resource-pressure=false",
                ],
                input=assembly,
                capture_output=True,
                check=True,
                text=True,
            )
            result["kernels"][variant] = {
                "assembly": assembly,
                "model": model.stdout,
            }
            print(variant)
            print(model.stdout.strip())
    if args.output:
        args.output.write_text(json.dumps(result, indent=2) + "\n")


if __name__ == "__main__":
    main()

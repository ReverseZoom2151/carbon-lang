"""Measure a fixed mixed-language edit sequence on the framed decoder."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""

import argparse
import gzip
import json
import os
import random
import tempfile
from pathlib import Path

from build import arguments, generate
from checks import smoke
from trials import build, edit, metadata, now, state, text_digest


def change(folder: Path, phase: str) -> None:
    if phase in ("shared", "private"):
        edit(folder, phase)
        return
    if phase == "crc":
        path = folder / "crc.impl.carbon"
        old = (
            "      let low: u32 = crc & 1;\n"
            "      crc >>= 1;\n"
            "      if (low != 0) { crc ^= 0x82F63B78; }"
        )
        new = (
            "      let mask: u32 = (0 as u32) - (crc & 1);\n"
            "      crc = (crc >> 1) ^ (0x82F63B78 & mask);"
        )
    else:
        path = folder / "frame_io.cpp"
        old, new = (
            "  chunk.resize(size);",
            "  chunk.reserve(8192);\n  chunk.resize(size);",
        )
    text = path.read_text()
    assert text.count(old) == 1
    path.write_text(text.replace(old, new))


def run(args: argparse.Namespace) -> None:
    arms = (1, 2)
    order = [arms, arms[::-1]] * (args.rounds // 2)
    if len(order) != args.rounds:
        raise ValueError("use an even round count")
    random.Random(args.seed).shuffle(order)
    report = metadata(args)
    rounds = []
    for i, sequence in enumerate([arms, *order]):
        with tempfile.TemporaryDirectory(dir=args.work) as temp:
            dirs = {a: Path(temp) / str(a) for a in arms}
            for arm, folder in dirs.items():
                generate(
                    folder, args.carbon, args.snappy_src, args.snappy_lib, arm
                )
                build(folder, args.jobs)
            rows = {a: {} for a in sequence}
            errors = 2
            private = False
            for phase in ("shared", "crc", "cpp", "private"):
                if phase == "shared":
                    errors = 65
                if phase == "private":
                    private = True
                text = []
                for arm in sequence:
                    folder = dirs[arm]
                    before = state(folder)
                    change(folder, phase)
                    wall, _ = build(folder, args.jobs)
                    after = state(folder)
                    touched = {
                        name
                        for name in after
                        if after[name][0] != before[name][0]
                    }
                    if phase in ("crc", "cpp", "private"):
                        target = {
                            "crc": "crc.impl.o",
                            "cpp": "frame_io.o",
                            "private": "compressed.impl.o",
                        }[phase]
                        assert touched == {target, "app"}, (phase, touched)
                    smoke(folder / "app", errors, private)
                    text.append(text_digest(folder / "app"))
                    idle, message = build(folder, args.jobs)
                    assert "no work to do" in message
                    rows[arm][phase] = {
                        "build_ms": wall,
                        "noop_ms": idle,
                        "touched": sorted(touched),
                    }
                assert text[0] == text[1], phase
            if i:
                rounds.append({"order": sequence, "times": rows})
    report["rounds"] = rounds
    report["finished"] = now()
    args.output.write_bytes(
        gzip.compress((json.dumps(report, indent=2) + "\n").encode(), mtime=0)
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    arguments(parser)
    parser.add_argument("--rounds", type=int, default=12)
    parser.add_argument("--seed", type=int, required=True)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--cpus", required=True)
    parser.add_argument("--work", type=Path)
    parser.add_argument("--output", type=Path, required=True)
    opt = parser.parse_args()
    opt.carbon = opt.carbon.absolute()
    opt.snappy_src = opt.snappy_src.resolve()
    opt.snappy_lib = opt.snappy_lib.resolve()
    os.sched_setaffinity(0, [int(cpu) for cpu in opt.cpus.split(",")])
    run(opt)

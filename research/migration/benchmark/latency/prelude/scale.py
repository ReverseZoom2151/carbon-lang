#!/usr/bin/env python3
"""Measure repeated imported-interface lookups as the number of impls grows."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import json
import os
import tempfile
import time
from pathlib import Path

from measure import balanced_orders, run
from summarize import row


def write_case(root: Path, size: int) -> None:
    library = ["package Bench;", "interface I { fn Run(); }"]
    consumer = ["import Bench;", "fn F() {"]
    for i in range(size):
        library += [f"class C{i} {{}}", f"impl C{i} as I {{ fn Run() {{}} }}"]
        consumer.append(f"  Bench.C{i}.(Bench.I.Run)();")
    (root / "many.carbon").write_text("\n".join(library) + "\n")
    (root / "use.carbon").write_text("\n".join(consumer + ["}"]) + "\n")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("baseline", type=Path)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("--scratch", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--cpu", type=int, default=24)
    parser.add_argument("--pairs", type=int, default=32)
    opts = parser.parse_args()
    os.sched_setaffinity(0, {opts.cpu})
    result = {"cpu": opts.cpu, "samples": {}, "summary": {}}
    with tempfile.TemporaryDirectory(dir=opts.scratch) as root:
        scratch = Path(root)
        for size in (1, 16, 64, 128):
            write_case(scratch, size)

            def check(arm: str) -> float:
                start = time.perf_counter_ns()
                run(
                    getattr(opts, arm),
                    "compile",
                    "--phase=check",
                    "--no-prelude-import",
                    "--no-include-carbon-core",
                    "many.carbon",
                    "use.carbon",
                    cwd=scratch,
                )
                return (time.perf_counter_ns() - start) / 1e6

            check("baseline")
            check("candidate")
            samples = [
                {"order": arms, **{a: check(a) for a in arms}}
                for arms in balanced_orders(opts.pairs, 61500 + size)
            ]
            result["samples"][size] = samples
            result["summary"][size] = row(samples, lambda r, a: r[a])
    opts.output.write_text(json.dumps(result, indent=2) + "\n")


if __name__ == "__main__":
    main()

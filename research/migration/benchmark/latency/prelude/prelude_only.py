#!/usr/bin/env python3
"""Measure a longer in-process check of the untouched Core prelude."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import json
import os
import tempfile
from pathlib import Path
from typing import Any

from measure import balanced_orders, run
from summarize import TO_MS, row


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("baseline", type=Path)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("--cpu", type=int, default=24)
    parser.add_argument("--pairs", type=int, default=32)
    parser.add_argument("--iterations", type=int, default=16)
    parser.add_argument("--scratch", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    opts = parser.parse_args()
    os.sched_setaffinity(0, {opts.cpu})
    tools = {a: getattr(opts, a).absolute() for a in ("baseline", "candidate")}
    samples = []
    with tempfile.TemporaryDirectory(dir=opts.scratch) as root:
        path = Path(root) / "result.json"
        for order in balanced_orders(opts.pairs, 17583):
            pair: dict[str, Any] = {"order": order}
            for a in order:
                run(
                    tools[a],
                    "--benchmark_filter=BM_PreludeCompile/Nothing$",
                    f"--benchmark_min_time={opts.iterations}x",
                    f"--benchmark_out={path}",
                    "--benchmark_out_format=json",
                )
                (record,) = json.loads(path.read_text())["benchmarks"]
                if (
                    record["name"] != "BM_PreludeCompile/Nothing"
                    or record["iterations"] != opts.iterations
                ):
                    raise ValueError(f"unexpected benchmark result: {record}")
                pair[a] = {
                    k: record[k]
                    for k in (
                        "iterations",
                        "cpu_time",
                        "real_time",
                        "time_unit",
                    )
                }
            samples.append(pair)
    result = {
        "cpu": opts.cpu,
        "samples": samples,
        "cpu_time": row(
            samples, lambda r, a: r[a]["cpu_time"] * TO_MS[r[a]["time_unit"]]
        ),
        "wall_time": row(
            samples, lambda r, a: r[a]["real_time"] * TO_MS[r[a]["time_unit"]]
        ),
    }
    opts.output.write_text(json.dumps(result, indent=2) + "\n")


if __name__ == "__main__":
    main()

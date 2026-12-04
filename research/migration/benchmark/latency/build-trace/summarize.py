#!/usr/bin/env python3
"""Recompute the paired timing and compiler phase tables from a trace run."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import gzip
import json
from collections.abc import Sequence
from pathlib import Path
from statistics import median


def describe(values: Sequence[float]) -> str:
    return f"{median(values):.2f} [{min(values):.2f}, {max(values):.2f}]"


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    directory = parser.parse_args().directory
    data = json.loads((directory / "timelines.json").read_text())
    with gzip.open(directory / "compiler-traces.json.gz", "rt") as file:
        traces = json.load(file)
    for phase in ("clean", "incremental_kernel", "incremental_header"):
        print(f"\n{phase} (ms)")
        records = [t["arms"] for t in data["uninstrumented"]]
        for arm in ("cpp", "mixed", "mixed_parallel"):
            runs = [r[arm][phase] for r in records]
            print(arm, describe([r["wall_ns"] / 1e6 for r in runs]))
            for name in runs[0]["events"]:
                events = [r["events"][name] for r in runs]
                print(
                    "  ",
                    name,
                    median(e["end_ms"] - e["start_ms"] for e in events),
                )
        for before, after in (
            ("mixed", "mixed_parallel"),
            ("cpp", "mixed_parallel"),
        ):
            ns = [
                (r[before][phase]["wall_ns"], r[after][phase]["wall_ns"])
                for r in records
            ]
            print(
                after, "minus", before, describe([(a - b) / 1e6 for b, a in ns])
            )
            print(
                "  relative change (%)",
                describe([100 * (a / b - 1) for b, a in ns]),
            )
        units = [t["mixed"][phase]["carbon_unit_phases_ns"] for t in traces]
        own = [
            next(v for k, v in u.items() if k.endswith("/mandelbrot.carbon"))
            for u in units
        ]
        print(
            "  Carbon benchmark unit (ms)",
            {k: round(median(u[k] / 1e6 for u in own), 2) for k in own[0]},
        )
        core_check = [
            sum(v["check"] for k, v in u.items() if "/lib/carbon/core/" in k)
            / 1e6
            for u in units
        ]
        print("  Core checking total per compile (ms)", describe(core_check))
        if phase != "incremental_header":
            times = [
                {
                    e["name"]: e["dur"] / 1e3
                    for e in t["cpp"][phase]["clang_time_traces"][
                        "mandelbrot.cpp"
                    ]["traceEvents"]
                    if e["name"].startswith("Total ")
                }
                for t in traces
            ]
            print(
                "  Clang benchmark unit (ms)",
                {
                    key: round(median(t[key] for t in times), 2)
                    for key in (
                        "Total ExecuteCompiler",
                        "Total Frontend",
                        "Total Backend",
                    )
                },
            )


if __name__ == "__main__":
    main()

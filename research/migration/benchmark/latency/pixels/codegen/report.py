#!/usr/bin/env python3
"""Report median time and paired time changes from experiment.py output."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import json
import sys
from pathlib import Path
from statistics import median
from typing import Any


def duration(metric: dict[str, Any], workload: str) -> int:
    if workload == "pairs":
        return metric["ns"]
    times = metric["image_ns"]
    return sum(times[:4]) if workload == "original" else sum(times[4:])


def summarize(path: Path) -> None:
    data = json.loads(path.read_text())
    print(
        f"\n{path.name} ({data['target_cpu']}, {len(data['timings'])} trials)"
    )
    for workload in ("pairs", "original", "additional"):
        prefix = "pair-" if workload == "pairs" else "image-"
        comparisons = [
            ("carbon", "cpp"),
            ("cpp-no-slp", "cpp"),
            ("cpp-no-loop", "cpp"),
            ("carbon", "cpp-no-slp"),
        ]
        comparisons += (
            [("carbon-inline", "carbon")]
            if workload == "pairs"
            else [("carbon4", "cpp4")]
        )
        series = {
            key.removeprefix(prefix): [
                duration(trial[key], workload) for trial in data["timings"]
            ]
            for key in data["code"]
            if key.startswith(prefix)
        }
        print(
            workload
            + " median [ms]: "
            + ", ".join(f"{k} {median(v) / 1e6:.2f}" for k, v in series.items())
        )
        for treatment, reference in comparisons:
            ratios = [
                100 * (t / r - 1)
                for t, r in zip(series[treatment], series[reference])
            ]
            print(
                f"  {treatment} vs {reference}: "
                f"{median(ratios):+.2f}% paired median"
                f" ({sum(r < 0 for r in ratios)}/{len(ratios)} faster)"
            )


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        summarize(Path(arg))

#!/usr/bin/env python3
"""Report paired differences in milliseconds. Negative means faster."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import json
import random
import statistics
from collections.abc import Callable
from pathlib import Path
from typing import Any

TO_MS = {"ns": 1e-6, "us": 1e-3, "ms": 1, "s": 1000}


def row(
    data: list[dict[str, Any]], get: Callable[[dict[str, Any], str], float]
) -> dict[str, Any]:
    baseline, candidate = (
        [get(record, arm) for record in data]
        for arm in ("baseline", "candidate")
    )
    diffs = [b - a for a, b in zip(baseline, candidate, strict=True)]
    rng = random.Random(1903)
    bootstrap = sorted(
        statistics.median(rng.choices(diffs, k=len(diffs))) for _ in range(5000)
    )
    return {
        "pairs": len(diffs),
        "baseline_ms": statistics.median(baseline),
        "candidate_ms": statistics.median(candidate),
        "paired_delta_ms": statistics.median(diffs),
        "bootstrap_95_percent_interval_ms": [bootstrap[124], bootstrap[4874]],
        "improved_pairs": sum(d < 0 for d in diffs),
        "tied_pairs": diffs.count(0),
    }


def summarize(data: dict[str, Any]) -> dict[str, Any]:
    result = {"callgrind": data["callgrind"]}
    result["rebuild"] = {
        name: row(data["rebuilds"], lambda r, a: r[a][name])
        for name in ("wall_ms", "mandelbrot.carbon.o", "mandelbrot_bench")
    }
    if not data["prelude"]:
        return result
    result["prelude_cpu"] = {
        case: row(
            data["prelude"],
            lambda r, a: (
                r[a][case]["cpu_time"] * TO_MS[r[a][case]["time_unit"]]
            ),
        )
        for case in data["prelude"][0]["baseline"]
    }
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("data", type=Path)
    print(
        json.dumps(
            summarize(json.loads(parser.parse_args().data.read_text())),
            indent=2,
        )
    )

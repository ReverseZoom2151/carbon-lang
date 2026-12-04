#!/usr/bin/env python3
"""Recompute paired comparisons from either saved benchmark format."""

import argparse
import json
from pathlib import Path
import statistics


VARIANTS = ("cpp", "mixed")
MODES = ("tile", "row")
METRICS = ("kernel_ns", "process_wall_ns")
PHASES = {
    "clean": "Clean build",
    "incremental_kernel": "Kernel rebuild",
    "incremental_header": "Header rebuild",
    "noop_after_clean": "No-op after clean",
    "noop_after_kernel": "No-op after kernel edit",
    "noop_after_header": "No-op after header edit",
}


def describe(samples):
    return {"count": len(samples), "min": min(samples),
            "median": statistics.median(samples), "max": max(samples)}


def compare(cpp, mixed):
    delta = [m - c for c, m in zip(cpp, mixed, strict=True)]
    return {"cpp": describe(cpp), "mixed": describe(mixed),
            "mixed_minus_cpp": describe(delta)}


def comparisons(data):
    rows = {}
    for phase, name in PHASES.items():
        rows[name] = compare(*(
            [s["wall_ns"] for s in data["build_samples"][v][phase]] for v in VARIANTS
        ))

    if "runtime_trials" in data:
        trials = [trial["samples"] for trial in data["runtime_trials"]]
        modes = MODES
    else:
        # The original harness appended each language's sample at the same
        # trial index, even when that language ran second.
        original = data["runtime_samples"]
        trials = [{"cpp_tile": c, "mixed_tile": m}
                  for c, m in zip(original["cpp"], original["mixed"], strict=True)]
        modes = ("tile",)

    for metric, label in zip(METRICS, ("timed loop", "process wall"), strict=True):
        for mode in modes:
            rows[f"{mode.title()} {label}"] = compare(*(
                [trial[f"{v}_{mode}"][metric] for trial in trials] for v in VARIANTS
            ))
        if "row" in modes:
            # First form row-minus-tile within each language and quartet.
            # The last column then compares those two changes within that quartet.
            rows[f"Row minus tile, {label}"] = compare(*(
                [trial[f"{v}_row"][metric] - trial[f"{v}_tile"][metric]
                 for trial in trials] for v in VARIANTS
            ))
    return rows


def table(rows):
    def cell(stats):
        return (f"{stats['median'] / 1e6:.2f} "
                f"[{stats['min'] / 1e6:.2f}, {stats['max'] / 1e6:.2f}]")

    print("| Metric (ms) | Trials | C++ | Mixed | Paired mixed minus C++ |")
    print("| --- | ---: | ---: | ---: | ---: |")
    for name, row in rows.items():
        values = " | ".join(cell(row[k]) for k in ("cpp", "mixed", "mixed_minus_cpp"))
        print(f"| {name} | {row['cpp']['count']} | {values} |")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("result", type=Path)
    args = parser.parse_args()
    table(comparisons(json.loads(args.result.read_text())))

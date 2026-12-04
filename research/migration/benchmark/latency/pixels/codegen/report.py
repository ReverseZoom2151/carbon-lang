#!/usr/bin/env python3
"""Report median time and paired time changes from experiment.py output."""

import json
from pathlib import Path
from statistics import median
import sys


def duration(metric, workload):
    if workload == "pairs":
        return metric["ns"]
    times = metric["image_ns"]
    return sum(times[:4]) if workload == "original" else sum(times[4:])


def summarize(path):
    data = json.loads(path.read_text())
    print(f"\n{path.name} ({data['target_cpu']}, {len(data['timings'])} trials)")
    for workload in ("pairs", "original", "additional"):
        prefix = "pair-" if workload == "pairs" else "image-"
        comparisons = [("carbon", "cpp"), ("cpp-no-slp", "cpp"), ("cpp-no-loop", "cpp"),
                       ("carbon", "cpp-no-slp")]
        comparisons += ([("carbon-inline", "carbon")] if workload == "pairs"
                        else [("carbon4", "cpp4")])
        series = {key.removeprefix(prefix):
                  [duration(trial[key], workload) for trial in data["timings"]]
                  for key in data["code"] if key.startswith(prefix)}
        print(workload + " median [ms]: " + ", ".join(
            f"{k} {median(v)/1e6:.2f}" for k, v in series.items()))
        for treatment, reference in comparisons:
            ratios = [100 * (t / r - 1) for t, r in zip(series[treatment], series[reference])]
            print(f"  {treatment} vs {reference}: {median(ratios):+.2f}% paired median"
                  f" ({sum(r < 0 for r in ratios)}/{len(ratios)} faster)")


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        summarize(Path(arg))

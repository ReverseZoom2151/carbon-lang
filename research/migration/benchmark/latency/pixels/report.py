#!/usr/bin/env python3
"""Recompute paired medians and observed ranges from a pixel session."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import json
from collections import Counter
from pathlib import Path
from statistics import median

PAIRS = [
    ("mixed1", "cpp1"),
    ("cpp2", "cpp1"),
    ("mixed2", "mixed1"),
    ("mixed2", "cpp2"),
    ("cpp4", "cpp1"),
    ("mixed4", "mixed1"),
    ("mixed4", "cpp4"),
]


def report(path: Path) -> None:
    data = json.loads(path.read_text())
    print(f"## {path.name}\n")
    for group in data["cases"]:
        print(f"### {group.title()} images\n")
        print(
            "| Candidate minus reference | Inner median [min, max], ms | "
            "Inner change | "
            "Wall median [min, max], ms |"
        )
        print("| --- | ---: | ---: | ---: |")
        trials = [t[group] for t in data["trials"]]
        labels = set(data["kernels"])
        for i in range(0, len(trials), 6):
            block = [t["order"] for t in trials[i : i + 6]]
            assert len(block) == 6 and all(set(o) == labels for o in block)
            assert all(len(set(col)) == 6 for col in zip(*block))
            transitions = Counter(
                pair for order in block for pair in zip(order, order[1:])
            )
            assert len(transitions) == 30 and set(transitions.values()) == {1}
        for a, b in PAIRS:
            stats = []
            for name in ("inner_ns", "wall_ns"):
                delta = [
                    (t["samples"][a][name] - t["samples"][b][name]) / 1e6
                    for t in trials
                ]
                relative = [
                    (t["samples"][a][name] / t["samples"][b][name] - 1) * 100
                    for t in trials
                ]
                stats.append(
                    f"{median(delta):+.3f} "
                    f"[{min(delta):+.3f}, {max(delta):+.3f}]"
                )
                if name == "inner_ns":
                    stats.append(f"{median(relative):+.2f}%")
            print(f"| {a} - {b} | {' | '.join(stats)} |")
        print()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("sessions", nargs="+", type=Path)
    for path in parser.parse_args().sessions:
        report(path)

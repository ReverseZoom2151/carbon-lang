#!/usr/bin/env python3
"""Verify raw action traces and summarize paired Carbon and C++ build times."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""

import argparse
import gzip
import json
import random
from collections import Counter, defaultdict
from collections.abc import Sequence
from pathlib import Path
from statistics import median, quantiles
from typing import Any

from study import LANGS, leaf


def describe(values: Sequence[float]) -> dict[str, float]:
    q = quantiles(values, n=4, method="inclusive")
    return {"median": median(values), "q1": q[0], "q3": q[2]}


def paired(pairs: Sequence[dict[str, Any]]) -> dict[str, Any]:
    deltas = [
        p["carbon"]["wall_ns"] / 1e6 - p["cpp"]["wall_ns"] / 1e6 for p in pairs
    ]
    rng = random.Random(30521)
    samples = sorted(
        median(rng.choices(deltas, k=len(deltas))) for _ in range(5000)
    )
    out: dict[str, Any] = {
        "pairs": len(deltas),
        "paired_delta_ms": describe(deltas),
        "delta_bootstrap_95_ms": [samples[124], samples[4874]],
        "carbon_faster_pairs": sum(v < 0 for v in deltas),
    }
    for lang in LANGS:
        rows = [p[lang] for p in pairs]
        out[lang] = {
            "wall_ms": describe([row["wall_ns"] / 1e6 for row in rows]),
            "action_counts": sorted({len(row["events"]) for row in rows}),
            "sum_action_ms": describe(
                [
                    sum(end - begin for _, begin, end in row["events"])
                    for row in rows
                ]
            ),
        }
    return out


def verify(data: dict[str, Any]) -> None:
    sizes = {int(n) for n in data["samples"]}
    if len(data["fanout_order"]) != data["pairs"] or any(
        sorted(order) != sorted(sizes) for order in data["fanout_order"]
    ):
        raise ValueError("the recorded size order disagrees with the trials")
    for fanout, trials in data["samples"].items():
        n = int(fanout)
        leaves = {leaf(i) + ".o" for i in range(n)}
        targets = {
            "clean": leaves | {"main.o", "app"},
            "noop": set(),
            "api": leaves | {"app"},
            "private": {"leaf000.o", "app"},
        }
        if len(trials) != data["pairs"]:
            raise ValueError(f"{n}: missing trials")
        orders = defaultdict(Counter)
        for i, t in enumerate(trials):
            bias, delta = 2, 0
            phases = [p["phase"] for p in t["phases"]]
            if (
                len(phases) != 4
                or phases[:2] != ["clean", "noop"]
                or set(phases[2:]) != {"api", "private"}
            ):
                raise ValueError(f"{n}: bad phase sequence {phases}")
            orders["edits"][phases[2]] += 1
            previous = {lang: {} for lang in LANGS}
            for p in t["phases"]:
                phase = p["phase"]
                if phase == "api":
                    bias = 4
                if phase == "private":
                    delta = 1
                groups, tail = divmod(n, 3)
                expected_checksum = (
                    6 * groups
                    + tail * (tail + 1) // 2
                    + n * bias
                    + n // 2
                    + delta
                )
                if sorted(p["order"]) != sorted(LANGS):
                    raise ValueError(f"{n}: malformed language order")
                orders[phase][p["order"][0]] += 1
                for lang in LANGS:
                    row = p[lang]
                    names = [name for name, begin, end in row["events"]]
                    if (
                        sorted(names) != sorted(targets[phase])
                        or row["checksum"] != expected_checksum
                    ):
                        raise ValueError(
                            f"{lang}/{n}/{i}/{phase}: "
                            "actions or checksum disagree"
                        )
                    if row["wall_ns"] <= 0 or any(
                        end < begin or begin < 0
                        for _, begin, end in row["events"]
                    ):
                        raise ValueError(
                            f"{lang}/{n}/{i}/{phase}: invalid timing"
                        )
                    if i == 0:
                        hashes = row["sha256"]
                        changed = {
                            k
                            for k, v in hashes.items()
                            if previous[lang].get(k) != v
                        }
                        if (
                            set(hashes) != targets["clean"]
                            or changed != targets[phase]
                        ):
                            raise ValueError(
                                f"{lang}/{n}/{phase}: file hashes disagree"
                            )
                        previous[lang] = hashes
        if any(
            len(counts) != 2 or set(counts.values()) != {data["pairs"] // 2}
            for counts in orders.values()
        ):
            raise ValueError(f"{n}: unbalanced trial order")


def main(paths: Sequence[Path]) -> dict[str, Any]:
    series = defaultdict(list)
    sessions = {}
    descriptor = None
    for path in paths:
        data = json.loads(gzip.decompress(path.read_bytes()))
        verify(data)
        setup = {
            k: data[k]
            for k in (
                "cpu_model",
                "cpus",
                "carbon_sha256",
                "clang_sha256",
                "clang_version",
                "ninja",
                "carbon_flags",
                "cpp_flags",
                "link_flags",
                "generator_sha256",
            )
        }
        if descriptor is not None and descriptor != setup:
            raise ValueError(
                "inconsistent toolchains, flags, generator or affinity"
            )
        descriptor = setup
        session = defaultdict(list)
        for fanout, trials in data["samples"].items():
            for trial in trials:
                for phase in trial["phases"]:
                    key = f"j{data['jobs']}/n{fanout}/{phase['phase']}"
                    session[key].append(phase)
                    series[key].append(phase)
        sessions[path.name] = {
            key: paired(rows) for key, rows in session.items()
        }
    return {
        "session": sessions,
        "pooled": {key: paired(rows) for key, rows in series.items()},
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("records", type=Path, nargs="+")
    args = parser.parse_args()
    print(json.dumps(main(args.records), indent=2))

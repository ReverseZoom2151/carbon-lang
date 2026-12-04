#!/usr/bin/env python3
"""Verify the rebuild trials and summarize the independent driver audit."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""

import argparse
import collections
import gzip
import json
import random
import statistics
from pathlib import Path
from typing import Any

from workflow import study


def read(path: Path) -> dict[str, Any]:
    return json.loads(gzip.decompress(path.read_bytes()))


def traces(path: Path) -> dict[str, Any]:
    data = read(path)
    source = Path(__file__).parent
    for name, digest in data["source_sha256"].items():
        assert study.digest(source / name) == digest
    assert study.digest(source.parent / "study.py") == data["workload_sha256"]
    n = data["fanout"]
    leaves = {f"leaf{i:03d}.o" for i in range(n)}
    outputs = {
        "api": leaves | {"app"},
        "private": {"leaf000.o", "app"},
        "clean": leaves | {"main.o", "app"},
        "noop": set(),
    }
    first: dict[str, collections.Counter[str]] = collections.defaultdict(
        collections.Counter
    )
    for trial in data["rounds"]:
        assert [row["phase"] for row in trial[:2]] == ["clean", "noop"]
        assert {row["phase"] for row in trial[2:]} == {"api", "private"}
        first["edits"][trial[2]["phase"]] += 1
        bias, delta = 2, 0
        for row in trial:
            phase = row["phase"]
            assert sorted(row["order"]) == sorted(data["arms"])
            first[phase][row["order"][0]] += 1
            if phase == "api":
                bias = 4
            if phase == "private":
                delta = 1
            for arm in data["arms"]:
                run = row[arm]
                assert set(run["changed"]) == outputs[phase]
                assert run["checksum"] == (
                    sum((i % 3 + 1) + (i % 2) for i in range(n))
                    + n * bias
                    + delta
                )
                assert run["wall_ns"] > 0
                events = run["ninja_events"]
                names = [name for name, start, end in events]
                expected = outputs[phase]
                if phase == "private" and arm not in ("1", "cpp"):
                    expected = {"app"} | {
                        f"leaf{i:03d}.o" for i in range(min(n, int(arm)))
                    }
                assert sorted(names) == sorted(expected)
                assert all(0 <= start <= end for _, start, end in events)
    for counts in first.values():
        assert max(counts.values()) - min(counts.values()) <= 1
    return data


def main(folder: Path) -> dict[str, Any]:
    runs = [
        traces(folder / filename)
        for filename in (
            "screen.json.gz",
            "session-a.json.gz",
            "session-b.json.gz",
        )
    ]
    setup = [
        "cpus",
        "fanout",
        "jobs",
        "driver_sha256",
        "clang_sha256",
        "cpp_flags",
        "carbon_flags",
        "link_flags",
        "source_sha256",
    ]
    assert all(all(run[k] == runs[0][k] for k in setup) for run in runs)
    audit = read(folder / "audit.json.gz")
    assert audit["audit_sha256"] == study.digest(
        Path(__file__).with_name("audit.py")
    )
    assert audit["driver_sha256"] == runs[0]["driver_sha256"]
    assert audit["cpus"] == runs[0]["cpus"] and audit["jobs"] == runs[0]["jobs"]
    assert audit["n"] == runs[0]["fanout"]
    result: dict[str, Any] = {}
    for arm, observed in audit["arms"].items():
        reports: dict[str, collections.Counter[str]] = collections.defaultdict(
            collections.Counter
        )
        for job in observed["phases"]:
            for group, values in job["phase_sums"].items():
                reports[group]["units"] += values["units"]
                reports[group].update(values["phase_ns"])
        compiles = [e for e in observed["calls"] if e["args"][0] == "compile"]
        links = [e for e in observed["calls"] if e["args"][0] == "link"]
        assert len(links) == 1
        assert set(links[0]["args"][3:]) == (
            {"main.o"} | {f"leaf{i:03d}.o" for i in range(audit["n"])}
        )
        private = observed["private_calls"]
        assert sorted(e["args"][0] for e in private) == ["compile", "link"]
        assert any(e["args"][-1] == "leaf000.impl.carbon" for e in private)
        result[arm] = {
            "compiles": len(compiles),
            "highest_driver_rss_mib": max(e["rss_kib"] for e in compiles)
            / 1024,
            "median_peak_tree_rss_mib": statistics.median(
                item["peak_sum_rss_kib"] / 1024 for item in observed["memory"]
            ),
            "phase_ns": reports,
            "extra_objects": len(observed["outputs"]["additional_api_objects"]),
            "extra_bytes": sum(
                observed["outputs"]["additional_api_objects"].values()
            ),
            "linked_text_sha256": observed["outputs"]["linked_text_sha256"],
            "diagnostics": observed["diagnostics"]["messages"],
        }
    cpp_deltas = [
        (r["8"]["wall_ns"] - r["cpp"]["wall_ns"]) / 1e6
        for session in runs[1:]
        for rows in session["rounds"]
        for r in rows
        if r["phase"] == "api"
    ]
    rng = random.Random(97134)
    resamples = sorted(
        statistics.median(rng.choices(cpp_deltas, k=len(cpp_deltas)))
        for _ in range(5000)
    )
    result["shared_batch_minus_cpp_ms"] = {
        "paired_median": statistics.median(cpp_deltas),
        "95_percent_interval": [resamples[124], resamples[4874]],
        "batch_faster_pairs": sum(v < 0 for v in cpp_deltas),
    }
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "directory", type=Path, default=Path(__file__).parent, nargs="?"
    )
    print(json.dumps(main(parser.parse_args().directory), indent=2))

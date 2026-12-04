#!/usr/bin/env python3
"""Measure alternate rebuild workflows on the same generated program."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""

import argparse
import gzip
import json
import os
import platform
import random
import statistics
import subprocess
import tempfile
import time
from pathlib import Path
from typing import Any

from workflow import generate, study


def project(root: Path, arm: str, driver: Path, clang: Path, n: int) -> Path:
    generate(root, driver, clang, n, 1 if arm == "cpp" else int(arm))
    return root / ("cpp" if arm == "cpp" else "carbon")


def targets(n: int) -> set[str]:
    return {f"{study.leaf(i)}.o" for i in range(n)} | {"main.o", "app"}


def edits(folder: Path, phase: str, bias: int) -> None:
    if phase == "api":
        study.shared_api(folder, folder.name, bias)
    elif phase == "private":
        study.leaf_impl(folder, folder.name, 0, 1)


def measure(
    folder: Path,
    n: int,
    jobs: int,
    phase: str,
    checksum: int,
    arm: str,
    previous: dict[str, tuple[int, str]],
) -> tuple[dict[str, Any], dict[str, tuple[int, str]]]:
    log = folder / ".ninja_log"
    offset = log.stat().st_size if log.exists() else 0
    start = time.perf_counter_ns()
    run = subprocess.run(
        ["ninja", "-j", str(jobs)], cwd=folder, capture_output=True
    )
    wall_ns = time.perf_counter_ns() - start
    if run.returncode:
        raise RuntimeError(run.stdout.decode() + run.stderr.decode())
    actual = study.command([folder / "app"])
    assert actual == f"{checksum}\n", (actual, checksum)
    expected = {
        "clean": targets(n),
        "noop": set(),
        "private": {"leaf000.o", "app"},
        "api": targets(n) - {"main.o"},
    }[phase]
    state = {
        name: ((folder / name).stat().st_mtime_ns, study.digest(folder / name))
        for name in sorted(targets(n))
    }
    touched = {
        name
        for name, st in state.items()
        if name not in previous or previous[name][0] != st[0]
    }
    changed = {
        name
        for name, st in state.items()
        if name not in previous or previous[name][1] != st[1]
    }
    assert touched == changed == expected, (phase, touched, changed, expected)
    with log.open("rb") as f:
        f.seek(offset)
        events = [
            [r[3], int(r[0]), int(r[1])]
            for line in f.read().decode().splitlines()
            if not line.startswith("#")
            for r in [line.split("\t")]
        ]
    ninja_outputs = {name for name, _, _ in events}
    expected_log = expected
    if phase == "private" and arm not in ("1", "cpp"):
        expected_log = {"app"} | {
            study.leaf(i) + ".o" for i in range(min(n, int(arm)))
        }
    assert ninja_outputs == expected_log and len(events) == len(expected_log)
    assert ("no work to do" in run.stdout.decode()) == (phase == "noop")
    return {
        "wall_ns": wall_ns,
        "checksum": checksum,
        "changed": sorted(changed),
        "ninja_events": events,
    }, state


def record(args: argparse.Namespace) -> None:
    driver, clang, conf = study.locate(args.carbon)
    os.sched_setaffinity(0, {int(cpu) for cpu in args.cpus.split(",")})
    rng = random.Random(args.seed)
    arms = args.arms.split(",")
    if len(set(arms)) != len(arms) or len(arms) < 2:
        raise ValueError("specify two or more distinct arms")
    if args.rounds < 2 or args.rounds % 2:
        raise ValueError("an even round count balances edit order")
    phases = study.orders(args.rounds, rng, ["api", "private"])
    # Rotate first position equally often within a block. Shuffle each block.
    orders = {}
    for phase in ("clean", "noop", "api", "private"):
        schedule = []
        while len(schedule) < args.rounds:
            base = rng.sample(arms, len(arms))
            block = [base[i:] + base[:i] for i in range(len(arms))]
            rng.shuffle(block)
            schedule.extend(block)
        orders[phase] = schedule
    data = {
        "started_utc": study.now(),
        "seed": args.seed,
        "jobs": args.jobs,
        "arms": arms,
        "fanout": args.fanout,
        "cpus": sorted(os.sched_getaffinity(0)),
        "platform": platform.platform(),
        "cpu_model": next(
            row.split(":", 1)[1].strip()
            for row in Path("/proc/cpuinfo").read_text().splitlines()
            if row.startswith("model name")
        ),
        "carbon": conf["VERSION"],
        "install_digest": conf["INSTALL_DIGEST"],
        "driver_sha256": study.digest(driver),
        "clang_sha256": study.digest(clang),
        "clang_version": study.command([clang, "--version"]).strip(),
        "ninja": study.command(["ninja", "--version"]).strip(),
        "driver": str(driver),
        "clang": str(clang),
        "carbon_flags": study.CARBON_FLAGS,
        "cpp_flags": study.CPP_FLAGS,
        "link_flags": f"--target={study.TRIPLE}",
        "load_start": os.getloadavg(),
        "source_sha256": {
            name: study.digest(Path(__file__).with_name(name))
            for name in ["compile_group.sh", "trials.py", "workflow.py"]
        },
        "workload_sha256": study.digest(
            Path(__file__).resolve().parents[1] / "study.py"
        ),
        "rounds": [],
    }
    for i in range(-1, args.rounds):
        with tempfile.TemporaryDirectory(dir=args.scratch) as fresh:
            folders = {
                arm: project(Path(fresh) / arm, arm, driver, clang, args.fanout)
                for arm in arms
            }
            previous: dict[str, dict[str, tuple[int, str]]] = {
                arm: {} for arm in arms
            }
            rows = []
            bias, delta = 2, 0
            for phase in ["clean", "noop", *phases[i]]:
                if phase == "api":
                    bias = 4
                elif phase == "private":
                    delta = 1
                order = orders[phase][i]
                pair: dict[str, Any] = {"phase": phase, "order": order}
                for arm in order:
                    edits(folders[arm], phase, bias)
                    pair[arm], previous[arm] = measure(
                        folders[arm],
                        args.fanout,
                        args.jobs,
                        phase,
                        study.checksum(args.fanout, bias, delta),
                        arm,
                        previous[arm],
                    )
                rows.append(pair)
            if i >= 0:
                data["rounds"].append(rows)
                print(f"Finished {i + 1}/{args.rounds} rounds.", flush=True)
    data.update(finished_utc=study.now(), load_end=os.getloadavg())
    args.output.write_bytes(gzip.compress(json.dumps(data).encode(), mtime=0))


def summary(paths: list[Path]) -> dict[str, Any]:
    groups: dict[str, list[dict[str, Any]]] = {}
    for path in paths:
        data = json.loads(gzip.decompress(path.read_bytes()))
        for rows in data["rounds"]:
            for row in rows:
                groups.setdefault(row["phase"], []).append(row)
    result = {}
    for phase, rows in groups.items():
        result[phase] = {}
        for arm in rows[0]["order"]:
            values = [row[arm]["wall_ns"] / 1e6 for row in rows]
            deltas = [
                v - row["1"]["wall_ns"] / 1e6 for v, row in zip(values, rows)
            ]
            rng = random.Random(97134)
            boots = sorted(
                statistics.median(rng.choices(deltas, k=len(rows)))
                for _ in range(5000)
            )
            result[phase][arm] = {
                "pairs": len(values),
                "median_ms": statistics.median(values),
                "median_paired_delta_ms": statistics.median(deltas),
                "delta_95_ms": [boots[124], boots[4874]],
                "faster_pairs": sum(v < 0 for v in deltas),
            }
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="action", required=True)
    run = sub.add_parser("run")
    run.add_argument("--carbon", default=os.environ.get("CARBON", "carbon"))
    run.add_argument("--fanout", type=int, default=32)
    run.add_argument(
        "--arms", required=True, help="size 1 is baseline; cpp adds C++"
    )
    run.add_argument("--jobs", type=int, default=4)
    run.add_argument("--rounds", required=True, type=int)
    run.add_argument("--seed", required=True, type=int)
    run.add_argument("--cpus", required=True)
    run.add_argument("--scratch", type=Path)
    run.add_argument("--output", required=True, type=Path)
    report = sub.add_parser("report")
    report.add_argument("paths", nargs="+", type=Path)
    args = parser.parse_args()
    if args.action == "run":
        if args.output.exists():
            parser.error("output already exists")
        record(args)
    else:
        print(json.dumps(summary(args.paths), indent=2))

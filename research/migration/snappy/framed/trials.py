"""Measure paired mixed-project builds and separately sample peak memory."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""

import argparse
import gzip
import hashlib
import json
import os
import platform
import random
import statistics
import subprocess
import tempfile
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from build import FLAGS, HERE, UNITS, arguments, generate
from checks import smoke

ARMS = (1, 2, 6)
OUTPUTS = [*(u + ".o" for u in UNITS), "frame_io.o", "app"]


def digest(path: Path) -> str:
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def now() -> str:
    return datetime.now(timezone.utc).isoformat()


def command(args: list[str | Path]) -> str:
    return subprocess.check_output(args, text=True).strip()


def metadata(args: argparse.Namespace) -> dict[str, Any]:
    config = json.loads(command([args.carbon, "config", "--json"]))
    clang = Path(config["LLVM_BINDIR"]) / "clang++"
    return {
        "started": now(),
        "cpus": sorted(os.sched_getaffinity(0)),
        "jobs": args.jobs,
        "cpu": next(
            line.split(":", 1)[1].strip()
            for line in Path("/proc/cpuinfo").read_text().splitlines()
            if line.startswith("model name")
        ),
        "kernel": platform.release(),
        "version": config["VERSION"],
        "install_digest": config["INSTALL_DIGEST"],
        "driver_sha256": digest(args.carbon),
        "clang_version": command([clang, "--version"]),
        "ninja": command(["ninja", "--version"]),
        "carbon_flags": FLAGS,
        "source_commit": command(
            ["git", "-C", args.snappy_src, "rev-parse", "HEAD"]
        ),
        "snappy_sha256": digest(args.snappy_lib / "libsnappy.a"),
        "load_start": os.getloadavg(),
        "seed": args.seed,
        "project_sha256": {
            p.name: digest(p)
            for p in sorted(HERE.iterdir())
            if p.suffix in (".carbon", ".cpp", ".h", ".sh", ".py")
        },
    }


def edit(folder: Path, phase: str) -> None:
    if phase == "shared":
        file = folder / "frame.carbon"
        old, new = "alias DataError = 2;", "alias DataError = 65;"
    elif phase == "private":
        file = folder / "compressed.impl.carbon"
        old = "    return DataError;\n  }\n  return VerifyAndWrite"
        new = "    return 7;\n  }\n  return VerifyAndWrite"
    else:
        return
    text = file.read_text()
    assert text.count(old) == 1
    file.write_text(text.replace(old, new))


def state(folder: Path) -> dict[str, tuple[int, str]]:
    return {
        name: ((folder / name).stat().st_mtime_ns, digest(folder / name))
        for name in OUTPUTS
        if (folder / name).exists()
    }


def build(folder: Path, jobs: int) -> tuple[float, str]:
    start = time.perf_counter_ns()
    run = subprocess.run(
        ["ninja", "-j", str(jobs)], cwd=folder, capture_output=True
    )
    elapsed = (time.perf_counter_ns() - start) / 1e6
    if run.returncode:
        raise RuntimeError(run.stdout.decode() + run.stderr.decode())
    return elapsed, run.stdout.decode()


def expected_touches(phase: str) -> set[str]:
    return {
        "clean": set(OUTPUTS),
        "noop": set(),
        "private": {"compressed.impl.o", "app"},
        "shared": set(OUTPUTS) - {"frame_io.o"},
    }[phase]


def text_digest(app: Path) -> str:
    with tempfile.TemporaryDirectory() as temp:
        dest = Path(temp) / "code"
        subprocess.run(
            ["objcopy", "-O", "binary", "--only-section=.text", app, dest],
            check=True,
        )
        return digest(dest)


def schedule(rounds: int, rng: random.Random) -> list[list[int]]:
    groups = []
    for _ in range((rounds + 2) // 3):
        base = rng.sample(ARMS, 3)
        block = [base[i:] + base[:i] for i in range(3)]
        rng.shuffle(block)
        groups.extend(block)
    return groups[:rounds]


def trials(args: argparse.Namespace, result: dict[str, Any]) -> None:
    if args.rounds % 6 != 0:
        raise ValueError("use a multiple of six rounds to balance order")
    rng = random.Random(args.seed)
    phases = ("clean", "noop", "shared", "private")
    orders = {phase: schedule(args.rounds, rng) for phase in phases}
    edit_order = [("shared", "private"), ("private", "shared")] * (
        args.rounds // 2
    )
    rng.shuffle(edit_order)
    result["rounds"] = []
    for i in range(-1, args.rounds):
        with tempfile.TemporaryDirectory(dir=args.work) as temp:
            dirs = {arm: Path(temp) / str(arm) for arm in ARMS}
            for arm, folder in dirs.items():
                generate(
                    folder, args.carbon, args.snappy_src, args.snappy_lib, arm
                )
            errors = 2
            private = False
            previous = {arm: {} for arm in ARMS}
            record = {}
            for phase in ("clean", "noop", *edit_order[max(0, i)]):
                if phase == "shared":
                    errors = 65
                if phase == "private":
                    private = True
                rows = []
                for arm in orders[phase][max(0, i)]:
                    folder = dirs[arm]
                    edit(folder, phase)
                    wall, output = build(folder, args.jobs)
                    assert ("no work to do" in output) == (phase == "noop")
                    after = state(folder)
                    touched = {
                        name
                        for name, pair in after.items()
                        if previous[arm].get(name, (0, ""))[0] != pair[0]
                    }
                    changed = {
                        name
                        for name, pair in after.items()
                        if previous[arm].get(name, (0, ""))[1] != pair[1]
                    }
                    assert touched == expected_touches(phase), (
                        phase,
                        arm,
                        touched,
                    )
                    smoke(folder / "app", errors, private)
                    rows.append(
                        {
                            "arm": arm,
                            "ms": wall,
                            "touched": sorted(touched),
                            "changed": sorted(changed),
                            "text_sha256": text_digest(folder / "app"),
                        }
                    )
                    previous[arm] = after
                assert len({row["text_sha256"] for row in rows}) == 1, (
                    phase,
                    rows,
                )
                record[phase] = rows
            if i >= 0:
                result["rounds"].append(record)


def sample_tree(pid: int) -> int:
    total = 0
    queue = [pid]
    while queue:
        child = queue.pop()
        try:
            proc = Path(f"/proc/{child}")
            status = (proc / "status").read_text()
            total += sum(
                int(line.split()[1])
                for line in status.splitlines()
                if line.startswith("VmRSS:")
            )
            queue.extend(
                int(c)
                for c in (proc / f"task/{child}/children").read_text().split()
            )
        except (FileNotFoundError, ProcessLookupError):
            pass
    return total


def memory(args: argparse.Namespace, result: dict[str, Any]) -> None:
    result["peak_tree_rss_kib"] = []
    rng = random.Random(args.seed)
    for order in schedule(args.rounds, rng):
        sample = {}
        with tempfile.TemporaryDirectory(dir=args.work) as temp:
            for arm in order:
                folder = Path(temp) / str(arm)
                generate(
                    folder, args.carbon, args.snappy_src, args.snappy_lib, arm
                )
                build(folder, args.jobs)
                edit(folder, "shared")
                with subprocess.Popen(
                    ["ninja", "-j", str(args.jobs)],
                    cwd=folder,
                    stdout=subprocess.DEVNULL,
                ) as proc:
                    peak = 0
                    while proc.poll() is None:
                        peak = max(peak, sample_tree(proc.pid))
                        time.sleep(0.002)
                    if proc.returncode:
                        raise ValueError("build failed")
                smoke(folder / "app", 65)
                sample[str(arm)] = peak
        result["peak_tree_rss_kib"].append(sample)


def summary(paths: list[Path]) -> None:
    rounds = [
        r
        for p in paths
        for r in json.loads(gzip.decompress(p.read_bytes()))["rounds"]
    ]
    for phase in ("shared", "private", "clean", "noop"):
        paired = [{row["arm"]: row["ms"] for row in r[phase]} for r in rounds]
        print(
            phase,
            "medians",
            [round(statistics.median(r[a] for r in paired), 2) for a in ARMS],
        )
        for a in ARMS[1:]:
            changes = [r[a] - r[1] for r in paired]
            rng = random.Random(2731)
            boot = sorted(
                statistics.median(rng.choices(changes, k=len(changes)))
                for _ in range(5000)
            )
            print(
                a,
                "wins",
                sum(v < 0 for v in changes),
                "paired delta, 95% CI",
                [
                    round(v, 2)
                    for v in (statistics.median(changes), boot[125], boot[4874])
                ],
            )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="action", required=True)
    for mode in ("trials", "memory"):
        p = sub.add_parser(mode)
        arguments(p)
        p.add_argument("--rounds", type=int, default=12)
        p.add_argument("--seed", type=int, required=True)
        p.add_argument("--jobs", type=int, default=4)
        p.add_argument("--cpus", required=True)
        p.add_argument("--work", type=Path, default=None)
        p.add_argument("--output", type=Path, required=True)
    sub.add_parser("report").add_argument("paths", nargs="+", type=Path)
    opt = parser.parse_args()
    if opt.action == "report":
        summary(opt.paths)
    else:
        os.sched_setaffinity(0, [int(cpu) for cpu in opt.cpus.split(",")])
        opt.carbon = opt.carbon.absolute()
        opt.snappy_src = opt.snappy_src.resolve()
        opt.snappy_lib = opt.snappy_lib.resolve()
        data = metadata(opt)
        (trials if opt.action == "trials" else memory)(opt, data)
        data["finished"] = now()
        data["load_end"] = os.getloadavg()
        opt.output.write_bytes(
            gzip.compress((json.dumps(data, indent=2) + "\n").encode(), mtime=0)
        )

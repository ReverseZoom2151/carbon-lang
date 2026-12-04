#!/usr/bin/env python3
"""Audit the stock driver's phase timings, output, memory, and diagnostics."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""

import argparse
import collections
import gzip
import json
import os
import re
import shlex
import subprocess
import sys
import tempfile
import time
from pathlib import Path
from typing import Any

from trials import project, targets
from workflow import study


def wrap(args: list[str]) -> int:
    logs = Path(os.environ["BATCH_LOGS"])
    prefix = logs / str(os.getpid())
    driver = os.environ["BATCH_DRIVER"]
    argv = [driver, *args]
    if os.environ["BATCH_PHASES"] == "1" and args[0] == "compile":
        argv.insert(2, "--dump-timings")
    with prefix.with_suffix(".out").open("wb") as out:
        proc = subprocess.Popen(argv, stdout=out)
        _, status, usage = os.wait4(proc.pid, 0)
        proc.returncode = os.waitstatus_to_exitcode(status)
    data = {"args": args, "cwd": str(Path.cwd()), "rss_kib": usage.ru_maxrss}
    prefix.with_suffix(".json").write_text(json.dumps(data))
    return proc.returncode


def dump_groups(text: str) -> dict[str, Any]:
    groups: dict[str, Any] = {}
    for unit in re.split("^---$", text, flags=re.MULTILINE):
        filename = re.search(r"^filename:\s+(.*)$", unit, re.MULTILINE)
        if not filename:
            continue
        name = filename.group(1).strip("'")
        group = "core" if "/lib/carbon/core/" in name else "input"
        counts = groups.setdefault(group, {"units": 0, "phase_ns": {}})
        counts["units"] += 1
        for key, ns in re.findall(r"^  (\w+):\s+(\d+)$", unit, re.MULTILINE):
            totals = counts["phase_ns"]
            totals[key] = totals.get(key, 0) + int(ns)
    return groups


def resident(pid: str) -> tuple[int, list[str]]:
    folder = Path("/proc") / pid
    try:
        children = (folder / "task" / pid / "children").read_text().split()
        status = (folder / "status").read_text()
    except (FileNotFoundError, ProcessLookupError):
        return 0, []
    rss = re.search(r"^VmRSS:\s+(\d+)", status, re.MULTILINE)
    return int(rss.group(1)) if rss else 0, children


def memory_tree(folder: Path, jobs: int) -> dict[str, Any]:
    command = ["ninja", "-j", str(jobs)]
    start = time.perf_counter_ns()
    proc = subprocess.Popen(command, cwd=folder, stdout=subprocess.DEVNULL)
    samples = []
    while proc.poll() is None:
        pending, total = [str(proc.pid)], 0
        while pending:
            rss, children = resident(pending.pop())
            total += rss
            pending.extend(children)
        samples.append([time.perf_counter_ns() - start, total])
        time.sleep(0.002)
    assert proc.returncode == 0
    return {"peak_sum_rss_kib": max(s[1] for s in samples), "samples": samples}


def state(folder: Path, names: set[str]) -> dict[str, tuple[int, str]]:
    return {
        f: ((folder / f).stat().st_mtime_ns, study.digest(folder / f))
        for f in names
    }


def section_hash(folder: Path) -> str:
    # The executable's linked .text includes the complete application code.
    study.command(
        ["objcopy", "--dump-section", ".text=.linked-text", "app", ".app-copy"],
        folder,
    )
    return study.digest(folder / ".linked-text")


def audit(args: argparse.Namespace) -> None:
    driver, clang, _ = study.locate(args.carbon)
    os.sched_setaffinity(0, {int(cpu) for cpu in args.cpus.split(",")})
    data: dict[str, Any] = {
        "driver": str(driver),
        "driver_sha256": study.digest(driver),
        "n": args.fanout,
        "jobs": args.jobs,
        "cpus": sorted(os.sched_getaffinity(0)),
        "arms": {},
        "audit_sha256": study.digest(Path(__file__)),
    }
    groups = ["1", str(args.size)]
    for arm in groups:
        record: dict[str, Any] = {}
        data["arms"][arm] = record
        for mode in ("phases", "calls", "memory", "diagnostics"):
            with tempfile.TemporaryDirectory(dir=args.scratch) as fresh:
                root = Path(fresh)
                logs = root / "logs"
                logs.mkdir()
                shim = root / "record-driver"
                shim.write_text(
                    "#!/bin/sh\nexec "
                    + shlex.join(
                        [
                            sys.executable,
                            "-B",
                            str(Path(__file__).resolve()),
                            "wrap",
                        ]
                    )
                    + ' "$@"\n'
                )
                shim.chmod(0o755)
                logged = mode in ("phases", "calls")
                folder = project(
                    root / "project",
                    arm,
                    shim if logged else driver,
                    clang,
                    args.fanout,
                )
                env = os.environ | {
                    "BATCH_DRIVER": str(driver),
                    "BATCH_LOGS": str(logs),
                    "BATCH_PHASES": "0",
                }
                ninja = ["ninja", "-j", str(args.jobs)]
                subprocess.run(
                    ninja,
                    cwd=folder,
                    env=env,
                    check=True,
                    stdout=subprocess.DEVNULL,
                )
                assert (
                    study.command([folder / "app"])
                    == f"{study.checksum(args.fanout, 2, 0)}\n"
                )
                for log in logs.iterdir():
                    log.unlink()
                if mode == "diagnostics":
                    before = state(folder, targets(args.fanout))
                    (folder / "settings.carbon").write_text(
                        "package Settings;\nalias Bias = UnknownName;\n"
                    )
                    failed = subprocess.run(
                        [*ninja, "-k", "0"],
                        cwd=folder,
                        capture_output=True,
                        text=True,
                    )
                    assert failed.returncode and before == state(
                        folder, targets(args.fanout)
                    )
                    output = failed.stdout + failed.stderr
                    messages = [
                        f"{loc}: {message}"
                        for loc, message in re.findall(
                            r"╭─┤ ([^\n]+)\n(?:(?!╰────).)*?┫ error: ([^\n]+)",
                            output,
                            re.DOTALL,
                        )
                    ]
                    assert messages, output
                    record["diagnostics"] = {
                        "returncode": failed.returncode,
                        "messages": dict(collections.Counter(messages)),
                        "raw": output,
                        "public_outputs_preserved": len(before),
                    }
                study.shared_api(folder, "carbon", 4)
                env["BATCH_PHASES"] = str(int(mode == "phases"))
                if mode == "memory":
                    record["memory"] = []
                    for i in range(5):
                        study.shared_api(folder, "carbon", 4 + i % 2)
                        record["memory"].append(memory_tree(folder, args.jobs))
                else:
                    subprocess.run(
                        ninja,
                        cwd=folder,
                        env=env,
                        check=True,
                        stdout=subprocess.DEVNULL,
                    )
                assert (
                    study.command([folder / "app"])
                    == f"{study.checksum(args.fanout, 4, 0)}\n"
                )
                if logged:
                    entries = []
                    for log in sorted(logs.glob("*.json")):
                        entry = json.loads(log.read_bytes())
                        if mode == "phases":
                            raw = log.with_suffix(".out").read_text()
                            entry["phase_sums"] = dump_groups(raw)
                            entry["timing_dump"] = raw
                        entries.append(entry)
                    record[mode] = entries
                if mode == "calls":
                    extra = {
                        str(o.relative_to(folder)): o.stat().st_size
                        for o in folder.glob(".group*/*.o")
                    }
                    record["outputs"] = {
                        "additional_api_objects": extra,
                        "linked_text_sha256": section_hash(folder),
                        "published_bytes": {
                            name: (folder / name).stat().st_size
                            for name in sorted(targets(args.fanout))
                        },
                    }
                    for log in logs.iterdir():
                        log.unlink()
                    study.leaf_impl(folder, "carbon", 0, 1)
                    subprocess.run(
                        ninja,
                        cwd=folder,
                        env=env,
                        check=True,
                        stdout=subprocess.DEVNULL,
                    )
                    assert (
                        study.command([folder / "app"])
                        == f"{study.checksum(args.fanout, 4, 1)}\n"
                    )
                    record["private_calls"] = [
                        json.loads(log.read_bytes())
                        for log in sorted(logs.glob("*.json"))
                    ]
                if mode == "diagnostics":
                    record["diagnostics"]["recovered_text_sha256"] = (
                        section_hash(folder)
                    )
                assert "no work to do" in study.command(ninja, folder)
    default, selected = (data["arms"][arm] for arm in groups)
    assert (
        default["outputs"]["linked_text_sha256"]
        == selected["outputs"]["linked_text_sha256"]
    )
    assert (
        default["diagnostics"]["recovered_text_sha256"]
        == selected["diagnostics"]["recovered_text_sha256"]
    )
    assert (
        default["diagnostics"]["messages"].keys()
        == selected["diagnostics"]["messages"].keys()
    )
    args.output.write_bytes(gzip.compress(json.dumps(data).encode(), mtime=0))


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "wrap":
        sys.exit(wrap(sys.argv[2:]))
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--carbon", default=os.environ.get("CARBON", "carbon"))
    parser.add_argument("--size", type=int, default=8)
    parser.add_argument("--fanout", type=int, default=32)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--cpus", required=True)
    parser.add_argument("--scratch", type=Path)
    parser.add_argument("--output", type=Path, required=True)
    options = parser.parse_args()
    if options.output.exists():
        parser.error("output already exists")
    audit(options)

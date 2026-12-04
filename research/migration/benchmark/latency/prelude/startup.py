#!/usr/bin/env python3
"""Measure compiler startup time without checking Core."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import json
import os
import resource
import subprocess
import time
from pathlib import Path

from measure import balanced_orders, digest
from summarize import row


def start(compiler: Path) -> dict[str, float]:
    usage = resource.getrusage(resource.RUSAGE_CHILDREN)
    begin = time.perf_counter_ns()
    subprocess.run([compiler, "version"], check=True, stdout=subprocess.DEVNULL)
    elapsed = time.perf_counter_ns() - begin
    after = resource.getrusage(resource.RUSAGE_CHILDREN)
    return {
        "wall_ms": elapsed / 1e6,
        "child_cpu_ms": (
            (after.ru_utime - usage.ru_utime)
            + (after.ru_stime - usage.ru_stime)
        )
        * 1000,
        "minor_faults": after.ru_minflt - usage.ru_minflt,
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("baseline", type=Path)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("--cpu", type=int, default=24)
    parser.add_argument("--pairs", type=int, default=96)
    parser.add_argument("--output", type=Path, required=True)
    opts = parser.parse_args()
    os.sched_setaffinity(0, {opts.cpu})
    tools = {a: getattr(opts, a).absolute() for a in ("baseline", "candidate")}
    for path in tools.values():
        start(path)
    samples = [
        {"order": order, **{a: start(tools[a]) for a in order}}
        for order in balanced_orders(opts.pairs, 87376)
    ]
    result = {
        "cpu": opts.cpu,
        "digests": {a: digest(t) for a, t in tools.items()},
        "samples": samples,
        "summary": {
            k: row(samples, lambda r, a: r[a][k])
            for k in ("wall_ms", "child_cpu_ms")
        },
    }
    opts.output.write_text(json.dumps(result, indent=2) + "\n")


if __name__ == "__main__":
    main()

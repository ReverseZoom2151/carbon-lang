#!/usr/bin/env python3
"""Generate matching Carbon and C++ projects and time their Ninja builds."""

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
import shlex
import shutil
import subprocess
import tempfile
import time
from collections.abc import Mapping, Sequence
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

LANGS = ("cpp", "carbon")
TRIPLE = "x86_64-unknown-linux-gnu"
CPP_FLAGS = (
    f"--target={TRIPLE} -march=x86-64 -mtune=generic -std=c++17 -O3 -DNDEBUG"
)
CARBON_FLAGS = (
    f"--target={TRIPLE} --target-cpu=x86-64 --target-cpu-tune=generic "
    "--optimize=speed --output-last-input-only"
)


def command(args: Sequence[str | Path], cwd: Path | None = None) -> str:
    p = subprocess.run(args, cwd=cwd, text=True, capture_output=True)
    if p.returncode:
        raise RuntimeError(
            f"{args} returned {p.returncode}\n{p.stdout}{p.stderr}"
        )
    return p.stdout


def digest(path: Path) -> str:
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def locate(carbon: str) -> tuple[Path, Path, dict[str, Any]]:
    # Keep the bin/carbon symlink name; it selects the multicall tool's driver.
    driver = Path(shutil.which(carbon) or carbon).absolute()
    config = json.loads(command([driver, "config", "--json"]))
    clang = Path(config["LLVM_BINDIR"]) / "clang++"
    return driver, clang, config


def leaf(i: int) -> str:
    return f"leaf{i:03d}"


def shared_api(folder: Path, lang: str, bias: int) -> None:
    if lang == "carbon":
        (folder / "settings.carbon").write_text(
            f"package Settings;\nalias Bias = {bias};\n"
        )
    else:
        (folder / "settings.hpp").write_text(
            f"#pragma once\ninline constexpr int Bias = {bias};\n"
        )


def leaf_impl(folder: Path, lang: str, i: int, delta: int) -> None:
    name = leaf(i)
    value = i % 2 + delta
    if lang == "carbon":
        (folder / (name + ".impl.carbon")).write_text(
            f"impl package Leaf{i};\nimport Settings;\n\n"
            "fn Value(x: i32) -> i32 { return x + Settings.Bias + "
            f"{value}; }}\n"
        )
    else:
        (folder / (name + ".cpp")).write_text(
            f'#include "{name}.hpp"\n#include "settings.hpp"\n\n'
            f"int Leaf{i}::Value(int x) {{ return x + Bias + {value}; }}\n"
        )


def write_project(
    folder: Path, lang: str, n: int, carbon: Path, clang: Path
) -> None:
    folder.mkdir()
    names = [leaf(i) for i in range(n)]
    shared_api(folder, lang, 2)
    for i, name in enumerate(names):
        if lang == "carbon":
            (folder / (name + ".carbon")).write_text(
                f"package Leaf{i};\nfn Value(x: i32) -> i32;\n"
            )
        else:
            (folder / (name + ".hpp")).write_text(
                f"#pragma once\nnamespace Leaf{i} {{ int Value(int x); }}\n"
            )
        leaf_impl(folder, lang, i, 0)
    if lang == "carbon":
        imports = "".join(f"import Leaf{i};\n" for i in range(n))
        total = " +\n      ".join(
            f"Leaf{i}.Value({1 + i % 3})" for i in range(n)
        )
        (folder / "main.carbon").write_text(
            f'import Core library "io";\n{imports}\nfn Run() -> i32 {{\n'
            f"  Core.Print({total});\n  return 0;\n}}\n"
        )
    else:
        includes = "".join(f'#include "{name}.hpp"\n' for name in names)
        total = " +\n      ".join(
            f"Leaf{i}::Value({1 + i % 3})" for i in range(n)
        )
        (folder / "main.cpp").write_text(
            f"#include <cstdio>\n{includes}\nint main() {{\n"
            f'  std::printf("%d\\n", {total});\n  return 0;\n}}\n'
        )

    driver = shlex.quote(str(carbon)).replace("$", "$$")
    cc = shlex.quote(str(clang)).replace("$", "$$")
    rules = [
        f"rule link\n  command = {driver} link --target={TRIPLE} "
        "--output=$out $in\n"
    ]
    if lang == "carbon":
        rules.append(
            f"rule compile\n  command = {driver} compile {CARBON_FLAGS} "
            "--output=$out $in\n"
        )
        rules.extend(
            f"build {name}.o: compile settings.carbon {name}.carbon "
            f"{name}.impl.carbon"
            for name in names
        )
        rules.append(
            "build main.o: compile "
            + " ".join(name + ".carbon" for name in names)
            + " main.carbon"
        )
    else:
        rules.append(
            f"rule compile\n  command = {cc} {CPP_FLAGS} "
            "-MMD -MF $out.d -MT $out "
            "-c $in -o $out\n  depfile = $out.d\n  deps = gcc\n"
        )
        rules.extend(f"build {name}.o: compile {name}.cpp" for name in names)
        rules.append("build main.o: compile main.cpp")
    rules.append(
        "build app: link main.o " + " ".join(name + ".o" for name in names)
    )
    rules.append("default app")
    (folder / "build.ninja").write_text("\n".join(rules) + "\n")


def checksum(n: int, bias: int, delta: int) -> int:
    return sum(1 + i % 3 + bias + i % 2 for i in range(n)) + delta


def measure(
    folder: Path,
    n: int,
    jobs: int,
    phase: str,
    expected_checksum: int,
    previous: dict[str, str],
    keep_hashes: bool,
) -> tuple[dict[str, Any], dict[str, str]]:
    log = folder / ".ninja_log"
    offset = log.stat().st_size if log.exists() else 0
    start = time.perf_counter_ns()
    output = command(["ninja", "-j", str(jobs)], folder)
    elapsed = time.perf_counter_ns() - start
    with log.open("rb") as f:
        f.seek(offset)
        rows = [
            line.split("\t")
            for line in f.read().decode().splitlines()
            if not line.startswith("#")
        ]
    events = [(row[3], int(row[0]), int(row[1])) for row in rows]
    objects = {leaf(i) + ".o" for i in range(n)}
    all_files = objects | {"main.o", "app"}
    expected = {
        "clean": all_files,
        "noop": set(),
        "api": objects | {"app"},
        "private": {leaf(0) + ".o", "app"},
    }[phase]
    if sorted(row[0] for row in events) != sorted(expected):
        raise ValueError(f"{folder} {phase}: unexpected actions {events}")
    if bool(events) == ("no work to do" in output):
        raise ValueError(f"{folder} {phase}: unexpected Ninja output {output}")
    if events:
        link_start = next(begin for name, begin, end in events if name == "app")
        if any(
            end > link_start for name, begin, end in events if name != "app"
        ):
            raise ValueError("the linker ran before an object was ready")
    actual = command([folder / "app"])
    if actual != str(expected_checksum) + "\n":
        raise ValueError(
            f"{folder}: expected {expected_checksum}, got {actual!r}"
        )
    hashes = {name: digest(folder / name) for name in sorted(all_files)}
    changed = {
        name for name, value in hashes.items() if previous.get(name) != value
    }
    if changed != expected:
        raise ValueError(
            f"{folder} {phase}: binary changes {changed} vs actions {expected}"
        )
    result: dict[str, Any] = {
        "wall_ns": elapsed,
        "events": events,
        "checksum": expected_checksum,
    }
    if keep_hashes:
        result["sha256"] = hashes
    return result, hashes


def orders(
    count: int, rng: random.Random, choices: Sequence[str]
) -> list[list[str]]:
    result = [list(choices), list(reversed(choices))] * (count // 2)
    rng.shuffle(result)
    return result


def trial(
    root: Path,
    n: int,
    jobs: int,
    phase_order: Sequence[str],
    language_orders: Mapping[str, Sequence[str]],
    tools: tuple[Path, Path],
    keep_hashes: bool,
) -> list[dict[str, Any]]:
    for lang in LANGS:
        write_project(root / lang, lang, n, *tools)
    bias, delta = 2, 0
    previous: dict[str, dict[str, str]] = {lang: {} for lang in LANGS}
    checks = []
    for phase in ["clean", "noop", *phase_order]:
        if phase == "api":
            bias = 4
            for lang in LANGS:
                shared_api(root / lang, lang, bias)
        elif phase == "private":
            delta = 1
            for lang in LANGS:
                leaf_impl(root / lang, lang, 0, delta)
        order = language_orders[phase]
        pair: dict[str, Any] = {"phase": phase, "order": order}
        for lang in order:
            pair[lang], previous[lang] = measure(
                root / lang,
                n,
                jobs,
                phase,
                checksum(n, bias, delta),
                previous[lang],
                keep_hashes,
            )
        checks.append(pair)
    return checks


def now() -> str:
    return datetime.now(timezone.utc).isoformat()


def run(
    args: argparse.Namespace, carbon: Path, clang: Path, config: dict[str, Any]
) -> None:
    cpus = {int(i) for i in args.cpus.split(",")}
    os.sched_setaffinity(0, cpus)
    fanouts = [int(n) for n in args.fanouts.split(",")]
    if len(set(fanouts)) != len(fanouts) or any(
        n <= 0 or n > 1024 for n in fanouts
    ):
        raise ValueError("fan-outs must be unique integers between 1 and 1024")
    if args.jobs < 1 or args.pairs < 2 or args.pairs % 2:
        raise ValueError("use positive jobs and an even number of pairs")
    rng = random.Random(args.seed)
    record: dict[str, Any] = {
        "started_utc": now(),
        "host": platform.platform(),
        "cpu_model": next(
            line.split(":", 1)[1].strip()
            for line in Path("/proc/cpuinfo").read_text().splitlines()
            if line.startswith("model name")
        ),
        "cpus": sorted(cpus),
        "jobs": args.jobs,
        "pairs": args.pairs,
        "seed": args.seed,
        "ninja": command(["ninja", "--version"]).strip(),
        "carbon": config["VERSION"],
        "install_digest": config["INSTALL_DIGEST"],
        "carbon_sha256": digest(carbon),
        "clang_version": command([clang, "--version"]).strip(),
        "clang_sha256": digest(clang),
        "cpp_flags": CPP_FLAGS,
        "carbon_flags": CARBON_FLAGS,
        "link_flags": f"--target={TRIPLE}",
        "generator_sha256": digest(Path(__file__)),
        "loadavg_start": os.getloadavg(),
        "fanout_order": [],
        "samples": {},
    }
    arm_orders = {}
    edit_orders = {}
    for n in fanouts:
        arm_orders[n] = {
            p: orders(args.pairs, rng, LANGS)
            for p in ("clean", "noop", "api", "private")
        }
        edit_orders[n] = orders(args.pairs, rng, ("api", "private"))
        with tempfile.TemporaryDirectory(dir=args.scratch) as fresh:
            trial(
                Path(fresh),
                n,
                args.jobs,
                ["api", "private"],
                {p: LANGS for p in arm_orders[n]},
                (carbon, clang),
                False,
            )
        record["samples"][n] = []
    for i in range(args.pairs):
        fanout_order = rng.sample(fanouts, len(fanouts))
        record["fanout_order"].append(fanout_order)
        for n in fanout_order:
            with tempfile.TemporaryDirectory(dir=args.scratch) as fresh:
                phases = trial(
                    Path(fresh),
                    n,
                    args.jobs,
                    edit_orders[n][i],
                    {p: v[i] for p, v in arm_orders[n].items()},
                    (carbon, clang),
                    i == 0,
                )
            record["samples"][n].append({"phases": phases})
        print(
            f"Finished {i + 1}/{args.pairs} pairs at each fan-out.", flush=True
        )
    record.update(finished_utc=now(), loadavg_end=os.getloadavg())
    args.output.write_bytes(
        gzip.compress(
            (json.dumps(record, separators=(",", ":")) + "\n").encode(), mtime=0
        )
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--carbon", default=os.environ.get("CARBON", "carbon"))
    sub = parser.add_subparsers(dest="action", required=True)
    generate = sub.add_parser(
        "generate", help="write browsable Carbon and C++ Ninja projects"
    )
    generate.add_argument("--fanout", type=int, required=True)
    generate.add_argument("--directory", type=Path, required=True)
    bench = sub.add_parser("run", help="measure and verify paired builds")
    bench.add_argument("--fanouts", default="1,4,16,32")
    bench.add_argument("--jobs", type=int, default=4)
    bench.add_argument("--cpus", required=True)
    bench.add_argument("--seed", type=int, required=True)
    bench.add_argument("--pairs", type=int, default=12)
    bench.add_argument(
        "--scratch", type=Path, help="directory on a Linux filesystem"
    )
    bench.add_argument(
        "--output",
        type=Path,
        required=True,
        help="new gzip-compressed JSON record",
    )
    args = parser.parse_args()
    carbon, clang, config = locate(args.carbon)
    if args.action == "generate":
        if args.fanout < 1 or args.fanout > 1024:
            parser.error("--fanout must be between 1 and 1024")
        args.directory.mkdir(parents=True, exist_ok=False)
        for lang in LANGS:
            write_project(
                args.directory / lang, lang, args.fanout, carbon, clang
            )
    else:
        if args.output.exists():
            parser.error("output already exists")
        run(args, carbon, clang, config)

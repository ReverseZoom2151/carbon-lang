"""Generate a Ninja build of the mixed Snappy framed-stream decoder."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""

import argparse
import shlex
import shutil
from pathlib import Path

UNITS = (
    "header.impl",
    "main",
    "crc.impl",
    "verify.impl",
    "literal.impl",
    "compressed.impl",
)
TARGET = "x86_64-unknown-linux-gnu"
FLAGS = (
    f"--optimize=speed --no-debug-info --target={TARGET} "
    "--target-cpu=x86-64 --target-cpu-tune=generic"
)
HERE = Path(__file__).absolute().parent


def ninja_path(path: Path) -> str:
    return str(path).replace("$", "$$").replace(" ", "$ ").replace(":", "$:")


def command(*args: str | Path) -> str:
    return shlex.join(str(a) for a in args).replace("$", "$$")


def generate(root: Path, driver: Path, src: Path, lib: Path, size: int) -> None:
    if size < 1:
        raise ValueError("use a positive batch size")
    root.mkdir()
    for name in [
        *(u + ".carbon" for u in UNITS),
        "frame.carbon",
        "frame_io.h",
        "frame_io.cpp",
    ]:
        shutil.copyfile(HERE / name, root / name)
    clang = driver.parent.parent / "lib/carbon/llvm/bin/clang++"
    includes = command("-std=c++11", f"-I{root}", f"-I{src}", f"-I{lib}")
    driver_cmd = command(driver)
    archive = lib / "libsnappy.a"
    snappy_headers = " ".join(
        ninja_path(p) for p in (src / "snappy.h", lib / "snappy-stubs-public.h")
    )
    compiler = ninja_path(driver)
    rules = [
        "rule carbon",
        f"  command = {driver_cmd} compile {FLAGS} "
        f"--output-last-input-only --output=$out $in -- {includes}",
        "rule cpp",
        f"  command = {command(clang)} --target={TARGET} -march=x86-64 "
        f"-mtune=generic -O2 {includes} -MMD -MF $out.d -c $in -o $out",
        "  depfile = $out.d",
        "  deps = gcc",
        "rule link",
        f"  command = {driver_cmd} link --target={TARGET} --output=$out $in "
        f"-- {command(archive)}",
        f"build frame_io.o: cpp frame_io.cpp | build.ninja {ninja_path(clang)}",
    ]
    outputs = [name + ".o" for name in UNITS]
    if size == 1:
        for name in UNITS:
            more = f" {snappy_headers}" if name == "compressed.impl" else ""
            rules.append(
                f"build {name}.o: carbon frame.carbon {name}.carbon "
                f"| frame_io.h build.ninja {compiler}{more}"
            )
    else:
        shutil.copyfile(HERE / "group.sh", root / "group.sh")
        rules.extend(
            [
                "rule group",
                f"  command = bash group.sh $stage {command(driver, src, lib)} "
                f"$members",
                "  restat = 1",
            ]
        )
        for i in range(0, len(UNITS), size):
            members = UNITS[i : i + size]
            stage = f".group{i}"
            (root / stage).mkdir()
            inputs = ["frame.carbon", *(name + ".carbon" for name in members)]
            for filename in inputs:
                (root / stage / filename).symlink_to(Path("..") / filename)
            more = f" {snappy_headers}" if "compressed.impl" in members else ""
            rules.extend(
                [
                    f"build {' '.join(n + '.o' for n in members)}: "
                    f"group {' '.join(inputs)} "
                    f"| frame_io.h build.ninja group.sh {compiler}{more}",
                    f"  stage = {stage}",
                    f"  members = {' '.join(members)}",
                ]
            )
    rules.extend(
        [
            f"build app: link {' '.join(outputs)} frame_io.o "
            f"| {ninja_path(archive)} {compiler} build.ninja",
            "default app",
        ]
    )
    (root / "build.ninja").write_text("\n".join(rules) + "\n")


def arguments(parser: argparse.ArgumentParser) -> None:
    parser.add_argument("--carbon", type=Path, required=True)
    parser.add_argument("--snappy-src", type=Path, required=True)
    parser.add_argument(
        "--snappy-lib",
        type=Path,
        required=True,
        help="directory with libsnappy.a and snappy-stubs-public.h",
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    arguments(parser)
    parser.add_argument("--size", type=int, default=1)
    parser.add_argument("directory", type=Path)
    opt = parser.parse_args()
    generate(
        opt.directory.resolve(),
        opt.carbon.absolute(),
        opt.snappy_src.resolve(),
        opt.snappy_lib.resolve(),
        opt.size,
    )

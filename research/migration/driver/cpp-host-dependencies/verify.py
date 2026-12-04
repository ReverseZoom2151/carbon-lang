#!/usr/bin/env python3
"""Verify that changing a Carbon default argument rebuilds a C++ caller."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import os
import subprocess
import tempfile
from pathlib import Path

NINJA = """\
rule carbon
  command = "$$CARBON" compile --no-include-carbon-core --output=$out $in
rule caller
  command = "$$CARBON" clang --carbon-input=math.carbon -- $
            -MD -MF $out.d -c $in -o $out
  depfile = $out.d
  deps = gcc
rule link
  command = c++ $in -o $out
build math.o: carbon math.carbon
build caller.o: caller caller.cpp
build app: link caller.o math.o
default app
"""

CPP = """\
int main() { return Carbon::Math::Add(0); }
"""

CARBON = """\
package Math;

fn Add(x: i32, delta: i32 = VALUE) -> i32 { return x + delta; }
"""


def verify(directory: Path, compiler: Path, expect_stale: bool) -> None:
    env = dict(os.environ, CARBON=str(compiler))
    for name, source in [("build.ninja", NINJA), ("caller.cpp", CPP)]:
        (directory / name).write_text(source)
    api = directory / "math.carbon"

    def ninja(*args: str) -> str:
        result = subprocess.run(
            ["ninja", *args],
            cwd=directory,
            env=env,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
        )
        print(result.stdout, end="")
        result.check_returncode()
        return result.stdout

    def app_value() -> int:
        value = subprocess.run([directory / "app"], cwd=directory).returncode
        print(f"app returned {value}")
        return value

    api.write_text(CARBON.replace("VALUE", "7"))
    ninja("-v")
    if app_value() != 7:
        raise RuntimeError("initial program should use the default argument 7")
    deps = ninja("-t", "deps", "caller.o").splitlines()
    has_api = any(line.strip() == "math.carbon" for line in deps)
    if has_api == expect_stale:
        raise RuntimeError("unexpected Carbon input in Ninja dependency graph")
    if "no work to do" not in ninja("-v"):
        raise RuntimeError("immediate rebuild should be idle")

    api.write_text(CARBON.replace("VALUE", "11"))
    edit_output = ninja("-v")
    rebuilt_caller = "--carbon-input=math.carbon" in edit_output
    if rebuilt_caller == expect_stale:
        raise RuntimeError("unexpected incremental C++ compilation decision")
    if app_value() != (7 if expect_stale else 11):
        raise RuntimeError("unexpected default argument after the edit")
    if "no work to do" not in ninja("-v"):
        raise RuntimeError("rebuild after the edit should be idle")

    if expect_stale:
        # A forced clean build isolates the stale object from other link or
        # default-argument behavior.
        ninja("-t", "clean")
        ninja("-v")
        if app_value() != 11:
            raise RuntimeError("clean rebuild did not pick up the edited API")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("carbon", type=Path)
    parser.add_argument("--expect-stale", action="store_true")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="carbon-cpp-deps-") as workdir:
        verify(Path(workdir), args.carbon.absolute(), args.expect_stale)

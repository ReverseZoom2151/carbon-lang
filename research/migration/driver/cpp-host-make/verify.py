#!/usr/bin/env python3
"""Verify that a C++ object follows a Carbon record layout through GNU Make."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import hashlib
import json
import os
import subprocess
import tempfile
from collections.abc import Mapping, Sequence
from pathlib import Path
from typing import Any

LIBRARY = Path("source dir/record #1.carbon")
MAKEFILE = """\
app: caller.o independent.o
	$(CXX) -o $@ $^

caller.o: caller.cpp
	"$(CARBON)" clang '--carbon-input=source dir/record #1.carbon' -- \\
	$(DEPFLAG) -MF caller.d -c $< -o $@

independent.o: independent.cpp
	"$(CARBON)" clang -- $(DEPFLAG) -MF independent.d -c $< -o $@

-include caller.d independent.d
"""


def run(
    command: Sequence[str | Path], cwd: Path, env: Mapping[str, str]
) -> str:
    result = subprocess.run(
        command, cwd=cwd, env=env, text=True, capture_output=True
    )
    if result.returncode:
        details = result.stdout + result.stderr
        raise RuntimeError(f"{command} exited {result.returncode}\n{details}")
    return result.stdout


def signature(path: Path) -> tuple[int, str]:
    return path.stat().st_mtime_ns, hashlib.sha256(
        path.read_bytes()
    ).hexdigest()


def write_library(path: Path, extra_field: bool) -> None:
    fields = "  var x: i32;\n"
    if extra_field:
        fields += "  var y: i32;\n"
    path.write_text(f"package Geometry;\n\nclass Point {{\n{fields}}}\n")


def check(compiler: Path, flag: str, expect_stale: bool) -> dict[str, Any]:
    env = dict(os.environ, CARBON=str(compiler), DEPFLAG=flag)
    with tempfile.TemporaryDirectory(prefix="carbon-make-layout-") as scratch:
        root = Path(scratch)
        library = root / LIBRARY
        library.parent.mkdir()
        write_library(library, extra_field=False)
        (root / "caller.cpp").write_text(
            "int record_size() { return sizeof(Carbon::Geometry::Point); }\n"
        )
        (root / "independent.cpp").write_text(
            "#include <stdio.h>\nint record_size();\n"
            'int main() { printf("%d\\n", record_size()); }\n'
        )
        (root / "Makefile").write_text(MAKEFILE)
        run(["make", "-j2"], root, env)
        size_before = int(run(["./app"], root, env))
        assert size_before == 4, size_before
        caller_before = signature(root / "caller.o")
        independent_before = signature(root / "independent.o")
        run(["make", "-q"], root, env)

        write_library(library, extra_field=True)
        make_log = run(["make", "-j2"], root, env)
        size_after = int(run(["./app"], root, env))
        assert size_after == (4 if expect_stale else 8), (size_after, make_log)
        assert (signature(root / "caller.o") == caller_before) == expect_stale
        assert signature(root / "independent.o") == independent_before
        run(["make", "-q"], root, env)
        emitted_deps = (root / "caller.d").read_text()

        # A forced compile checks the new layout independently of timestamp
        # tracking.
        run(["make", "-W", "caller.cpp"], root, env)
        assert int(run(["./app"], root, env)) == 8
        return {
            "flag": flag,
            "before": size_before,
            "after_carbon_edit": size_after,
            "after_forced_recompile": 8,
            "caller_recompiled": not expect_stale,
            "independent_object_unchanged": True,
            "caller_depfile": emitted_deps,
            "make_after_edit": make_log,
        }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("carbon", type=Path)
    parser.add_argument("--expect-stale", action="store_true")
    args = parser.parse_args()
    compiler = args.carbon.absolute()
    results = [
        check(compiler, flag, args.expect_stale) for flag in ("-MD", "-MMD")
    ]
    print(json.dumps(results, indent=2))


if __name__ == "__main__":
    main()

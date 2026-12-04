#!/usr/bin/env python3
"""Profile the actual Carbon kernel compile used by the CMake benchmark."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import hashlib
import json
import shutil
import tempfile
from pathlib import Path

from measure import SOURCE, profile


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("baseline", type=Path)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("--scratch", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    opts = parser.parse_args()
    result = {}
    with tempfile.TemporaryDirectory(dir=opts.scratch) as root:
        work = Path(root)
        for f in ("mandelbrot.carbon", "suite.hpp"):
            shutil.copyfile(SOURCE / f, work / f)
        source = work / "mandelbrot.carbon"
        for arm in ("baseline", "candidate"):
            result[arm] = profile(
                getattr(opts, arm),
                source,
                work / (arm + ".cg"),
                "--optimize=speed",
                f"--clang-arg=-I{work}",
                "--output=kernel.o",
            )
            result[arm]["object_sha256"] = hashlib.sha256(
                (work / "kernel.o").read_bytes()
            ).hexdigest()
    if (
        result["baseline"]["object_sha256"]
        != result["candidate"]["object_sha256"]
    ):
        raise ValueError("the compile produced different object files")
    opts.output.write_text(json.dumps(result, indent=2) + "\n")


if __name__ == "__main__":
    main()

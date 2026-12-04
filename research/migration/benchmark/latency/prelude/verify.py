#!/usr/bin/env python3
"""Compare LLVM IR and error recovery across local and imported impl lookups."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import hashlib
import json
import subprocess
from pathlib import Path

CONTROLS = Path(__file__).resolve().with_name("controls")


def snapshot(compiler: Path) -> dict[str, bytes]:
    def invoke(
        phase: str, file: str, *flags: str
    ) -> subprocess.CompletedProcess[bytes]:
        return subprocess.run(
            [
                compiler,
                "--include-diagnostic-kind",
                "compile",
                f"--phase={phase}",
                *flags,
                "api.carbon",
                file,
            ],
            cwd=CONTROLS,
            capture_output=True,
        )

    valid = invoke("lower", "main.carbon", "--dump-llvm-ir", "--no-debug-info")
    invalid = invoke("check", "missing.carbon")
    if valid.returncode or valid.stderr or b"ret i32 23" not in valid.stdout:
        raise ValueError(f"consumer of the new local impl failed: {valid}")
    if (
        invalid.returncode != 1
        or invalid.stdout
        or b"[ConversionFailureTypeToFacet]" not in invalid.stderr
    ):
        raise ValueError(f"expected a missing-impl diagnostic: {invalid}")
    return {"llvm_ir": valid.stdout, "diagnostic": invalid.stderr}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("baseline", type=Path)
    parser.add_argument("candidate", type=Path)
    args = parser.parse_args()
    base = snapshot(args.baseline.absolute())
    test = snapshot(args.candidate.absolute())
    if base != test:
        raise ValueError("the two compilers produced different output")
    print(
        json.dumps(
            {
                k: {"bytes": len(v), "sha256": hashlib.sha256(v).hexdigest()}
                for k, v in base.items()
            },
            indent=2,
        )
    )


if __name__ == "__main__":
    main()

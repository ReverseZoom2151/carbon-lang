#!/usr/bin/env python3
"""Compare generic imports and imported impl lookup across compilers."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import hashlib
import json
import subprocess
import tempfile
from collections.abc import Sequence
from pathlib import Path

FILES = {
    "measures.carbon": """package Measures;
interface Score(T: type) { fn Read(self) -> i32; }
class Item {}
impl Item as Score(i32) { fn Read(unused self) -> i32 { return 5; } }
impl Item as Score(bool) { fn Read(unused self) -> i32 { return 7; } }
""",
    "other.carbon": """package Other;
import Measures;
interface Score(T: type) { fn Read(self) -> i32; }
impl Measures.Item as Score(i32) { fn Read(unused self) -> i32 { return 3; } }
""",
    "base.carbon": """library "base";
fn Identity[T: Core.Copy](x: T) -> T { return x; }
""",
    "left.carbon": """library "left";
import library "base";
fn Left(x: i32) -> i32 { return Identity(x) + 1; }
""",
    "right.carbon": """library "right";
import library "base";
fn Right(x: i32) -> i32 { return Identity(x) * 2; }
""",
    "main.carbon": """import library "left";
import library "right";
import Measures;
import Other;

fn ScoreItem(x: Measures.Item) -> i32 {
  return x.(Measures.Score(i32).Read)() + x.(Measures.Score(bool).Read)()
         + x.(Other.Score(i32).Read)();
}

class Local {}
impl Local as Measures.Score(i32) { fn Read(unused self) -> i32 { return 11; } }

fn Run() -> i32 {
  let x: Measures.Item = {};
  let y: Local = {};
  if (ScoreItem(x) != 15 or y.(Measures.Score(i32).Read)() != 11) { return 1; }
  return Left(13) + Right(14);
}
""",
}


def invoke(
    command: Sequence[str | Path], cwd: Path, expected_status: int = 0
) -> subprocess.CompletedProcess[bytes]:
    p = subprocess.run(command, cwd=cwd, capture_output=True)
    if p.returncode != expected_status:
        raise RuntimeError(
            f"{command} exited {p.returncode}\n{p.stderr.decode()}"
        )
    return p


def collect(compiler: Path, root: Path) -> tuple[bytes, dict[str, bytes]]:
    for filename, source in FILES.items():
        (root / filename).write_text(source)
    valid = [*FILES]
    ir = invoke(
        [
            compiler,
            "compile",
            "--phase=lower",
            "--dump-llvm-ir",
            "--exclude-dump-file-prefix=/",
            "--no-debug-info",
            *valid,
        ],
        root,
    ).stdout
    for symbol in (b"Left", b"Right", b"Identity", b"ScoreItem", b"@main("):
        assert symbol in ir, f"missing {symbol} from LLVM IR"
    invoke(
        [compiler, "build", "--optimize=speed", "--output=app", *valid], root
    )
    invoke([root / "app"], root, expected_status=42)

    diagnostics = {}
    invalid_calls = (
        ("bad_argument", "Right(14)", "Right(false)", b"bool"),
        ("missing_impl", "Score(bool)", "Score(i64)", b"i64"),
    )
    for case, before, after, needle in invalid_calls:
        (root / "main.carbon").write_text(
            FILES["main.carbon"].replace(before, after)
        )
        diagnostic = invoke(
            [compiler, "compile", "--phase=check", *valid], root, 1
        ).stderr
        assert all(
            text in diagnostic for text in (b"main.carbon", b"error:", needle)
        )
        diagnostics[case] = diagnostic
    return ir, diagnostics


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("baseline", type=Path)
    parser.add_argument("candidate", type=Path)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="carbon-diamond-") as scratch:
        root = Path(scratch)
        ir, diagnostics = collect(args.baseline.absolute(), root)
        new_ir, new_diagnostics = collect(args.candidate.absolute(), root)
    assert ir == new_ir, "LLVM IR changed"
    assert diagnostics == new_diagnostics, "diagnostic text changed"
    print(
        json.dumps(
            {
                "valid_exit_code": 42,
                "ir_bytes": len(ir),
                "ir_sha256": hashlib.sha256(ir).hexdigest(),
                "diagnostics": {
                    case: {
                        "sha256": hashlib.sha256(data).hexdigest(),
                        "text": data.decode(),
                    }
                    for case, data in diagnostics.items()
                },
            },
            indent=2,
            ensure_ascii=False,
        )
    )


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Recompute the full, unreduced sums using the independent Python oracle."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import json
import sys
from collections.abc import Iterable, Iterator
from pathlib import Path
from typing import Any

HERE = Path(__file__).resolve().parent
BASE = HERE.parents[1]
sys.path.insert(0, str(BASE))
from verify_reference import escape_count  # noqa: E402

ORIGINAL = [(8, 6, 12), (480, 320, 96), (768, 512, 128), (960, 640, 160)]
ADDITIONAL = [(481, 177, 37), (514, 233, 65), (639, 319, 201)]


def pixel_counts(
    width: int, height: int, cap: int, first: int, end: int
) -> Iterator[tuple[int, int, int]]:
    xs = [-8192 + c * 12288 // (width - 1) for c in range(width)]
    for row in range(first, end):
        y = -4608 + row * 9216 // (height - 1)
        for column, x in enumerate(xs):
            yield row, column, escape_count(x, y, cap)


def weighted_sum(counts: Iterable[tuple[int, int, int]]) -> int:
    return sum(
        ((col + 1) * (row % 17 + 1) + 1) * count for row, col, count in counts
    )


def originals_and_additional() -> dict[str, list[dict[str, Any]]]:
    cases = {}
    for group, shapes in (("original", ORIGINAL), ("additional", ADDITIONAL)):
        cases[group] = []
        for width, height, cap in shapes:
            args = [width, height, cap, 0, height]
            total = weighted_sum(pixel_counts(*args))
            cases[group].append(
                {"args": args, "sum": total, "checksum": total % (2**31 - 1)}
            )
    original_text = "".join(
        f"{c['args'][0]}x{c['args'][1]} cap={c['args'][2]} "
        f"checksum={c['checksum']}\n"
        for c in cases["original"]
    )
    assert original_text == (BASE / "expected.txt").read_text()
    return cases


if __name__ == "__main__":
    computed = originals_and_additional()
    if computed != json.loads((HERE / "expected.json").read_text()):
        raise SystemExit("Full Python reference and expected.json disagree")
    print("All seven image sums and checksums match the Python reference.")

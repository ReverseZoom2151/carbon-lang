"""Verify a framed Snappy decoder with streams written by cramjam 2.11.0."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""


import argparse
import hashlib
import json
import random
import subprocess
from importlib import import_module
from pathlib import Path

IDENTIFIER = bytes.fromhex("ff 06 00 00 73 4e 61 50 70 59")


def main() -> None:
    cramjam = import_module("cramjam")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("decoder", type=Path)
    parser.add_argument("snappy_testdata", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    decoder = args.decoder.resolve()
    corpus = args.snappy_testdata
    inputs = {
        "short": b"Carbon + Snappy\n",
        "zero-bytes": bytes(65536),
        "two-blocks": bytes(range(256)) * 256 + b"x",
        "incompressible": random.Random(102).randbytes(180000),
    }
    for name in ("alice29.txt", "fireworks.jpeg", "geo.protodata", "html"):
        inputs[name] = (corpus / name).read_bytes()

    cases = {"identifier-only": (IDENTIFIER, b"")}
    for name, payload in inputs.items():
        frame = bytes(cramjam.snappy.compress(payload))
        assert frame.startswith(IDENTIFIER)
        cases[name] = frame, payload
    skip = bytes.fromhex("80 03 00 00 11 22 33 fe 01 00 00 00")
    cases["skippable-and-padding"] = (
        IDENTIFIER + skip + cases["short"][0][len(IDENTIFIER) :],
        inputs["short"],
    )
    cases["concatenated-streams"] = (
        cases["zero-bytes"][0] + cases["incompressible"][0],
        inputs["zero-bytes"] + inputs["incompressible"],
    )

    verified = {}
    for name, (frame, expected) in cases.items():
        if bytes(cramjam.snappy.decompress(frame)) != expected:
            raise RuntimeError(f"reference decode disagreed for {name}")
        proc = subprocess.run([decoder], input=frame, capture_output=True)
        if proc.returncode or proc.stdout != expected:
            raise RuntimeError(
                f"{name}: exit {proc.returncode}, {len(proc.stdout)} bytes"
            )
        verified[name] = {
            "input_bytes": len(frame),
            "decoded_bytes": len(expected),
            "sha256": hashlib.sha256(expected).hexdigest(),
        }
    report = {"cramjam_version": cramjam.__version__, "cases": verified}
    args.output.write_text(json.dumps(report, indent=2) + "\n")
    total = sum(v["decoded_bytes"] for v in verified.values())
    print(f"{len(verified)} streams, {total} decoded bytes")


if __name__ == "__main__":
    main()

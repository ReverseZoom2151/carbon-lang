"""Check framed streams against their original bytes and specified errors."""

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


def chunk(kind: int, data: bytes = b"") -> bytes:
    return bytes([kind]) + len(data).to_bytes(3, "little") + data


IDENTIFIER = chunk(255, b"sNaPpY")
CORPUS = (
    "alice29.txt",
    "asyoulik.txt",
    "fireworks.jpeg",
    "geo.protodata",
    "html",
    "html_x_4",
    "kppkn.gtb",
    "lcet10.txt",
    "paper-100k.pdf",
    "plrabn12.txt",
    "urls.10K",
)


def crc_table() -> list[int]:
    table = []
    for i in range(256):
        crc = i
        for _ in range(8):
            crc = (crc >> 1) ^ (0x82F63B78 if crc & 1 else 0)
        table.append(crc)
    return table


TABLE = crc_table()


def checksum(data: bytes) -> bytes:
    crc = 0xFFFFFFFF
    for byte in data:
        crc = (crc >> 8) ^ TABLE[(crc ^ byte) & 255]
    crc ^= 0xFFFFFFFF
    masked = ((crc >> 15) | (crc << 17)) + 0xA282EAD8
    return (masked & 0xFFFFFFFF).to_bytes(4, "little")


def check(app: Path, frame: bytes, status: int, expected: bytes) -> None:
    result = subprocess.run([app], input=frame, capture_output=True)
    if result.returncode != status or result.stdout != expected:
        raise ValueError(
            f"{app}: expected status {status}, length {len(expected)}; "
            f"got {result.returncode}, {len(result.stdout)}"
        )


def smoke(app: Path, data_error: int = 2, private: bool = False) -> None:
    # Compressed Snappy block for "abcabcabcabc" with one back-reference.
    original = b"abc" * 4
    block = bytes.fromhex("0c 08 61 62 63 22 03 00")
    data = checksum(original)
    check(
        app,
        IDENTIFIER + chunk(0, data + block) + chunk(1, data + original),
        0,
        original * 2,
    )
    check(app, IDENTIFIER + chunk(2), data_error, b"")
    # Declared length one followed by no tag passes the length query, then
    # fails RawUncompress. This specifically exercises the private edit.
    check(
        app,
        IDENTIFIER + chunk(0, bytes(4) + b"\x01"),
        7 if private else data_error,
        b"",
    )


def full(app: Path, corpus: Path, encoder: Path) -> dict[str, object]:
    results = {}
    files = {name: (corpus / name).read_bytes() for name in CORPUS}
    files.update(
        {
            "empty": b"",
            "boundary": bytes(range(256)) * 256,
            "binary": bytes(range(256)),
        }
    )
    assert checksum(b"123456789") == bytes.fromhex("e5 b0 8a c7")
    for name, original in files.items():
        frame = bytearray(IDENTIFIER)
        # Exercise both block encodings on every nonempty corpus member.
        for begin in range(0, max(1, len(original)), 32768):
            part = original[begin : begin + 32768]
            block = subprocess.check_output([encoder], input=part)
            frame += chunk(0, checksum(part) + block)
            frame += chunk(128, b"skipped") + chunk(254) + IDENTIFIER
            frame += chunk(1, checksum(part) + part)
        expected = b"".join(
            original[i : i + 32768] * 2 for i in range(0, len(original), 32768)
        )
        check(app, bytes(frame), 0, expected)
        results[name] = {
            "output_bytes": len(expected),
            "sha256": hashlib.sha256(expected).hexdigest(),
        }
    exact = files["boundary"]
    check(
        app,
        IDENTIFIER
        + chunk(
            0, checksum(exact) + subprocess.check_output([encoder], input=exact)
        ),
        0,
        exact,
    )
    check(app, IDENTIFIER + chunk(1, checksum(exact) + exact), 0, exact)
    smoke(app)
    for invalid in [
        b"",
        b"\xff",
        IDENTIFIER[:-1],
        chunk(255, b"SNAPPY"),
        chunk(1),
        IDENTIFIER + chunk(127),
        IDENTIFIER + chunk(0, b"\x00"),
        IDENTIFIER + chunk(1, bytes(4) + b"bad crc"),
        IDENTIFIER + chunk(1, bytes(4 + 65537)),
        IDENTIFIER
        + chunk(
            0, bytes(4) + subprocess.check_output([encoder], input=bytes(65537))
        ),
        IDENTIFIER + chunk(129, b"truncated")[:-1],
    ]:
        check(app, invalid, 2, b"")
    return results


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--corpus", type=Path, required=True)
    parser.add_argument("--encoder", type=Path, required=True)
    parser.add_argument("app", type=Path)
    opt = parser.parse_args()
    print(
        json.dumps(
            full(opt.app.resolve(), opt.corpus, opt.encoder.resolve()), indent=2
        )
    )

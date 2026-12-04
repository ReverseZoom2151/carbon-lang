"""Build both Snappy callers and compare their binary output."""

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


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--carbon", required=True, type=Path)
    parser.add_argument("--snappy-src", required=True, type=Path)
    parser.add_argument("--build-dir", required=True, type=Path)
    parser.add_argument(
        "--results", type=Path, help="Write the verification record as JSON"
    )
    args = parser.parse_args()
    carbon = args.carbon.absolute()
    src = args.snappy_src.resolve()
    out = args.build_dir.resolve()
    demo = Path(__file__).resolve().parent
    clang_dir = carbon.parent.parent / "lib/carbon/llvm/bin"
    lib = out / "lib"
    subprocess.run(
        [
            "cmake",
            "-S",
            src,
            "-B",
            lib,
            "-G",
            "Ninja",
            "-DCMAKE_BUILD_TYPE=Release",
            "-DCMAKE_EXPORT_COMPILE_COMMANDS=ON",
            "-DSNAPPY_BUILD_TESTS=OFF",
            "-DSNAPPY_BUILD_BENCHMARKS=OFF",
            f"-DCMAKE_C_COMPILER={clang_dir}/clang",
            f"-DCMAKE_CXX_COMPILER={clang_dir}/clang++",
        ],
        check=True,
    )
    subprocess.run(["cmake", "--build", lib, "--target", "snappy"], check=True)
    flags = ["-std=c++11", f"-I{src}", f"-I{lib}", f"-I{demo}"]
    for name in ("io", "baseline", "reference_encoder"):
        subprocess.run(
            [
                carbon,
                "clang",
                "--",
                "--driver-mode=g++",
                *flags,
                "-c",
                demo / f"{name}.cpp",
                "-o",
                out / f"{name}.o",
            ],
            check=True,
        )
    subprocess.run(
        [
            carbon,
            "compile",
            f"--output={out}/decode.o",
            demo / "decode.carbon",
            "--",
            *flags,
        ],
        check=True,
    )
    for name in ("decode", "baseline", "reference_encoder"):
        subprocess.run(
            [
                carbon,
                "link",
                f"--output={out}/{name}",
                out / f"{name}.o",
                out / "io.o",
                "--",
                lib / "libsnappy.a",
            ],
            check=True,
        )
    payloads = {
        "empty": b"",
        "text": b"Carbon + Snappy\n",
        "binary": bytes(range(256)),
        **{name: (src / "testdata" / name).read_bytes() for name in CORPUS},
    }
    blocks = {
        name: (
            subprocess.check_output([out / "reference_encoder"], input=payload),
            payload,
        )
        for name, payload in payloads.items()
    }
    # One three-byte literal followed by a nine-byte back-reference.
    blocks["copy-tag"] = (bytes.fromhex("0c 08 61 62 63 22 03 00"), b"abc" * 4)
    results = {}
    for name, (block, expected) in blocks.items():
        for caller in ("decode", "baseline"):
            actual = subprocess.run(
                [out / caller], input=block, stdout=subprocess.PIPE, check=True
            ).stdout
            if actual != expected:
                raise ValueError(
                    f"{caller} returned incorrect bytes for {name}"
                )
        results[name] = {
            "compressed_bytes": len(block),
            "output_bytes": len(expected),
            "sha256": hashlib.sha256(expected).hexdigest(),
        }
    revision = subprocess.check_output(
        ["git", "-C", src, "rev-parse", "HEAD"], text=True
    ).strip()
    report = {"snappy_revision": revision, "cases": results}
    encoded = json.dumps(report, indent=2) + "\n"
    if args.results:
        args.results.write_text(encoded)
    print(encoded, end="")


if __name__ == "__main__":
    main()

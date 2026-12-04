#!/usr/bin/env python3
"""Generate matching projects with a selectable Carbon group size."""

__copyright__ = """
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
"""

import argparse
import importlib.util
import os
import shlex
import shutil
from pathlib import Path
from types import ModuleType


def scaling_generator() -> ModuleType:
    path = Path(__file__).resolve().parents[1] / "study.py"
    spec = importlib.util.spec_from_file_location("scaling_study", path)
    assert spec and spec.loader
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


study = scaling_generator()


def generate(root: Path, carbon: Path, clang: Path, n: int, size: int) -> None:
    if min(n, size) < 1:
        raise ValueError("use a positive fan-out and batch size")
    root.mkdir()
    for lang in study.LANGS:
        study.write_project(root / lang, lang, n, carbon, clang)
    if size == 1:
        return
    folder = root / "carbon"
    shutil.copy(Path(__file__).with_name("compile_group.sh"), folder)
    manifest = folder / "build.ninja"
    lines = manifest.read_text().splitlines()
    # Keep the original entrypoint and link edges, targets and flags.
    lines = [line for line in lines if not line.startswith("build leaf")]
    driver = shlex.quote(str(carbon)).replace("$", "$$")
    driver_dep = (
        str(carbon).replace("$", "$$").replace(" ", "$ ").replace(":", "$:")
    )
    flags = study.CARBON_FLAGS.removesuffix(" --output-last-input-only")
    lines.extend(
        [
            "rule group",
            "  command = ./compile_group.sh $stage $members -- "
            f"{driver} compile {flags}",
            "  restat = 1",
        ]
    )
    for begin in range(0, n, size):
        names = [study.leaf(i) for i in range(begin, min(begin + size, n))]
        stage = f".group{begin:03}"
        (folder / stage).mkdir()
        inputs = ["settings.carbon"]
        outputs = []
        for name in names:
            inputs.extend([f"{name}.carbon", f"{name}.impl.carbon"])
            outputs.append(f"{name}.o")
        for src in inputs:
            (folder / stage / src).symlink_to(Path("..") / src)
        lines.extend(
            [
                f"build {' '.join(outputs)}: group {' '.join(inputs)}"
                f" | compile_group.sh build.ninja {driver_dep}",
                f"  stage = {stage}",
                "  members = " + " ".join(names),
            ]
        )
    manifest.write_text("\n".join(lines) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--carbon", default=os.environ.get("CARBON", "carbon"))
    parser.add_argument("--fanout", type=int, default=32)
    parser.add_argument("--size", type=int, default=8)
    parser.add_argument("directory", type=Path)
    args = parser.parse_args()
    driver, clang, _ = study.locate(args.carbon)
    generate(args.directory, driver, clang, args.fanout, args.size)

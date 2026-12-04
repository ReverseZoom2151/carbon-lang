# Checking stale C++ object files with GNU Make

<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

The test builds two C++ translation units. One uses
`sizeof(Carbon::Geometry::Point)`. The other prints the size and has no Carbon
inputs. The build obtains each object's dependencies from the depfile written by
`carbon clang`. The Makefile never names the Carbon source as a prerequisite.

The test adds a second 32-bit field to the Carbon record. A correct incremental
build recompiles the caller, keeps the independent object byte-for-byte
unchanged with its original timestamp, and prints 8. The following build is
idle. A forced caller rebuild checks the expected layout independently.

The script runs the scenario with both `-MD` and `-MMD`. The Carbon filename
includes a space and a literal `#`, so GNU Make also verifies that the
dependency writer escapes those characters. Each run uses a temporary directory.

On the original branch, both modes still printed 4 after the edit and printed 8
after a forced compile. With the fix, both printed 8 on the first incremental
build, left the unrelated object untouched, and needed no further build.
[Original results](before.json) · [Patched results](after.json)

Run on Linux or WSL with GNU Make, a system C++ linker driver, and Python 3.
Point the first command at a compiler from the
[upstream C++ import branch](https://github.com/carbon-language/carbon-lang/pull/8250)
before the dependency change. Point the second command at the patched compiler.

```bash
python3 -B verify.py --expect-stale /path/to/baseline/bin/carbon
python3 -B verify.py /path/to/patched/bin/carbon
```

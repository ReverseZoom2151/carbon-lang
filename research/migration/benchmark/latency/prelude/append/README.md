# Append known instruction constants directly

<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

With the same linker, the optimized candidate rebuilt the Mandelbrot kernel and
executable **2.24 ms faster at the paired median** across 64 edits. The paired
95% bootstrap interval was 1.19 to 2.87 ms faster. Ordinary builds also favored
the candidate in two runs, with one run compatible with a tie. These timings
apply to this warm single-file edit and this host.

The checker records constants by instruction ID. Previously, a new slot received
a default value during resize and immediately received its final value in a
second write. The change appends its final value when the slot is new, fills
only skipped indices on an out-of-order write, and overwrites existing slots as
before. In a check of `fn F() {}` with Core, the number of constant-store resize
calls fell from 102,494 to 7,360 and guest instructions fell from 407.6 million
to 402.7 million. Compiling the real kernel took 514.1 million guest
instructions before the patch and 509.0 million after it.
[Resize counts](resize-calls.json) ·
[Kernel instruction counts](kernel-callgrind.json)

The local branch is `perf/append-constant-values` at
`9bfd3ed2fdbf9261f51b3a064fc8cdc83ad456d9`, based directly on Carbon trunk
`5902d5048fef54750d5c135dcfaab3caae673c3d`. Apply its
[Git patch](compiler.patch) with `git am` on that base. The other imported-impl
scan experiment is independent.

## Measured times

Times are in milliseconds. Each arm's column reports its median. The paired
delta is the median candidate-minus-baseline difference computed across matched
trials. [Method and reproduction](../README.md#workloads-and-verification)

| Workload | Run | Baseline | Candidate | Paired delta | Bootstrap 95% interval |
| --- | ---: | ---: | ---: | ---: | ---: |
| Whole warm rebuild | 1 | 137.17 | 131.76 | -5.38 | [-6.22, -4.38] |
| Whole warm rebuild | 2 | 121.63 | 120.92 | -1.34 | [-2.31, +0.93] |
| Kernel compile action | 1 | 101.00 | 98.00 | -4.00 | [-4.00, -3.00] |
| Kernel compile action | 2 | 93.00 | 92.00 | -1.00 | [-3.00, +0.00] |
| Link action | 1 | 31.50 | 30.00 | -2.00 | [-2.00, -1.00] |
| Link action | 2 | 27.00 | 27.00 | +0.00 | [-0.50, +0.50] |
| Prelude Nothing | 1 | 53.52 | 52.81 | -0.72 | [-1.40, +0.17] |
| Prelude Nothing | 2 | 53.28 | 52.26 | -0.22 | [-1.74, +0.94] |
| Prelude SingleType | 1 | 53.99 | 53.16 | -0.77 | [-1.28, -0.09] |
| Prelude SingleType | 2 | 52.41 | 52.87 | +0.37 | [-1.11, +1.24] |
| Prelude ManyTypesManyImpls | 1 | 56.33 | 55.48 | -0.46 | [-1.20, +0.04] |
| Prelude ManyTypesManyImpls | 2 | 55.54 | 55.04 | -1.26 | [-2.66, +1.01] |
| Prelude NonTrivialAmount | 1 | 55.87 | 54.97 | -0.76 | [-1.50, -0.26] |
| Prelude NonTrivialAmount | 2 | 55.59 | 54.46 | +0.11 | [-2.79, +0.98] |

Run 1 used 64 real rebuild pairs and 24 upstream prelude benchmark pairs. Run 2
used 48 and 16. The short in-process benchmarks generally favored the candidate
in run 1 and had wider intervals in run 2. [Run 1 raw samples](run-1.json) ·
[Run 2 raw samples](run-2.json)

The fixed-linker control used the same baseline Carbon driver for both link
commands. Whole-build medians were 129.93 and 127.07 ms. The candidate's kernel
compile action was 2.00 ms faster at the paired median, with a 95% interval of
1.50 to 3.00 ms faster. The link action's paired median was zero. In a separate
driver startup control, `carbon version` differed by +0.02 ms, with a 95%
interval of −0.14 to +0.24 ms. [Fixed-linker samples](fixed-link.json) ·
[Driver startup](startup.json)

A longer upstream `BM_PreludeCompile/Nothing` run used 32 balanced pairs with 16
timed compilations per arm. In-process CPU medians were 52.14 and 51.70 ms. The
candidate saved 0.408 ms per check at the paired median, with a 95% interval of
0.007 to 0.963 ms. Paired elapsed time fell 0.571 ms, with a 95% interval of
0.203 to 0.871 ms. [Longer upstream benchmark](long-prelude.json)

## Correctness and install archive

All eight selected Bazel tests passed, including all 1,790 toolchain file tests,
the SemIR unit tests, the value-store unit test, and the upstream prelude
benchmark smoke test. Both standard timing runs checked that the generated
kernel objects matched byte-for-byte, both row and tile checksum modes produced
the known answers, and every immediate rebuild was idle. A separate
valid-program LLVM IR comparison and an error-diagnostic comparison also matched
byte-for-byte. [Bazel test results](test-results.txt) ·
[IR and diagnostic controls](verify.json)

The Linux x86-64 install tarball for this candidate is stored at
`D:/carbon-roadmap-builds/artifacts/carbon-constant-append-linux-x86_64-9bfd3ed2f.tar`.
Its SHA-256 is
`359dc22e2936eacdd1fbe4443723c9da234d685ba175d680bcd7a154dc9a26df`. Extracting
the archive yielded the same compiler binary used for timing. The extracted
compiler produced the same real kernel object as trunk and passed the
independent IR and diagnostic controls. [Archive verification](package.json) ·
[Packaged compiler controls](verify-package.json)

For reproducing the confidence intervals and in-process probes, follow the
[harness commands](../README.md#reproduction) using this patch. The fixed-linker
experiment appends `--rebuilds-only --common-linker "$BASE" --seed 287531` to
the 64-pair invocation. Driver startup uses `python3 startup.py "$BASE" "$TEST"
--cpu 26 --output startup.json`.

Reproduce the longer prelude check with `python3 prelude_only.py "$BASE_BENCH"
"$TEST_BENCH" --cpu 24 --pairs 32 --iterations 16 --scratch /tmp --output
long-prelude.json`.

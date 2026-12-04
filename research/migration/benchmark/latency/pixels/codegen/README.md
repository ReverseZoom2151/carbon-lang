# Why two-pixel Carbon beat C++ in this benchmark

<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

On the baseline x86-64 target, LLVM's straight-line vectorizer (SLP) combined
part of the C++ two-pixel recurrence into vector operations. Disabling that one
optimizer pass reduced full-image C++ time by **25.6–26.0%** in two builds. That
brought C++ within **1.1–1.5%** of two-pixel Carbon on the four original images.
A standalone pair calculation reproduced the effect with the image traversal,
checksum weighting and row callbacks removed. [C++ reduction](pair.cpp) ·
[Carbon reduction](pair.carbon) · [Baseline session A](x86-64-a.json) ·
[Baseline session B](x86-64-b.json)

## What changed in the generated code

Both sources iterate two adjacent pixels together until one escapes. They call a
small finishing function for each lane to complete any remaining iterations. The
reduced function returns the first pixel's iteration count plus twice the
second's. C++ and Carbon both inline that helper in the final optimized function
on the baseline target. The two compilers make different packing decisions in
the preceding, shared loop. [C++ disassembly](code-x86-64/pair-cpp.s) ·
[Carbon disassembly](code-x86-64/pair-carbon.s)

Clang's IR immediately before and after the SLP pass shows exactly where the
vector work appears. That pass introduces a two-element vector multiply and
several shuffles. The final C++ loop moves values between integer and vector
registers, uses integer multiplies for the escape test, then uses two SSE2
`pmuludq` instructions for the packed update. Carbon keeps the updates in
integer registers. On this target the reduced Carbon and C++-without-SLP
functions each contain 12 static scalar multiply instructions. The default C++
function contains 10 scalar multiplies, two packed multiplies and five `pshufd`
instructions. These are counts in the function body. Dynamic counts depend on
the input. [SLP pass dump](code-x86-64/pair-cpp-slp-pass.ll) ·
[C++ with SLP disabled](code-x86-64/pair-cpp-no-slp.s)

Two interventions test the explanation. Passing `-fno-slp-vectorize` to C++
removes the packed update. Passing `-fno-vectorize`, which controls the separate
loop vectorizer, produces byte-for-byte identical disassembly of the C++ kernel
and nearly identical timings. In the converse test, moving the scalar finishing
loop into the Carbon caller **in the source** gives LLVM a different starting
representation. It now generates the same static counts of scalar multiplies,
packed multiplies and shuffles as default C++, and elapsed time rises about 40%.
The experiments measure the combined cost of packing, extracting, multiplying
and scheduling across iterations. An individual shuffle’s contribution remains
unknown. [Carbon source transformation](inline-tail.patch) ·
[Transformed Carbon disassembly](code-x86-64/pair-carbon-inline.s)

## Results

Each cell gives the median milliseconds in two independent builds, A / B. The
reduced pair workload repeats 80 fixed input pairs 3,000 times. The application
column sums kernel time across the original four images. Times for the reduced
and full workloads have different denominators.

| Baseline x86-64 build | Reduced pairs | Full application |
|---|---:|---:|
| C++ two pixels, defaults | 46.48 / 49.79 | 98.89 / 105.88 |
| C++ two pixels, SLP off | 32.94 / 35.28 | 73.12 / 78.36 |
| C++ two pixels, loop vectorization off | 46.38 / 49.72 | 98.79 / 105.96 |
| Carbon two pixels, defaults | 33.01 / 35.58 | 72.14 / 77.35 |
| Carbon two pixels, finishing loop moved into caller | 46.34 / 49.61 | — |
| C++ four pixels, defaults | — | 47.18 / 50.47 |
| Carbon four pixels, defaults | — | 47.01 / 50.36 |

Across each set of 30 within-trial comparisons, default two-pixel Carbon beat
default two-pixel C++ in every trial on both the original and the three
additional images. On the additional images, disabling C++ SLP closed most of
the gap and left Carbon ahead by **4.4% / 4.8%**. The four-pixel implementations
remain faster than either two-pixel version. Percentage comparisons in this
report use the median of within-trial ratios.
[Per-trial measurements A](x86-64-a.json) ·
[Per-trial measurements B](x86-64-b.json)

The target matters. On the **same processor**, explicitly targeting `x86-64-v3`
enabled different instructions and both languages used packed multiplies in the
two-pixel application. Default Carbon's advantage on the original images
decreased to **7.3% / 7.2%**. Disabling C++ SLP changed full-image time by
**−2.9% / −4.0%**. Four-pixel C++ was fastest, with Carbon taking **6.5% /
6.3%** longer. The reduced pair on v3 still favored C++ with SLP off. The
full-application effect was smaller than the reduction suggested on this target.
[v3 session A](x86-64-v3-a.json) · [v3 session B](x86-64-v3-b.json) ·
[v3 disassembly and optimized IR](code-x86-64-v3)

## Verification and reproduction

A third, independently launched x86-64 build repeated 30 balanced trials with
seed 17309. Turning off C++ SLP reduced original-image time by a paired median
of 25.9%. Carbon with its finishing loop moved into the caller slowed by 38.9%
on the reduced pairs. [Replication data](x86-64-replication.json)

All timed pairs were checked individually against the independent Python
escape-count function. The corpus includes asymmetric pairs, swapped lane order,
immediate escape, interior points and caps of zero and one. The harness also
checks the accumulated timed sum. Every full-image invocation verifies both the
full weighted sum and the modular checksum for all seven images using the
original expected data.
[Independent pixel reference](../../../verify_reference.py) ·
[Full-image expectations](../expected.json) ·
[Experiment harness](experiment.py)

The recorded runs used the December 3 Carbon nightly `+94e8bc6` and its bundled
Clang 24 on a Ryzen Threadripper PRO 5975WX under WSL2. Both frontends used the
same target triple, explicit CPU target and generic tuning. Clang used `-O3` and
Carbon used `--optimize=speed`. Each session built fresh binaries, warmed them,
then ran 30 trials with every implementation equally represented in each
execution position within its workload. The shared machine had other builds
active. Raw JSON includes load averages, order, every timing, checksums,
source/object hashes and compiler details. The second ISA measurement uses the
same physical machine. Comparison across architectures will require another
machine.

Run the following from this directory on Linux or WSL with the nightly
installed. Set `CARBON` to its `bin/carbon` launcher. Choose an allowed logical
CPU using `--cpu`. Use a v3-capable CPU for the last two experiments. The
optional artifacts path must be a new directory.

```bash
python3 -B experiment.py --carbon "$CARBON" --cpu 8 --seed 48217 --output /tmp/base-a.json --artifacts /tmp/base-code
python3 -B experiment.py --carbon "$CARBON" --cpu 8 --seed 61283 --output /tmp/base-b.json
python3 -B experiment.py --carbon "$CARBON" --cpu 8 --target-cpu x86-64-v3 --seed 56591 --output /tmp/v3-a.json
python3 -B experiment.py --carbon "$CARBON" --cpu 8 --target-cpu x86-64-v3 --seed 61861 --output /tmp/v3-b.json
python3 -B report.py /tmp/base-a.json /tmp/base-b.json /tmp/v3-a.json /tmp/v3-b.json
```

For the optimizer pass dump alone, set `CLANGXX` to the bundled `clang++`. The
output contains the reduced C++ function on both sides of the SLP pass.

```bash
"$CLANGXX" -O3 -march=x86-64 -mtune=generic \
  -mllvm -print-before=slp-vectorizer -mllvm -print-after=slp-vectorizer \
  -mllvm -filter-print-funcs=_Z9PairCountiiii -c pair.cpp \
  -o /tmp/pair.o 2> /tmp/pair-cpp-slp-pass.ll
```

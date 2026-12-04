# Carbon Core checking and kernel rebuild latency

<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

Directly appending known instruction constants improved the real kernel rebuild
with a fixed linker by 2.24 ms at the paired median. The patch also reduced
executed guest instructions in the kernel compilation by 1.0%. The first
experiment below found repeated imported impl scans and reduced them; its
end-to-end results led us to pursue the append change.
[Constant append results and packaged compiler](append/README.md)

## Reusing imported impl scans

The compiler implicitly checks the Core prelude on each fresh compilation. Many
distinct type queries ask the same imported library about implementations of the
same interface. The patch remembers when that library's scan is complete. It
continues to match each query against the local impl store, including
declarations added later. A nested lookup during an unfinished import can still
scan that library. The cache lasts for the check of one file.

The baseline is Carbon trunk `5902d5048fef54750d5c135dcfaab3caae673c3d`. The
candidate is local commit `bf36df71e2b578192b404f87b478403fd06d6e55` on
`perf/reuse-imported-impl-scans`. The portable [Git patch](compiler.patch)
applies with `git am` in a checkout at the baseline.

## Results for imported impl scans

The change removed repeated imports but did not demonstrate a faster kernel
rebuild. The standard runs showed a 3.23 ms and a 1.57 ms paired slowdown.
Reusing the baseline linker on both sides gave +0.04 ms with a 95% interval of
−1.06 to +1.45 ms. A command that only prints the driver version took 0.44 ms
longer in the candidate binary, with an interval of +0.33 to +0.62 ms. The two
binaries have different code layouts. These controls do not establish which
binary or system effects produced the timing differences.

| Measurement | Run | Baseline median, ms | Candidate median, ms | Paired candidate minus baseline, ms | Bootstrap 95% interval, ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| Whole warm rebuild | 1 | 140.13 | 142.59 | +3.23 | [+1.80, +4.10] |
| Whole warm rebuild | 2 | 165.74 | 166.04 | +1.57 | [-0.69, +2.39] |
| Kernel compile action | 1 | 104.00 | 106.00 | +1.50 | [-1.00, +3.00] |
| Kernel compile action | 2 | 115.50 | 115.00 | +0.00 | [-1.00, +1.00] |
| Link action | 1 | 32.00 | 34.00 | +2.00 | [+1.00, +2.00] |
| Link action | 2 | 47.00 | 48.50 | +1.00 | [+0.00, +1.50] |
| Prelude Nothing | 1 | 55.01 | 55.04 | +0.36 | [-0.17, +1.72] |
| Prelude Nothing | 2 | 53.22 | 52.89 | +0.72 | [-0.55, +1.93] |
| Prelude SingleType | 1 | 54.55 | 55.24 | +0.99 | [+0.20, +1.50] |
| Prelude SingleType | 2 | 53.20 | 53.41 | +0.72 | [-1.29, +1.50] |
| Prelude ManyTypesManyImpls | 1 | 57.45 | 57.76 | +0.44 | [-1.13, +1.18] |
| Prelude ManyTypesManyImpls | 2 | 55.01 | 55.64 | +1.18 | [-0.28, +1.94] |
| Prelude NonTrivialAmount | 1 | 57.68 | 57.10 | -0.09 | [-1.62, +0.53] |
| Prelude NonTrivialAmount | 2 | 54.95 | 56.19 | +0.75 | [-0.52, +1.65] |

Callgrind counted 4,547 → 474 calls to `ImportImpl` from candidate collection on
the empty program and 4,851 → 556 on the actual kernel. Total guest instructions
fell by 0.60% and 0.53%, respectively. The synthetic 1, 16, 64 and 128
implementation cases showed no wall-time improvement in this build. The
candidate stays local as a measured experiment.

[64-pair run](run-1.json) · [48-pair run](run-2.json) ·
[Fixed-linker crossover](fixed-link-summary.json) ·
[Driver startup](startup.json) · [Scaling experiment](scaling.json) ·
[Kernel instruction counts](kernel-callgrind.json)

## Workloads and verification

-   The CMake workload shares one Carbon source tree across two warm Ninja build
    directories. Each pair applies the same comment edit and checks that Ninja
    recompiles the kernel and relinks the executable. It checks that an
    immediate rebuild is idle. Both compilers produce identical object bytes for
    that source path and pass both the row and tile checksum tests at the start
    and end of each run.
-   The upstream `BM_PreludeCompile` executable runs an in-memory check of Core
    and four consumer programs. Each sample uses three timed compiler
    invocations per case. The summary uses benchmark CPU time. The raw files
    also contain elapsed time. Each process runs the upstream untimed
    memory-counter compilation before its timed iterations.
-   Two runs alternate the two compilers within matched pairs, shuffling equal
    numbers of baseline-first and candidate-first pairs with different seeds.
    The tables report each arm's median and the median of within-pair
    differences. The 95% intervals bootstrap paired differences within a run.
    Negative differences favor the patch. The CMake wall clock covers Ninja
    startup, compilation and linking. Ninja's individual action times have
    millisecond resolution.
-   Measurements used an AMD Ryzen Threadripper PRO 5975WX under WSL2 Linux
    5.15.167.4, with both arms pinned to logical CPU 24 and its sibling
    reserved. Both compilers use Bazel `-c opt`, the same LLVM revision and the
    same host Clang 22 toolchain. Other development activity on separate cores
    can affect shared resources.
-   The full Carbon toolchain file-test target passed all 1,791 file tests on
    the candidate, including the new test of an earlier imported witness, a
    different interface and a later local impl. The upstream prelude benchmark
    smoke target also passed. A standalone valid program produced byte-identical
    LLVM IR and an invalid one produced byte-identical diagnostics under both
    fastbuild and optimized builds. [Controls](controls) ·
    [Optimized comparison](verify-opt.json) ·
    [Independent multi-file controls](equivalence/README.md)
-   The discovery profiles use the December 3 nightly. Linux perf sampled 32
    separate checks and 32 separate full kernel compilations at 1,999 Hz, with
    3,291 and 4,702 user-mode samples. The inclusive empty-input profile used 42
    checks at 699 Hz with DWARF stacks. Candidate collection accounted for 19.1%
    of its samples including time spent bringing new declarations into the
    compiler. Callgrind counts below use the matched builds at the stated source
    revisions. [Nightly profiles](nightly-samples.json)

## Reproduction

Build both worktrees using the same build configuration. In each worktree, use
the repository's Bazelisk wrapper to build the install tarball and generate a
prelude benchmark launcher. Extract each tarball under a separate prefix. Keep
both worktrees and Bazel output bases available while using those launchers.

```sh
./scripts/run_bazelisk.py build -c opt //toolchain/install:carbon_toolchain_tar
./scripts/run_bazelisk.py run -c opt --script_path=/absolute/path/to/bench-launcher \
  //toolchain/benchmarking:prelude_benchmark
```

From this directory run the following commands with the paths for those builds,
a native Linux scratch file system, and a quiet CPU available to your process.
The harness requires CMake, Ninja, Clang++, Python 3.10 or later and Valgrind
with Callgrind.

```sh
BASE=/path/to/baseline/bin/carbon
TEST=/path/to/candidate/bin/carbon
BASE_BENCH=/path/to/baseline/bench-launcher
TEST_BENCH=/path/to/candidate/bench-launcher
python3 verify.py "$BASE" "$TEST"
python3 measure.py --baseline "$BASE" --candidate "$TEST" \
  --bench-baseline "$BASE_BENCH" --bench-candidate "$TEST_BENCH" \
  --clang /usr/lib/llvm-22/bin/clang++ --scratch /tmp --cpu 24 --output run-1.json
python3 measure.py --baseline "$BASE" --candidate "$TEST" \
  --bench-baseline "$BASE_BENCH" --bench-candidate "$TEST_BENCH" \
  --clang /usr/lib/llvm-22/bin/clang++ --scratch /tmp --cpu 24 \
  --pairs 48 --prelude-pairs 16 --seed 920577 --output run-2.json
python3 summarize.py run-1.json
python3 summarize.py run-2.json
python3 scale.py "$BASE" "$TEST" --cpu 24 --scratch /tmp --output scaling.json
python3 profile_kernel.py "$BASE" "$TEST" --scratch /tmp --output kernel-callgrind.json
```

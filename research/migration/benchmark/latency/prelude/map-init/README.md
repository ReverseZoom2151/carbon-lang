# Avoid clearing unused slots when constructing a Carbon hash table

<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

The optimized baseline cleared 2,320 bytes each time the checker opened a
generic region. Its local map reserves 256 entries, and only the 256 occupancy
bytes need to start at zero. The patch gives `Map` and `Set` user-provided
default constructors so C++ value-initialization skips the redundant clear of
raw slot storage. Their base class continues to initialize the occupancy
metadata. The candidate compiler generates sixteen 16-byte stores in the
region-push function. The baseline Callgrind profile attributed 15.37 million
instructions to the redundant clear over 6,575 pushes while checking a minimal
file. [Compiler patch](compiler.patch) · [Baseline disassembly](baseline-push.s)
· [Candidate disassembly](candidate-push.s)

## Rebuild latency

Both compilers were built with Bazel's optimized configuration from trunk commit
`5902d5048`. The candidate adds commit `9e029f595`. Each session warmed two
independent CMake/Ninja trees, edited the real Mandelbrot kernel 64 times and
balanced the order of the two builds. Both ran pinned to logical CPU 8 on the
same WSL2 host, with matching Core files, benchmark runfiles, C++ compiler, and
tmpfs installation layout. Each edit recompiled the Carbon object and relinked
the application. The table gives paired median changes in milliseconds and
bootstrap 95% intervals.

| Experiment | Rebuild wall time | Carbon compile action | Link action |
|---|---:|---:|---:|
| Each compiler runs its own link | −10.32 [−11.67, −9.55] | −7 [−8, −6] | −3.5 [−4, −3] |
| Same baseline linker in both builds | −4.63 [−5.42, −3.71] | −6 [−7, −5] | +2 [+1, +2] |

With the same linker, the candidate rebuilt faster in 56 of 64 paired trials.
The candidate also ran `carbon version` 1.63 ms faster in a separate startup
comparison. These measurements include startup and are sensitive to binary
layout and machine state. Across the four upstream in-process prelude
benchmarks, paired intervals included zero in both sessions.
[Standard rebuild measurements](session-a.json) ·
[Same-linker measurements](common-link.json) ·
[Same-linker statistics](common-link-summary.json) ·
[Startup control](startup.json)

The empty-file check executed about 3.8% fewer Callgrind instructions. The
optimized kernel compile executed 497.86 million instructions versus 514.07
million at baseline, a 3.15% reduction. Both compilers generated identical
kernel objects within each session and passed both checksum modes. The
independent generic-import fixture produced byte-identical LLVM IR and error
diagnostics. The map and set tests, prelude benchmark test and all 1,790
compiler file tests passed. [Kernel profile](kernel-callgrind.json) ·
[Compiler equivalence](diagnostics-and-ir.json) · [Test output](test.log)

## Reproduction

Apply the patch to trunk commit `5902d5048` or use the local branch
`perf/avoid-zero-initializing-hashtable-slots`. Build both revisions with the
same compiler and Bazel options. Run `bazelisk build -c opt
//toolchain/install:carbon_toolchain_tar
//toolchain/benchmarking:prelude_benchmark` in each worktree. Extract the two
archives into separate directories on the same file system and create a
benchmark launcher for each worktree with `bazelisk run -c opt
--script_path=...`.

Use the shared comparison harness from the parent directory. The recorded
experiment used 64 rebuild pairs and 20 pairs of in-process benchmark runs per
session. Set the paths below to your extracted tools and launchers, and select
an available CPU.

```bash
python3 -B ../measure.py --baseline "$BASELINE" --candidate "$CANDIDATE" \
  --bench-baseline "$BASE_BENCH" --bench-candidate "$CAND_BENCH" \
  --clang "$CLANGXX" --scratch /tmp --cpu 8 --pairs 64 --prelude-pairs 20 \
  --seed 98716 --common-linker "$BASELINE" --output /tmp/map-fixed-link.json
python3 -B ../summarize.py /tmp/map-fixed-link.json
```

The standalone Linux x86-64 archive was produced by the normal install target.
Its extracted compiler matched the SHA-256 of the timed binary and compiled a
program that returned 42. The package record contains the source commit, archive
checksum and binary checksum. [Package verification](package.json)

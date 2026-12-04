# Build latency of the C++ and mixed benchmarks

<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

The original mixed clean build made Ninja wait for the C++ archive before
compiling the independent Carbon kernel. Giving that kernel its own CMake target
saved **69.65 ms per clean build** at the median across 12 matched trials. The
adjusted mixed build still took **22.66 ms longer than C++** in the median
paired comparison. [Two-line CMake change](parallel-kernel.patch) ·
[Measured timelines](timelines.json)

## Elapsed times

All times are milliseconds from starting Ninja until it exits. The first three
measurements are medians. The last column gives the median and observed range of
adjusted minus original mixed time within each trial.

| Phase | C++ | Original mixed | Adjusted mixed | Paired change |
| --- | ---: | ---: | ---: | ---: |
| Clean build | 98.92 | 192.66 | 121.03 | −69.65 [−89.50, −64.48] |
| Edit kernel | 54.48 | 120.98 | 117.48 | −2.05 [−13.16, +5.54] |
| Edit driver header | 98.63 | 190.28 | 122.91 | −67.33 [−85.48, −50.01] |

A second run configured fresh build trees, covered all six orders once, and
repeated the compiler traces and driver relink test. Clean builds saved a median
75.80 ms (36.86%) and header edits saved 76.97 ms. Kernel edits again showed
changes in both directions. [Second run timelines](repeat/timelines.json)

Ninja's original generated rule lists `libbenchmark_driver.a` as an order-only
prerequisite of `mandelbrot.carbon.o`. An explicit target owns the Carbon object
in the adjusted rule. The final executable still depends on both the archive and
the object. On clean builds the original mixed commands occupied a median 190
ms. After the change those commands still consumed a median 190 ms of summed
action duration, but ran in a median 119 ms from the first recorded action's
start to the last one's finish.

| Clean build | Longest dependency path in every trial | Median per-action durations along path |
| --- | --- | --- |
| C++ | Compile shared driver → archive → link | 44.5, 26.5, 25.0 ms |
| Original mixed | Compile shared driver → archive → compile Carbon → link | 46.5, 26.0, 90.5, 27.5 ms |
| Adjusted mixed | Compile Carbon → link | 92.0, 27.0 ms |

The harness records distinct command intervals, merges duplicate absolute and
relative output aliases, and calculates the longest dependency path from the
action durations. It records action overlap, scheduling gaps and total process
wall time separately. The C++ driver and its archive now overlap Carbon
compilation on clean builds and header edits. Kernel-only edits in both mixed
graphs already consisted of just the Carbon compile and final link.

The driver-only dependency check added a visible output line to the C++ source
in a disposable copy. The adjusted rule rebuilt the driver, archive and
executable, and the Carbon object retained its SHA-256. The executable printed
the new line in both callback modes. Restoring the driver passed both CTests and
an immediate build was idle. [Driver relink evidence](driver-relink.json)

## Compiler time

On uninstrumented kernel edits, Ninja spent a median **89.0 ms compiling Carbon
and 27.0 ms linking**, compared with **26.5 ms compiling C++ and 26.0 ms
linking**. The kernel compilation accounts for most of this rebuild gap.

Four separate instrumented pairs captured Carbon's per-unit phase counters and
Clang's nested time-trace events. The Carbon compiler reported 33 units per
invocation. On kernel edits, the sum of the 32 standard Core units' checking
counters had a median of **52.42 ms**. The application unit reported a median
**23.09 ms** across its phases, including **6.22 ms** checking, **9.92 ms**
optimizing and **5.67 ms** generating code. The bundled Clang's kernel trace
gave **14.01 ms** for `ExecuteCompiler`, including **3.94 ms** frontend and
**8.80 ms** backend. The two compiler formats use different timing boundaries.
Process startup, untraced work and linker invocations are included in Ninja's
action durations. These data identify repeated Core checking as a candidate for
further investigation.
[Complete Clang trace events and Carbon per-unit counters](compiler-traces.json.gz)

## Reproduce

Use Linux or WSL with the benchmark's Carbon nightly, bundled Clang, Python
3.10+, CMake, Ninja, GNU patch and `findmnt`. From this directory use two
allowed logical CPUs on different physical cores. The output directory must be
new.

```bash
python3 trace.py --carbon /path/to/bin/carbon --scratch /tmp --cpus 24,26 \
  --output /tmp/mandelbrot-build-traces
python3 summarize.py /tmp/mandelbrot-build-traces
```

The recorded run used the December 3 nightly `+94e8bc6` on x86-64 Ubuntu WSL2.
Both sources and build outputs lived on ext4. The parent and all children were
pinned to CPUs 24 and 26, with two Ninja jobs. CMake configuration and an
initial warm-up build occurred outside timing. Each clean build removed previous
Ninja outputs, logs and dependency data. Kernel and header edits appended a
comment to the relevant source. All six orders of the three variants ran twice.
Separate tracing runs alternated the order of the two original variants. Each
phase was followed by an idle build and both tile and row checksum/count CTests.
The host was shared during measurement. These figures describe this project,
host and toolchain. [Reproduction harness](trace.py) ·
[Summary calculator](summarize.py)

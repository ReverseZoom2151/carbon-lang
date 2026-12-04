# C++ → Carbon migration benchmark

<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

This experiment migrates a Mandelbrot kernel from C++ to Carbon. A shared C++
driver calls either implementation on four fixed images. Both binaries support
one callback per image (4 calls) or one per row (1,478 calls). The driver covers
the same 1,161,264 pixels, in the same order, in both modes.

On the December 3 Carbon nightly, the median paired mixed-minus-C++ difference
was **4.25 ms with tile callbacks** and **4.11 ms with row callbacks**.
Increasing the callback count produced a median **−0.26 ms** change in that gap
across matched trials, with individual changes from **−5.40 to +5.46 ms**. This
run cannot distinguish a small language-specific callback cost from timing
variation. [Raw measurements](results-callbacks.json)

## The workload

The follow-up experiments profiled both original kernels, tested computing two
and four pixels together, and traced the clean and incremental build paths.
[Runtime and build latency results](latency/README.md)

[The C++ kernel](mandelbrot.cpp) and [the Carbon kernel](mandelbrot.carbon) each
implement the recurrence and accept full image dimensions, an iteration cap, and
a half-open range of absolute rows. Both compute coordinates against the full
image and weight each iteration count by its absolute position. Each callback
returns a signed 64-bit subtotal. The [shared C++ driver](suite.cpp) adds the
subtotals and reduces modulo 2³¹ − 1 once per image. All recurrence
intermediates fit signed 32-bit integers for these inputs, and all totals fit
signed 64-bit integers.

The pure C++ entry point passes a pointer to the C++ kernel. The mixed binary
starts in Carbon and uses an inline C++ adapter to pass the Carbon kernel into
the same C++ driver. A callback invokes real Carbon arithmetic for the entire
supplied range. Tile mode passes the full height. Row mode passes successive
single-row ranges. Splitting the work adds indirect calls, subtotal returns and
driver additions, and changes the loop bounds visible per call. The timing
measures their combined effect. [Entry point](main.cpp) ·
[Carbon round-trip example](https://github.com/carbon-language/carbon-lang/blob/94e8bc612fc7263c8b0f17571c154bdca8566ffc/examples/interop/cpp/round_trip.carbon)

## Reproduce the measurements

Use Linux or WSL with Python 3.10+, CMake 3.20+, Ninja and the Carbon toolchain
with bundled Clang/LLD. Point `CARBON` at its `bin/carbon` launcher. These
commands reproduce the settings used for the callback experiment. Change CPU 8
to an allowed Linux CPU on other hosts.

```bash
CARBON="$HOME/carbon-work/nightly-2026.12.03/carbon_toolchain-0.0.0-0.nightly.2026.12.03/bin/carbon"
python3 verify_reference.py --all
python3 benchmark.py --carbon "$CARBON" --build-runs 8 --runtime-runs 32 \
  --jobs 2 --cpu 8 --scratch /tmp --output /tmp/carbon-migration-results.json
python3 report.py /tmp/carbon-migration-results.json
```

The Python reference uses complex arithmetic to independently recompute all four
values in [expected.txt](expected.txt). Each language passes CTest for both
modes. The harness checks the full stdout and actual callback count on each
measured execution. It also checks matching driver archive hashes in every build
pair, exact rebuild actions, and zero commands for each no-op. The raw JSON
includes both binaries’ metadata, complete Ninja commands, source hashes and
trial orders.

To run just the correctness checks for both binaries:

```bash
CXX="$("$CARBON" config --json |
  python3 -c 'import json,sys; print(json.load(sys.stdin)["LLVM_BINDIR"] + "/clang++")')"
cmake -S . -B /tmp/mandelbrot-cpp -G Ninja -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_CXX_COMPILER="$CXX" -DVARIANT=cpp
cmake -S . -B /tmp/mandelbrot-mixed -G Ninja -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_CXX_COMPILER="$CXX" -DVARIANT=mixed -DCARBON_EXECUTABLE="$CARBON"
cmake --build /tmp/mandelbrot-cpp
cmake --build /tmp/mandelbrot-mixed
ctest --test-dir /tmp/mandelbrot-cpp --output-on-failure
ctest --test-dir /tmp/mandelbrot-mixed --output-on-failure
```

## Callback experiment

Each cell gives the median and observed [minimum, maximum] in milliseconds. In
the last column each observation is the mixed time minus C++ time **in the same
trial**. For the row-minus-tile comparison, subtract the tile time from the row
time within each language first, then compare those changes within the same
four-process trial. Ranges describe the recorded observations.
[Regenerate the table](report.py) with `python3 report.py
results-callbacks.json`.

| Metric (ms) | Trials | C++ | Mixed | Paired mixed minus C++ |
| --- | ---: | ---: | ---: | ---: |
| Clean build | 8 | 108.36 [99.79, 124.97] | 221.63 [199.65, 244.56] | 115.25 [75.58, 132.70] |
| Kernel rebuild | 8 | 63.79 [57.48, 69.07] | 135.22 [122.60, 158.44] | 72.50 [53.56, 90.90] |
| Header rebuild | 8 | 106.29 [101.49, 120.93] | 211.43 [195.24, 246.23] | 109.02 [88.47, 125.30] |
| No-op after clean | 8 | 2.49 [2.36, 2.57] | 2.63 [2.34, 3.17] | 0.11 [-0.19, 0.62] |
| No-op after kernel edit | 8 | 2.45 [2.38, 2.66] | 2.59 [2.39, 2.95] | 0.06 [-0.12, 0.58] |
| No-op after header edit | 8 | 2.60 [2.44, 3.24] | 2.63 [2.34, 3.27] | 0.02 [-0.14, 0.36] |
| Tile timed loop | 32 | 89.80 [84.90, 100.59] | 93.95 [89.03, 102.34] | 4.25 [-0.28, 9.06] |
| Row timed loop | 32 | 90.16 [85.24, 101.55] | 94.21 [89.54, 106.15] | 4.11 [-1.57, 7.77] |
| Row minus tile, timed loop | 32 | 0.19 [-4.20, 12.23] | 0.19 [-3.31, 9.00] | -0.26 [-5.40, 5.46] |
| Tile process wall | 32 | 90.94 [85.75, 102.00] | 95.04 [89.81, 103.57] | 4.26 [-0.42, 9.09] |
| Row process wall | 32 | 91.33 [86.01, 102.82] | 95.36 [90.25, 107.47] | 4.08 [-1.51, 7.85] |
| Row minus tile, process wall | 32 | 0.24 [-4.32, 12.56] | 0.19 [-3.38, 9.12] | -0.32 [-5.54, 5.69] |

The unstripped ELF files were 8,296 B (C++) and 19,888 B (mixed). LLVM reported
text/data/bss sizes of 3,321/608/3,737 B and 4,025/608/3,033 B respectively.
Both executables dynamically depend on `libm.so.6` and `libc.so.6`. The file
sizes include entry, driver, runtime, metadata and alignment as applicable.
[Artifact details](results-callbacks.json)

### Timing conditions

Both datasets were recorded December 4, 2026 on Ubuntu 24.04.2 under WSL2 x86-64
on a Threadripper PRO 5975WX. The toolchain was Carbon
`0.0.0-0.nightly.2026.12.03+94e8bc6` with bundled Clang `24.0.0git` and LLD
`24.0.0`, CMake 3.28.3 and Ninja 1.11.1. Both use the same LLVM toolchain suite.
C++ uses `-std=c++17 -O3 -DNDEBUG`. Carbon uses `--optimize=speed`, which
selects LLVM O3 at this revision. Both use the default target CPU and omit LTO.
[Carbon optimization mapping](https://github.com/carbon-language/carbon-lang/blob/94e8bc612fc7263c8b0f17571c154bdca8566ffc/toolchain/driver/compile_options.cpp#L526-L539)

Build trials alternate language order. Each trial cleans the configured Ninja
trees and removes their dependency databases and logs. Ninja uses two jobs.
Timings exclude CMake configuration, file edits, toolchain installation, cold
runtime setup and correctness checks. Preflight warms the toolchain, Carbon
runtime, and OS file caches. The build trees reside under WSL’s ext4 `/tmp`.
Compiler cache launchers are disabled. Frontend, entry and linker-driver paths
differ between the languages.

| Build phase | Pure C++ actions | Mixed actions |
| --- | --- | --- |
| Clean | Compile driver, entry and kernel. Archive driver and link. | Compile driver and Carbon unit. Archive driver and link. |
| Comment-only kernel edit | Recompile C++ kernel and link. | Recompile Carbon kernel and inline adapter, then link. |
| Comment-only edit to driver header | Recompile driver and entry, archive and link. | Recompile driver and Carbon unit, archive and link. |
| No-op after each phase | Zero commands | Zero commands |

The mixed CMake target declares the imported header as a dependency. The Carbon
kernel and its inline adapter share one translation unit.
[CMake integration](CMakeLists.txt) ·
[Carbon CLI design](https://docs.carbon-lang.dev/proposals/p006333-cli-and-separate-compilation.html)

Each runtime trial launches all four language/mode combinations as fresh
processes on Linux CPU 8. A four-order rotation balances execution position and
immediate predecessor within each block. There are 32 observations per
combination, 128 timed processes total. The shared driver uses `CLOCK_MONOTONIC`
around the work loop, including callback dispatch and checksum reduction.
Process wall time also includes launch and output capture. Runtime affinity
leaves the host scheduler and CPU frequency free to vary. Builds can share the
machine with other processes. The one-minute Linux load average went from 0.46
before builds to 0.54 before runtime and 0.77 after runtime. These are
descriptive results for this kernel, toolchain and machine.

## Original tile-only experiment

The original run used seven build pairs and 15 alternating-order runtime pairs.
Its callback returned one reduced 32-bit checksum per tile. The new experiment
returns a 64-bit subtotal and performs the modular reduction in the shared
driver. The measurements were taken at different times under shared host load.
Analyze each dataset independently. The [original JSON](results.json) and
[original measured sources and harness](original-sources.zip) preserve the
earlier evidence. Recompute this table with `python3 report.py results.json`.

| Metric (ms) | Trials | C++ | Mixed | Paired mixed minus C++ |
| --- | ---: | ---: | ---: | ---: |
| Clean build | 7 | 304.27 [300.99, 379.02] | 409.82 [381.61, 441.56] | 80.62 [39.51, 126.78] |
| Kernel rebuild | 7 | 275.69 [225.95, 355.54] | 334.83 [290.04, 400.98] | 59.14 [16.84, 65.26] |
| Header rebuild | 7 | 320.59 [302.95, 364.88] | 442.89 [394.55, 470.99] | 116.02 [73.96, 156.13] |
| No-op after clean | 7 | 2.53 [2.46, 3.09] | 2.60 [2.48, 2.87] | 0.06 [-0.25, 0.36] |
| No-op after kernel edit | 7 | 2.58 [2.50, 2.90] | 2.66 [2.40, 3.00] | -0.10 [-0.17, 0.21] |
| No-op after header edit | 7 | 2.62 [2.47, 2.79] | 2.78 [2.53, 3.22] | 0.01 [-0.14, 0.76] |
| Tile timed loop | 15 | 91.39 [90.68, 95.95] | 99.39 [98.48, 106.92] | 8.10 [4.83, 14.63] |
| Tile process wall | 15 | 92.51 [91.70, 96.94] | 100.48 [99.39, 108.14] | 8.02 [5.04, 14.66] |

The original clean-build medians differ by 105.54 ms. Subtracting the two
measurements **within each of the seven pairs** gives a median of **80.62 ms**.
All seven paired kernel rebuilds also took longer in the mixed build, by
16.84–65.26 ms. The original unstripped ELF files were 7,368 B (C++) and 19,000
B (mixed). [Original raw measurements](results.json)

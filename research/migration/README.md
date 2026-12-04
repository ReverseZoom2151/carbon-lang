# Reducing latency in the Carbon migration benchmark

<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

Research and local checks from December 4, 2026. The runtime target is a
repeatable reduction in time to compute all four Mandelbrot checksums on one
core. Build latency is the time from invoking Ninja until the executable is
ready.

## Compiler and interop follow-ups

-   Appending known constants directly saved a paired median of 2.24 ms on a
    kernel rebuild with the same linker. The optimized compiler produced the
    same kernel object, and the longer in-process check also got faster.
    [Measurements and patch](benchmark/latency/prelude/append/README.md) ·
    [Cross-package checks](benchmark/latency/prelude/equivalence/README.md)
-   Initializing just the hash table occupancy metadata saved a paired median of
    4.63 ms on the same rebuild. Each compiler change was measured separately
    against trunk.
    [Hash table measurements](benchmark/latency/prelude/map-init/README.md)
-   A change to a Carbon library now triggers the affected C++ caller in Ninja
    and GNU Make. The tests cover default arguments, record layout, and paths
    with spaces and a literal `#`.
    [Driver fix](driver/cpp-host-dependencies/README.md) ·
    [GNU Make reproduction](driver/cpp-host-make/README.md)
-   On baseline x86-64, switching off Clang's SLP vectorizer cut two-pixel C++
    kernel time by roughly a quarter. Moving the finishing loop into the Carbon
    caller also changed the generated instructions and timing.
    [Controlled experiments on two x86 targets](benchmark/latency/pixels/codegen/README.md)

## Constant aggregate correctness

The same constant can be copied into a local and passed by value across
separately compiled libraries. Additional controls cover packed constant
alignment. Investigation also found an existing Linux x86-64 error on trunk that
places the second array element at byte 20 and reads it at byte 16 in an
unoptimized build. [Aggregate controls](lowering/pr-8254/README.md) ·
[Array stride reproducer](lowering/array-stride/README.md)

## What the measurements narrow down

The existing paired benchmark found a 4.25 ms runtime gap with four callbacks
and 4.11 ms with 1,478. Changing the callback frequency produced a median change
of −0.26 ms in the gap, with individual changes from −5.40 to +5.46 ms. This
gives little reason to prioritize callback dispatch on this particular workload.
The clean-build gap was 115.25 ms.
[Benchmark and methodology](benchmark/README.md)

I tested the earlier assembly observation in temporary builds. I moved the
checksum's row factor into a signed 64-bit local before the column loop in both
languages and widened the column before multiplying. The rest of the computation
and all four checksums were identical for the tested inputs. Disassembly
confirmed the per-pixel `cdqe` sign-extension instruction disappeared from the
exported Carbon kernel.

| Comparison | Paired median | Observed range |
| --- | ---: | ---: |
| Modified Carbon kernel minus its original | +0.21 ms | −1.96 to +3.47 ms |
| Modified C++ kernel minus its original | −0.02 ms | −1.41 to +1.26 ms |
| Change in the mixed-minus-C++ gap within the same trial | +0.29 ms | −3.11 to +3.45 ms |

Positive times mean slower. Each of 32 trials ran all four executables in
separate processes on logical CPU 8. Four orders balanced position and immediate
predecessor, with the order of those four trials shuffled within each block. All
used the same C++ driver, four callbacks, warmed binaries, and the baseline
optimization flags. This experiment used one build per variant on a shared WSL
host. Removing the instruction produced no measurable improvement in this
session. The source change also affects the arithmetic around the instruction,
so the timings describe the complete change.
[Raw timings, source hashes and tool versions](latency-checksum-width-study.json)

## Follow-up experiments

All three experiments below have now run. CPU profiles identify the scalar
recurrence, four-pixel processing brings the fastest implementations to about 46
ms each, and a tested CMake dependency change saves about 70 ms on the mixed
clean build. [Results, evidence and reproduction](benchmark/latency/README.md)

1.  **Find which instructions account for the runtime.** Sample user-space CPU
    cycles for repeated executions of each original kernel. Measure the share of
    samples in the escape-time recurrence, coordinate division, and checksum
    accumulation. If the recurrence dominates, compare its instruction sequences
    and dependencies. LLVM's `llvm-mca` can model the loop on Zen 3, while
    hardware samples and uninstrumented wall-clock runs test whether the
    predicted bottleneck matters. I verified that this WSL environment can open
    a user-space CPU-cycle counter.
    [AMD hardware profiling](https://docs.amd.com/r/en-US/68658-uProf-getting-started-guide/Generating-and-Viewing-Hardware-Counter-Data)
    ·
    [LLVM machine code analyzer](https://llvm.org/docs/CommandGuide/llvm-mca.html)
2.  **Test several independent pixels at once.** Each Mandelbrot iteration needs
    the previous result for its pixel. Neighboring pixels can advance
    independently. Try interleaving two or four pixels, tracking which pixels
    are still active so each keeps its exact escape count. Clang's optimization
    remarks on our C++ baseline confirmed that the inner recurrence stayed
    scalar. Intel's ISPC Mandelbrot example demonstrates how to map pixels to
    SIMD lanes. Its floating-point results motivate the experiment, while our
    fixed-point results and AMD CPU require their own measurements. Give both
    languages the same transformation, include image widths with a partial final
    group, and verify the independent checksums.
    [Intel ISPC worked example](https://ispc.github.io/example.html) ·
    [LLVM vectorization diagnostics](https://llvm.org/docs/Vectorizers.html#diagnostics)
3.  **Measure the build's critical path.** Read the start and finish times in
    `.ninja_log` to identify which compile or link step delays completion. I
    verified that the installed nightly emits per-unit phase timings with
    `carbon compile --dump-timings` and that the bundled Clang writes a JSON
    trace with `-ftime-trace`. Use these on the benchmark's normal WSL
    file system for a clean build and a single kernel edit. Overlapping build
    steps and nested trace events count only once toward elapsed time.
    [Ninja build log](https://ninja-build.org/manual.html) ·
    [Carbon driver options at the tested revision](https://github.com/carbon-language/carbon-lang/blob/94e8bc612fc7263c8b0f17571c154bdca8566ffc/toolchain/driver/compile_options.cpp)
    · [Clang timing traces](https://clang.llvm.org/docs/UsersManual.html)

For a speedup claim, report the change from each language's own baseline and the
remaining difference between languages. Repeat on independently rebuilt
binaries, additional inputs and a second session. Retain the checked outputs,
raw paired times and both the inner-loop and process-wall measurements.
[LLVM benchmarking guidance](https://llvm.org/docs/Benchmarking.html)

## Recorded environment

Absolute home-directory prefixes in the published traces and JSON metadata use
`/home/benchmark`. Commands, numeric samples and source digests retain their
recorded values. The source archive contains the earlier tile-only benchmark.

The archived compiler output, timing samples, and patches are covered by the
repository license. The measurements were taken from the sources at
[the recorded revision](https://github.com/ReverseZoom2151/carbon-lang/tree/387b8e59d18a3de8dd0cd4d275dfe1e182b72ba4/research/migration).
This preserves the inputs for comparing recorded source and assembly hashes.

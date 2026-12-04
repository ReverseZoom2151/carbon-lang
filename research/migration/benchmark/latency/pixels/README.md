# Computing two or four pixels together

<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

Processing four adjacent Mandelbrot pixels together cut the mixed executable's
elapsed kernel time by **52%** on the four original images. C++ improved by
**48%**. The fastest versions both took about **46 ms**. Two-pixel Carbon beat
two-pixel C++ by about **29%** in both sessions. [Session A](session-a.json) ·
[Session B](session-b.json)

## What changed

The original kernels process one pixel to completion. The grouped kernels
advance all pixels in a group by one iteration while every pixel is inside the
escape radius. When any pixel escapes, each lane finishes independently from its
saved state. A scalar loop handles the last one to three columns. Both
implementations use the same coordinate formula, signed fixed-point divisions,
iteration cap, and position-weighted sum. The loop tests the sign of the bitwise
OR of the signed distances from the escape threshold. A negative result means at
least one pixel has escaped. [C++ template](grouped.cpp.in) ·
[Carbon template](grouped.carbon.in)

The templates substitute group size 2 or 4 and Carbon's corresponding
zero-filled array literal. The one-pixel builds use the original C++ and Carbon
sources. All six executables link the same C++ driver object within a session.
It calls each kernel once per image and records both the time per image and the
total time across an image set. [Driver](driver.cpp) ·
[Build and timing harness](run.py)

## Results

Each cell gives the median kernel time in ms for session A / session B. The
percentage changes below were computed inside each trial.

| Image set | C++ one pixel | Mixed one pixel | C++ two pixels | Mixed two pixels | C++ four pixels | Mixed four pixels |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Original | 88.96 / 88.99 | 96.86 / 96.87 | 96.87 / 96.44 | 68.72 / 68.87 | 46.07 / 46.05 | 46.05 / 46.13 |
| Additional | 28.58 / 28.40 | 30.89 / 30.67 | 31.08 / 30.98 | 22.22 / 21.94 | 15.01 / 14.88 | 14.95 / 14.81 |

| Paired comparison | Original images A / B | Additional images A / B |
| --- | ---: | ---: |
| C++ two pixels versus C++ one pixel | +8.90% / +8.80% | +8.87% / +8.97% |
| Mixed two pixels versus mixed one pixel | −28.99% / −28.91% | −28.03% / −28.20% |
| Mixed two pixels versus C++ two pixels | −29.09% / −28.97% | −28.43% / −28.60% |
| C++ four pixels versus C++ one pixel | −48.19% / −48.15% | −47.39% / −47.54% |
| Mixed four pixels versus mixed one pixel | −52.39% / −52.35% | −51.70% / −51.71% |
| Mixed four pixels versus C++ four pixels | −0.002% / +0.25% | −0.38% / −0.30% |

On the original images the paired four-pixel mixed-minus-C++ median was −0.001
ms in A and +0.115 ms in B. Individual differences ranged from −0.936 to +2.227
ms in A and −0.822 to +3.974 ms in B. On the additional images both sessions had
a slight mixed median advantage, with individual differences in both directions.
The sessions establish a repeatable improvement over each language's scalar
kernel and a lead for two-pixel Carbon. They leave the order of the fastest
implementations unresolved.
[Paired kernel and process-wall report generator](report.py)

Disassembly of the optimized kernels showed packed integer multiplies and adds
in both four-pixel implementations. In the two-pixel recurrence, C++ packed and
shuffled intermediate values in vector registers while Carbon computed them in
scalar registers. A follow-up isolated the two-pixel loop and tested SLP
vectorization on two x86 target levels.
[Code-generation experiment and results](codegen/README.md)

## Inputs and verification

The original group matches the [four published checksums](../../expected.txt).
The additional group uses 481×177 at cap 37, 514×233 at cap 65, and 639×319 at
cap 201. This covers all three possible partial four-pixel groups. Every timed
call validated both the full 64-bit weighted sum and the modular checksum
against an independent Python implementation. Separate builds also reported
every per-pixel iteration count for 27 controls. Each of the six kernels matched
all 2,628 values, including zero and one iteration caps, widths smaller than
four, empty ranges, and nonzero starting rows. The timed executables also passed
the full-sum checks for those controls. [Expected results](expected.json) ·
[Python reference](reference.py)

## Reproduce

Use Ubuntu or WSL with the Carbon December 3, 2026 nightly, bundled Clang, and
Python 3.10+. Run these commands from this directory. Set `CARBON` to the
installed nightly's `bin/carbon` launcher. Select an allowed logical CPU using
`--cpu` if CPU 8 is unavailable.

```bash
python3 -B reference.py
python3 -B run.py --carbon "$CARBON" --cpu 8 --seed 731 --trials 24 --output /tmp/pixels-a.json
python3 -B run.py --carbon "$CARBON" --cpu 8 --seed 20261204 --trials 24 --output /tmp/pixels-b.json
python3 -B report.py /tmp/pixels-a.json /tmp/pixels-b.json
```

Each invocation builds fresh executables in a new directory. Pass `--build-dir`
with a fresh path to retain the generated source, objects, and executables for
inspection. The recorded sessions used separate WSL ext4 directories, CPU 8 of a
Ryzen Threadripper PRO 5975WX, Carbon nightly `+94e8bc6` with
`--optimize=speed`, and bundled Clang 24 with `-std=c++17 -O3 -DNDEBUG`. Each
session warmed all six variants and ran 24 trials for each image set. Groups of
six trials balanced execution position and immediate predecessor. Session B used
a different order seed. Together the sessions measured 576 fresh processes on
one shared host on the same day. Process-wall measurements include process
launch, input and output capture. Raw records include kernel time, time per
image, wall time, orders, outputs expected by the harness, host metadata and
source/binary hashes.

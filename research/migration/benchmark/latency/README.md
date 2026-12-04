# Runtime and build latency after migrating the Mandelbrot kernel

<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

The fastest C++ and mixed implementations each computed the original four images
in about **46 ms** on the tested Threadripper. Processing four neighboring
pixels together roughly halved runtime in both languages. Separately, removing
an unnecessary build dependency saved about **70 ms** on a clean mixed build
with two Ninja jobs. All measurements used Ubuntu under WSL and the December 3,
2026 Carbon nightly.

The [rebuild-scaling study](rebuild-scaling/README.md) measures clean builds,
shared API edits, private implementation edits and idle builds with 1 to 32
consumers.

## What occupies the CPU

Hardware cycle sampling placed 99.05% of C++ samples and 98.92% of mixed samples
in the scalar escape-time recurrence. Both percentages include samples elsewhere
in the process in their denominator. Independent CPU-clock sampling also put
about 99% there. Each pixel repeatedly updates coordinates using the preceding
iteration's result. That dependency made processing several independent pixels
together worth testing.
[CPU profiling method, counts and linked assembly](cpu-profile/README.md)

LLVM's Zen 3 scheduling model gave the continuing scalar iteration identical
predictions in both languages. Each loop executed 24 modeled instructions per
iteration and took 15,997 modeled cycles over 1,000 iterations. The model
repeatedly follows the non-escape path. The sampled executable also encounters
exits and mispredictions. The model therefore leaves the measured scalar runtime
difference unexplained. [Model inputs and output](recurrence-model.json)

```sh
python3 model_recurrence.py --carbon "$CARBON" --mca llvm-mca-22
```

## How fast the executable runs

The optimized versions advance two or four pixels together while all are active,
then finish the surviving pixels individually. All versions compute the same
signed fixed-point recurrence and weighted checksum. The table shows medians of
**within-trial** time differences on the original four images. Negative values
favor the mixed executable. Each session rebuilt all six executables and ran 24
balanced trials on one core.

| Pixels processed together | Mixed minus C++, session A | Mixed minus C++, session B |
| --- | ---: | ---: |
| 1 | +7.85 ms | +7.75 ms |
| 2 | −28.09 ms | −27.83 ms |
| 4 | −0.001 ms | +0.115 ms |

Against their own scalar versions, the four-pixel implementations reduced
runtime by about 52% for mixed and 48% for C++ in both sessions. The mixed
version beat the equivalent two-pixel C++ version, including on three additional
image sizes. At four pixels, the most efficient configuration tested, the lead
on the original workload changed hands between sessions. Both sessions used the
same host and nightly.
[Pixel kernels, independent correctness checks, raw timings and reproduction](pixels/README.md)

## How fast the executable builds

The original mixed CMake rule made the Carbon compile wait for the C++ driver
archive. The object can compile independently. Giving the Carbon object its own
build target allows both compiler processes to run at the same time and still
makes the link wait for its inputs.

| Two-job build | C++ median | Original mixed median | Adjusted mixed median | Paired mixed saving |
| --- | ---: | ---: | ---: | ---: |
| Clean | 98.92 ms | 192.66 ms | 121.03 ms | 69.65 ms |
| Edit the shared header | 98.63 ms | 190.28 ms | 122.91 ms | 67.33 ms |
| Edit only the kernel | 54.48 ms | 120.98 ms | 117.48 ms | 2.05 ms |

Every clean build and header rebuild improved across 12 matched trials. Six more
trials in freshly configured trees reproduced the clean-build saving at 75.80
ms. The kernel-only saving in the first session varied from −5.54 to +13.16 ms.
For those edits, the compile step took a median 89 ms for Carbon and 26.5 ms for
C++. The two link steps took about 27 ms each. A driver-only edit confirmed that
the adjusted graph recompiles and archives the C++ driver and relinks the
executable without recompiling Carbon.
[Build traces and reproduction](build-trace/README.md) ·
[Tested CMake patch](build-trace/parallel-kernel.patch)

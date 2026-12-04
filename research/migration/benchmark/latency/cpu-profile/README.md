# CPU samples in the original Mandelbrot kernels

<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

The escape-time recurrence accounted for about 99% of sampled instruction
addresses in each executable. Independent hardware-cycle and CPU-clock sampling
agreed on this result. The four images, fixed-point arithmetic and
one-callback-per-image mode are those of the
[original benchmark](../../README.md).

| Sampled region | C++ cycles | Mixed cycles | C++ CPU clock | Mixed CPU clock |
| --- | ---: | ---: | ---: | ---: |
| Escape test, fixed-point recurrence, initialization and iteration control | 15,466 (99.05%) | 16,156 (98.92%) | 2,842 (99.02%) | 2,961 (99.06%) |
| Map the current row or column to a coordinate, including integer division | 13 (0.08%) | 28 (0.17%) | 4 (0.14%) | 3 (0.10%) |
| Form row and pixel weights and accumulate checksum | 81 (0.52%) | 86 (0.53%) | 16 (0.56%) | 20 (0.67%) |
| Other callback instructions, including prologue and outer-loop control | 41 (0.26%) | 41 (0.25%) | 5 (0.17%) | 5 (0.17%) |
| Outside the measured callback, including unresolved samples | 14 (0.09%) | 21 (0.13%) | 3 (0.10%) | 0 (0.00%) |
| All process samples | 15,615 | 16,332 | 2,870 | 2,989 |

Each column includes 16 fresh processes. Hardware sampling used a period of
400,009 user-space cycles. Software sampling requested 1,997 user-space
CPU-clock samples per second. No recordings reported lost samples or throttling.
Exact instruction sampling was unavailable on this WSL PMU. A sampling interrupt
can be delivered after the event that triggered it, and elapsed time can include
overlapping work. These shares locate hot code at the region level. In
particular, 0.17% of IPs in coordinate setup does not establish that division
costs 0.17% of runtime.
[Linux perf sampling semantics](https://man7.org/linux/man-pages/man2/perf_event_open.2.html)

In another 16 pairs, `perf stat` counted events across each entire process. The
median mixed-minus-C++ differences were **+17,572,201 user cycles**,
**+1,159,794.5 retired instructions**, **+4 retired branches**, and **+96.5
branch misses**. Branch-miss differences crossed zero (−507 to +553). The paired
median difference on the driver's internal timer was **+3.92 ms**. Its observed
mixed and C++ medians were 93.42 and 89.73 ms. Hardware cycle and instruction
differences were positive in every pair.

Both callback bodies calculate each next fixed-point value from the previous
pixel iteration. They use nearly the same scalar operations, with differences in
registers, operand order, and the escape branch (`ja` in C++ and `jg` in Carbon
on the checked inputs). Both put many sampled IPs on the magnitude comparison
just after the two squares. This supports testing independent pixels together.
Instruction skid and the dependency chain prevent assigning the gap to a single
compare or branch.

## Reproduce

Use the December 3 Carbon nightly, its bundled Clang, GNU binutils, CMake,
Ninja, Python and a Linux `perf` executable with user-space cycle access. Run
from this directory. Choose an allowed logical CPU.

```bash
python3 profile.py --carbon /path/to/bin/carbon --perf /path/to/perf \
  --cpu 12 --pairs 16 --output /tmp/mandelbrot-profile.json
```

The recorded system was Ubuntu 24.04 on x86-64 WSL2, an AMD Ryzen Threadripper
PRO 5975WX, Carbon `0.0.0-0.nightly.2026.12.03+94e8bc6`, Clang 24.0.0git, and
Ubuntu `perf` 6.8.12. Logical CPU 12 had sibling 13, separate from the other
experiments' CPUs. The host was shared and its frequency was free to vary. For
this host, Ubuntu packages `linux-tools-6.8.0-151` and `libtraceevent1` were
extracted into a private temporary directory with `apt-get download` and
`dpkg-deb -x`. The perf process could locate the latter by way of
`LD_LIBRARY_PATH`.

The script copies the original sources into Linux temporary storage, builds both
Release targets through CMake, and runs both CTests per language. It also checks
the four expected checksums and four callbacks on each of the 96 profiled or
counted executions. Each executable gets one warm-up. For every recording mode,
the execution order alternates within pairs. Raw evidence includes per-process
sample and counter totals, per-instruction sample histograms, benchmark source
hashes and both binaries' identities. [Profile data](profile-results.json) ·
[Collector and attribution ranges](profile.py)

The linked entry point passes `_Z14MandelbrotRowsiiiii` for C++ and
`_ZN6Carbon4MainL14MandelbrotRowsEiiiii` for mixed. The second Carbon symbol,
`_CMandelbrotRows.Main`, is a separate body. The collector checks the entry
point, pins the reviewed range map to the SHA-256 of each complete callback's
machine code, and counts every sample, including outside these ranges. A
different toolchain can require a new mapping.

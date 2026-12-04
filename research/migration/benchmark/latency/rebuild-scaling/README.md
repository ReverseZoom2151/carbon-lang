<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

# Rebuild time as the number of consumers grows

This benchmark generates the same small application twice, in Carbon and C++.
Each of its 1, 4, 16 or 32 leaf libraries imports one shared compile-time
constant. The executable calls every leaf and prints their sum. Each language
owns its entrypoint, API declarations, implementations and objects. Both builds
use the bundled Carbon linker. [Generator and measurement harness](study.py)

At 32 leaves and four build jobs, changing the shared API took **627 ms in
Carbon and 194 ms in C++**. A private implementation edit took **109 ms and 58.5
ms** respectively. The private edit's action count stayed constant as the graph
grew. [Four-job session A](parallel-a.json.gz) ·
[Four-job session B](parallel-b.json.gz)

A follow-up batched the affected Carbon implementations and reduced the
32-consumer shared-edit median to 133 ms on a fresh pair of sessions.
[Batching experiment](batching/README.md)

## Measured rebuild times

![With four build jobs, shared API edit times rise as more consumers rebuild. Private implementation edit times stay near 109 ms for Carbon and 58 ms for C++.](rebuild-curve.png)

The table gives median wall time in milliseconds across the two four-job
sessions. Each cell shows **C++ / Carbon**. There are 24 pairs per cell.

| Consumers | Clean build | Shared API edit | Private edit | No-op |
|---:|---:|---:|---:|---:|
| 1 | 62.1 / 110.2 | 58.0 / 110.7 | 57.3 / 111.2 | 1.7 / 1.8 |
| 4 | 84.0 / 181.0 | 57.9 / 112.8 | 58.0 / 108.9 | 1.6 / 1.6 |
| 16 | 145.1 / 404.7 | 118.3 / 336.2 | 58.7 / 110.3 | 1.7 / 1.8 |
| 32 | 220.9 / 690.5 | 194.0 / 627.0 | 58.5 / 109.1 | 2.0 / 1.9 |

For the 32-leaf API edit, the median **within-pair** Carbon excess was 434.5 ms,
with a paired-bootstrap 95% interval of **425.2–446.1 ms**. The two session
medians were 436.5 and 434.1 ms. The corresponding private-edit excess was
**50.7 ms** (49.9–52.4 ms). These intervals describe variation among trials on
this host. The machine was shared and the libraries are deliberately small. The
summary includes quartiles, paired intervals, and each session separately.
[Statistics](summary.json)

With one job, the same 32-leaf API edit took **2,329 ms in Carbon and 685 ms in
C++**. Moving to four jobs reduced median time by factors of 3.72 and 3.53
respectively. With four consumers and four jobs all four leaf compiles fit in
one wave. At 32 consumers Ninja schedules multiple waves, exposing the cost of
replaying the frontend for each additional input.
[Serial control](serial.json.gz)

## What rebuilds

| Change | Sources edited | Actual Ninja outputs |
|---|---|---|
| Clean build | Fresh directory containing the generated project | Every leaf object, entrypoint object, executable |
| Shared API | Change the public bias from 2 to 4 | Every leaf object and the executable |
| Single implementation | Add 1 to leaf zero's return value | Leaf zero's object and the executable |
| No-op | Run Ninja again immediately after the clean build | Zero actions |

Carbon uses an `alias` in the shared API. C++ uses an `inline constexpr int`. In
both versions the first leaf's object changes from `lea 0x2(%rdi),%eax` to `lea
0x4(%rdi),%eax` when the shared bias changes. Changing the API requires every
leaf to rebuild. Changing leaf zero's implementation preserves its public
declaration. The entrypoint imports only the declarations. For 32 leaves the
initial checksum is **143**, the shared API edit adds **64**, and the private
implementation edit adds **1**.

The harness checked the full printed checksum after each of 1,024 timed Ninja
invocations. It read each newly appended Ninja log entry and compared the
SHA-256 of every object and executable with the preceding state. An unexpected
action, a missing action, an unexpected byte change or an incorrect result fails
the trial. The raw traces record 8,064 build actions with each output filename,
start and finish in milliseconds. They retain the full hash sets for the first
trial at each fan-out. [Independent trace and checksum checks](report.py)

## Method

The experiment uses the December 3, 2026 Carbon nightly and its bundled Clang on
one AMD Ryzen Threadripper PRO 5975WX under WSL2. Both frontends target baseline
x86-64 with generic tuning. Carbon uses `--optimize=speed` and Clang uses C++17
and `-O3`. Both versions invoke `carbon link` with the same target. Linux
logical CPUs 56, 58, 60 and 62 cover four physical cores. The serial experiment
uses the same affinity and sets Ninja to one job. Other projects ran on the
shared machine during the study. Each raw record includes compiler and source
hashes, target flags, CPU affinity, load averages and the order of every
comparison.

Carbon leaf compilations name the shared API, leaf API and implementation as
inputs and use `--output-last-input-only` to emit the implementation object. The
entrypoint receives all leaf declarations. This uses the current driver's
multi-input behavior, which the project also uses in its Bazel rules. C++ uses
Clang `-MMD` dependency files with Ninja's built-in GCC depfile support. The
shared constant has no separate object in either language. The Carbon entrypoint
uses `Core.Print` and the C++ entrypoint uses `std::printf`.
[Carbon's rules at the nightly revision](https://github.com/carbon-language/carbon-lang/blob/94e8bc6/bazel/carbon_rules/defs.bzl)

Each timing starts immediately before launching Ninja and ends when Ninja exits.
Project generation, hash verification and running the executable occur outside
that window. Each trial starts from an unbuilt project on the WSL Linux file
system. Kernel and file system caches stay warm after an untimed pass at each
size. The harness balances which language runs first for each phase and which
edit is made first. It randomizes the order of fan-outs between trials. The
four-job configuration has two independent sessions of 12 pairs each. The serial
control has eight pairs per size.

The published traces record the SHA-256 of their measurement script,
`ea84c5857306ac8d10fa950d2a36af0579eb17c78ead0f6f9be17627ce2a50b7`.
The original script is available at its measured revision. The current generator
adds type annotations and follows the repository's formatting conventions.
[Measurement script used for these three sessions](https://github.com/ReverseZoom2151/carbon-lang/blob/60aef970f14d028bf872a5cd89d703072452f860/research/migration/benchmark/latency/rebuild-scaling/study.py)

## Reproduce

Use Linux or WSL with the named nightly, Ninja, and Python 3.11 or newer. Set
`CARBON` to the nightly's `bin/carbon` launcher. Choose four allowed logical
CPUs on distinct physical cores and use the same set in each command. The sample
project command creates a new directory containing two complete Ninja projects.

```bash
python3 study.py --carbon "$CARBON" generate --fanout 4 --directory /tmp/scale-example
ninja -C /tmp/scale-example/carbon -j4
/tmp/scale-example/carbon/app
ninja -C /tmp/scale-example/cpp -j4
/tmp/scale-example/cpp/app
```

Both programs print `17`. The generated `build.ninja` files show the exact
commands and inputs. Print the discovered C++ dependencies with `ninja -C
/tmp/scale-example/cpp -t deps`.

```bash
CPUS=56,58,60,62
python3 -B study.py --carbon "$CARBON" run --jobs 4 --cpus "$CPUS" --pairs 12 --seed 26381 --output /tmp/parallel-a.json.gz
python3 -B study.py --carbon "$CARBON" run --jobs 1 --cpus "$CPUS" --pairs 8 --seed 81137 --output /tmp/serial.json.gz
python3 -B study.py --carbon "$CARBON" run --jobs 4 --cpus "$CPUS" --pairs 12 --seed 49304 --output /tmp/parallel-b.json.gz
python3 -B report.py /tmp/parallel-a.json.gz /tmp/serial.json.gz /tmp/parallel-b.json.gz > /tmp/summary.json
```

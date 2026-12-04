# Batching shared API rebuilds with the stock Carbon driver

<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

On the 32-consumer fixture, a shared API edit took **133 ms** with eight Carbon
implementations per compile, **593 ms** with one per compile, and **168 ms** in
C++. Batching won all 36 paired Carbon comparisons and 35 of 36 comparisons
with C++. One private edit still compiled one implementation and relinked. It
cost an additional **3.4 ms** compared with the original Carbon workflow.
[Session A](session-a.json.gz) · [Session B](session-b.json.gz)

## Rebuild times

Each cell gives the median wall time in milliseconds across the two sessions.
The final column gives the median within-pair change from ordinary Carbon to
batched Carbon, with a 95% paired bootstrap interval.

| Edit | Carbon, one per compile | Carbon, eight per compile | C++ | Paired change (ms) |
| --- | ---: | ---: | ---: | ---: |
| Shared API | 593.2 | 132.7 | 168.4 | −454.1 [−470.7, −443.6] |
| Single implementation | 102.7 | 105.2 | 51.1 | +3.4 [+1.2, +4.2] |
| Clean | 653.7 | 208.3 | 195.7 | −445.1 [−451.2, −437.7] |
| No change | 1.93 | 1.96 | 2.00 | +0.03 [−0.09, +0.16] |

For the shared edit the paired savings were 459.5 ms [439.9, 478.6] in session A
and 451.1 ms [436.1, 472.1] in session B. The median paired advantage over C++
on this edit was 36.4 ms [33.7, 39.3]. The C++ build used one compiler process
per translation unit, the bundled Clang, and the same Carbon linker. This
comparison covers these build configurations on a small synthetic fixture.

A separate six-round screen chose a group size before the two confirmation
sessions. With four build jobs, eight implementations per group put all 32 leaf
implementations into four concurrent driver calls. Larger groups reduced the
number of concurrent calls. [Screening trials](screen.json.gz)

| Maximum implementations per compile | 1 | 2 | 4 | 8 | 16 | 32 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Median shared-edit wall time (ms) | 604.6 | 334.0 | 200.2 | 135.0 | 154.6 | 209.6 |

## What Ninja runs

The generator reuses the [original fixture](../study.py) and its ordinary
entrypoint, compiler flags and link edge. Its size-one configuration emits the
original build graph. Larger group sizes give each set of leaf objects one
multi-output Ninja rule. The rule compares the group's public objects with the
timestamps of the actual source inputs. If one implementation is stale, it runs
`carbon compile --output-last-input-only` for that leaf. If several are stale,
it passes the shared API, their declarations and their implementations to one
`carbon compile`. Each group compiles in its own directory of source symlinks,
and publishes the implementation objects after the driver succeeds. Ninja's
`restat` handles outputs the group leaves untouched.
[Project generator](workflow.py) · [Group rule](compile_group.sh)

After a private edit, Ninja logs the group's eight declared output names. The
driver audit shows one actual compiler call for `leaf000.impl.carbon` and one
link. The trial compares both the content hash and modification time for each
public object and executable. Only `leaf000.o` and the executable changed. After
a shared edit all 32 leaf objects changed. Both versions kept the entrypoint
object. A no-op launched zero build commands. Each timed build's executable
printed the independently expected checksum. [Trial harness](trials.py)

## Where the time and memory went

We collected phase dumps and memory measurements in separate shared-edit runs
outside the wall-time trials. The December 3 nightly checked 32 Core units each
time a compile process started. Groups of eight reduced Core checks from 1,024
to 128. Phase durations below are summed across files and parallel driver
processes in one instrumented rebuild per configuration.
[Audit records](audit.json.gz)

| Shared-edit observation | One per compile | Eight per compile |
| --- | ---: | ---: |
| Compile processes | 32 | 4 |
| Core check phase, summed | 1,637 ms | 194 ms |
| User input check phase, summed | 25 ms | 21 ms |
| User input lower, optimize and codegen phases, summed | 82 ms | 54 ms |
| Public leaf objects supplied to the linker | 32 | 32 |
| Additional unlinked API objects emitted | 0 | 36 (17,568 bytes) |
| Highest single compile process RSS | 81.8 MiB | 89.3 MiB |
| Median sampled peak summed process-tree RSS over five rebuilds | 287.3 MiB | 340.9 MiB |

The stock driver's ordinary multi-input mode emits objects for all explicit
inputs. The candidate kept one shared API object per group and one declaration
object per leaf in staging. Only the implementation objects and the entrypoint
went to the linker. The executables had identical linked `.text` bytes and each
was 35,104 bytes in the audited configurations. The memory probe sampled the
Ninja process and its descendants with a 2 ms sleep between traversals.
Sampling can miss a peak and summing RSS counts shared pages for every process
that maps them. The exact peak RSS of each individual compiler call came from
Linux `wait4`. [Audit harness](audit.py)

For a shared API referring to an undefined name, both builds returned failure at
`settings.carbon:2:14` with the same diagnostic. With Ninja `-k0`, the ordinary
build reported that error 32 times and the grouped build four times. Both
preserved all 34 public outputs on failure. Fixing the API rebuilt the expected
executable and the next invocation did no work. [Raw diagnostics](audit.json.gz)

## Reproduce

Use a Linux file system, Bash, Ninja, GNU objcopy and Python 3.11 or newer. Set
`CARBON` to the December 3, 2026 nightly's `bin/carbon` launcher. The measured
Carbon version was `0.0.0-0.nightly.2026.12.03+94e8bc6`, its bundled Clang
reported `24.0.0git`, and Ninja was 1.11.1. Run the example from this directory.

```bash
python3 -B workflow.py --fanout 32 --size 8 /tmp/carbon-groups
ninja -C /tmp/carbon-groups/carbon -j4
/tmp/carbon-groups/carbon/app
sed -i 's/Bias = 2/Bias = 4/' /tmp/carbon-groups/carbon/settings.carbon
ninja -C /tmp/carbon-groups/carbon -j4
/tmp/carbon-groups/carbon/app
```

The example prints 143, then 207. The matching C++ project is under
`/tmp/carbon-groups/cpp`. Choose four logical CPUs on distinct physical cores
for the timing runs. This shared WSL2 host used cores 28–31 of an AMD Ryzen
Threadripper PRO 5975WX. All descendants inherited the same affinity. Both
languages targeted baseline x86-64 with generic tuning at speed optimization
(Carbon `--optimize=speed`, Clang `-O3`).

```bash
cpus=56,58,60,62
python3 -B trials.py run --arms 1,2,4,8,16,32 --jobs 4 --cpus "$cpus" --rounds 6 --seed 81371 --output /tmp/screen.json.gz
python3 -B trials.py run --arms 1,8,cpp --jobs 4 --cpus "$cpus" --rounds 18 --seed 401731 --output /tmp/session-a.json.gz
python3 -B trials.py run --arms 1,8,cpp --jobs 4 --cpus "$cpus" --rounds 18 --seed 592069 --output /tmp/session-b.json.gz
python3 -B audit.py --size 8 --cpus "$cpus" --output /tmp/audit.json.gz
python3 -B verify.py /tmp
python3 -B trials.py report /tmp/session-a.json.gz /tmp/session-b.json.gz
```

Each session begins with an untimed warm-up, then generates a fresh project for
each arm and round. It balances execution position for each phase and the order
of API and private edits. The wall-time interval runs from starting Ninja to its
exit. Trace checks, hashes, executable runs and project generation occur
outside that interval. Both trials and audit retain the generator or harness
hashes. The raw timing records also contain order, toolchain hashes, CPU
affinity and host load. The [verifier](verify.py) checks the saved records and
computes the paired C++ comparison. Run it without arguments to verify the
published files.

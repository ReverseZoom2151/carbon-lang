<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

# Rebuild batching in a mixed Snappy framed-stream decoder

On four physical cores, compiling Carbon files in pairs reduced a shared API
edit from 360 ms to 275 ms. Pairs finished first against ordinary compilation
in all 24 comparisons across two sessions. The median paired saving was 72 ms
(95% bootstrap interval 61–95 ms). [Session A](session-a.json.gz) ·
[Session B](session-b.json.gz)

## The application

This study implements a new Snappy framed-stream decoder using the pinned Google
Snappy library. It reads a stream on stdin and writes the decoded bytes to
stdout. Six Carbon translation units implement header and identifier parsing,
CRC32C, checksum verification, literal decoding, compressed decoding and stream
dispatch. A C++ adapter provides buffered byte access and I/O. The compressed
handler calls Snappy's public C++ functions directly. The original raw-block
migration has one Carbon translation unit, so there is no batch to form there.
Both raw callers passed their original 15 cases on the nightly used for this
study.
[Framing format](https://github.com/google/snappy/blob/946606459314e55d029c85f9a8c46f8809467f0f/framing_format.txt)
· [Raw decoder control](validation/raw-nightly.json)

The study measures this application and this six-consumer API. The Snappy
archive is prebuilt for all arms. Clean client builds recompile all six
Carbon files and the C++ adapter, then link against that archive. The
previous synthetic study used 32 consumers and different sources.
[Synthetic study](https://github.com/ReverseZoom2151/carbon-lang/blob/04f6b8f4a7de5558e388bc6a4213e4b1a204ba13/research/migration/benchmark/latency/rebuild-scaling/batching/README.md)

## Timing and memory

Values are median Ninja wall times in milliseconds. Each arm ran with the
same source text, optimization flags, linker, archive and four-job limit.
The last column uses within-round comparisons and a 95% paired bootstrap
interval. It can differ from subtracting the separate medians.

| Build | One per compile | Pairs | All six | Paired change for pairs (ms) |
| --- | ---: | ---: | ---: | ---: |
| Shared API edit | 359.53 | 275.27 | 339.93 | −71.84 [−95.15, −61.21] |
| Private compressed handler edit | 263.84 | 269.09 | 259.71 | +5.56 [−4.20, +12.74] |
| Clean client | 374.71 | 278.00 | 323.86 | −74.02 [−97.90, −62.71] |
| No change | 1.55 | 1.52 | 1.52 | −0.05 [−0.16, +0.07] |

The shared edit changed the public malformed-stream status from 2 to 65.
The private edit gave a malformed Snappy block its own status of 7. A
reserved chunk and a truncated compressed block exercise those behaviors.
Every timed build also decoded a stream containing both block types. The
private edit recompiled just the compressed handler and relinked in all three
arms. The shared edit recompiled all six Carbon sources and reused the C++
object. A no-op launched zero Ninja jobs. At each step all three executables
had identical linked machine code. [Trial harness](trials.py)

Three parallel pairs were selected before timing. The second configuration
compiles all six Carbon files in one process. It saves driver startups but
gives Ninja one Carbon job to schedule. The shared-edit benefit for pairs
repeated in both sessions, with median paired savings of 84.75 ms and
65.98 ms. For the private edit, the data support both a small speedup and a
small slowdown.

Median sampled peak summed process-tree RSS on the shared edit was 356.4 MiB
for separate compilation, 316.4 MiB for pairs, and 147.2 MiB for all six.
These are six separate measurements per arm with a 2 ms sleep between tree
walks. Short-lived peaks can be missed and summing RSS counts shared pages
in every process that maps them. [Memory samples](memory.json.gz)

## A mixed edit sequence

A separate paired trace applies four edits to an already built project. It
changes the shared error status, rewrites the CRC inner loop without a
branch, reserves a small initial buffer in the C++ adapter, and gives
malformed compressed blocks a dedicated status. It also runs one no-op build
after each edit. All 12 traces were faster with pairs. The median total was
952.6 ms for separate compilation and 874.2 ms for pairs, with a median
paired saving of 81.2 ms (95% interval 69.1–106.9 ms). Every executable had
the same linked machine code across arms after each edit. This is a declared
four-edit workload. Repositories with different edit frequencies may see
different total savings. [Trace script](edit_mix.py) ·
[Per-edit timings and touched objects](edit-mix.json.gz)

## Build graph and checks

Ordinary compilation uses six independent Ninja rules with
`--output-last-input-only`. A group rule puts its members' sources and the
shared API in a private staging directory. It submits only stale members to
the stock driver. For a single stale member it uses the one-output mode. For
multiple stale members the driver emits an additional unlinked API object per
active group. The public object order and linker command stay the same. The
C++ compiler provides its own depfile, while the Carbon rules track their
local and imported Snappy headers. [Ninja generator](build.py) ·
[Group rule](group.sh)

All three executables decoded 5,988,326 bytes per configuration across mixed
compressed and literal corpus streams, including eleven upstream data files.
Additional controls check 65,536-byte blocks, repeated identifiers, forward
compatible chunks, truncated input, invalid checksums, and oversized blocks.
Eleven streams produced independently using Cramjam 2.11.0 yielded another
1,052,811 expected bytes per configuration. [Corpus checks](checks.py) ·
[Corpus hashes](corpus-results.json) ·
[Rust encoder checks](validation/check_decoder.py) ·
[Independent hashes](validation/independent-decoder.json)

## Reproduce

Use Linux x86-64, Python 3.11 or later, Bash, Ninja, GNU objcopy and the
December 3, 2026 Carbon nightly (`94e8bc6`). Set `CARBON` to an absolute
path ending in the installation's `bin/carbon` launcher. The commands below
start in this directory.

```bash
git clone https://github.com/google/snappy.git /tmp/snappy-src
git -C /tmp/snappy-src checkout --detach 946606459314e55d029c85f9a8c46f8809467f0f
python3 ../run.py --carbon "$CARBON" --snappy-src /tmp/snappy-src \
  --build-dir /tmp/snappy-demo --results /tmp/raw.json
args=(--carbon "$CARBON" --snappy-src /tmp/snappy-src --snappy-lib /tmp/snappy-demo/lib)
python3 -B build.py "${args[@]}" --size 2 /tmp/paired-decoder
ninja -C /tmp/paired-decoder -j4
python3 -B checks.py --corpus /tmp/snappy-src/testdata \
  --encoder /tmp/snappy-demo/reference_encoder /tmp/paired-decoder/app
cpus=56,58,60,62
python3 -B trials.py trials "${args[@]}" --cpus "$cpus" --rounds 12 --seed 72109 --output /tmp/session-a.json.gz
python3 -B trials.py trials "${args[@]}" --cpus "$cpus" --rounds 12 --seed 180947 --output /tmp/session-b.json.gz
python3 -B trials.py memory "${args[@]}" --cpus "$cpus" --rounds 6 --seed 66109 --output /tmp/memory.json.gz
python3 -B trials.py report /tmp/session-{a,b}.json.gz
python3 -B edit_mix.py "${args[@]}" --cpus "$cpus" --rounds 12 --seed 301907 --output /tmp/edit-mix.json.gz
```

Choose four physical cores available on your machine. The recorded sessions
ran on WSL2 ext4 on an AMD Threadripper Pro 5975WX with warm toolchain and
file system caches. Another compiler build used other physical cores on the
same host. Each session includes an untimed warm-up, followed by 12 rounds
using fresh build trees, balanced arm order and balanced ordering of the two
edits. Code and data checks run outside the measured Ninja interval.

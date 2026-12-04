<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

# Calling Snappy from Carbon

The Carbon executable reads a raw Snappy block on standard input and writes its
decompressed bytes on standard output. It imports the upstream Snappy header and
calls the buffer overloads of `snappy::GetUncompressedLength` and
`snappy::RawUncompress` directly. The reference C++ caller links the same
library archive. Both callers use a small C++ helper for binary I/O and buffer
ownership. Each caller chooses the Snappy functions, checks their results and
requests output storage. [Carbon caller](decode.carbon) ·
[C++ caller](baseline.cpp)

## Run the comparison

Use Linux or WSL with Git, CMake, Ninja, GNU binutils, Python 3 and a Carbon
installation containing the bundled Clang drivers. Set `CARBON` to an absolute
path to its `bin/carbon` executable. Run these commands from this directory.

```bash
git clone https://github.com/google/snappy.git /tmp/snappy-src
git -C /tmp/snappy-src checkout --detach 946606459314e55d029c85f9a8c46f8809467f0f
python3 run.py --carbon "$CARBON" --snappy-src /tmp/snappy-src \
  --build-dir /tmp/snappy-demo --results /tmp/decoder-results.json
```

The script builds Snappy with the compiler from the Carbon installation and
builds the two decoders. A reference encoder uses Snappy's C API to compress an
empty payload, text, all 256 byte values and 11 files from Snappy's corpus. A
fixed block also exercises a known back-reference. Each decoder's output is
compared with the original payload in all 15 cases. The saved results were
produced with the Carbon compiler at `dab8b9d3e`.
[Verification results](decoder-results.json) ·
[Pinned Snappy header](https://github.com/google/snappy/blob/946606459314e55d029c85f9a8c46f8809467f0f/snappy.h)

## Assess a public header

`assess.py` reads a Clang compilation database entry for the selected source
file. It applies the entry's include paths, macro definitions and supported C++
flags to an isolated translation unit, and asks the Carbon installation's Clang
for the declarations in the selected public header and top-level namespace.
Each report row records the declaration's line, column, signature and symbol
when available. Pointer and reference lifetimes remain unknown.

```bash
python3 assess.py --carbon "$CARBON" \
  --database /tmp/snappy-demo/lib/compile_commands.json \
  --source /tmp/snappy-src/snappy.cc --header /tmp/snappy-src/snappy.h \
  --namespace snappy --library /tmp/snappy-demo/lib/libsnappy.a \
  --reference-object /tmp/snappy-demo/decode.o \
  --reference-object /tmp/snappy-demo/baseline.o \
  --output /tmp/snappy-assessment.json
```

The prototype generates a separate Carbon caller for each eligible free
function with scalar or primitive-pointer parameters and result. For a
`linked` result, the object must reference the intended C++ overload's symbol
and the executable must link with section garbage collection disabled. The
generated functions are compile-and-link probes. The decoder above supplies
runtime evidence for its two calls.

On the pinned header, five of 37 declarations linked. They are the buffer
overloads of `RawCompress`, `RawUncompress` and `GetUncompressedLength`, plus
`MaxCompressedLength` and `IsValidCompressedBuffer`. Removing the archive
from the command produced five link failures. Both hand-written decoder
objects independently referenced the same two mangled symbols as their
generated probes. [Full declaration report](snappy-assessment.json)

The other 32 declarations are marked `unassessed`. This includes public member
functions and APIs taking C++ class types such as `std::string`. The current
probe targets native Linux C++ builds with one direct compiler command per
selected source. Unsupported command-line options are reported. Generated
files and objects live in a temporary directory.

# Compiler behavior across a shared import

<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

The six-file program exercises a generic function used through two libraries,
two specializations of an imported interface, interfaces with the same name in
different packages, and an implementation declared later in the caller's file.
The optimized executable returns 42 after checking the selected implementations.
Two invalid variants test diagnostics for a bad function argument and a missing
interface implementation.

The verifier compares each compiler pair's complete lowered LLVM IR and
diagnostic output byte for byte. It builds and runs the valid input separately
with each compiler.

| Upstream baseline | Candidate | Run |
|---|---|---|
| `5902d5048` fastbuild | `bf36df71e` imported implementation scans | [Fastbuild results](fastbuild-result.json) |
| `5902d5048` optimized | `bf36df71e` imported implementation scans | [Optimized results](optimized-result.json) |
| `5902d5048` optimized | `9bfd3ed2f` direct constant append | [Optimized append results](append-result.json) |

Each comparison produced the same 4,725 bytes of LLVM IR and the same two
diagnostics. Run the verifier on Linux or WSL with the two compilers under
comparison.

```bash
python3 -B verify.py /path/to/baseline/bin/carbon /path/to/candidate/bin/carbon
```

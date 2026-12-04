# Array stride changes between lowering and native code generation

<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

On Linux x86-64, unmodified Carbon trunk
`5902d5048fef54750d5c135dcfaab3caae673c3d` miscompiles a two-element constant
array of structs containing an `i64` followed by an `i32`. The program checks
all four initialized fields. It expects exit 0 and returns 1 at
`--optimize=none`. At `--optimize=speed` this particular control returns 0. The
pointer-and-i32 control checks two distinct pointers and both tags, and returns
0. [Carbon repro](repro.carbon) · [Control](pointer-control.carbon) ·
[Native exit statuses](trunk-exits.json)

During lowering the LLVM module lacks a target data layout. LLVM therefore
treats `{ i64, i32 }` as a 12-byte type. Carbon selects a 16-byte stride in
`BuildTypeForInst(ArrayType)` and adds four padding bytes. Its IR uses byte
offsets 16 and 24 for the second wide and narrow fields and copies 32 bytes
total. [Trunk IR](trunk.ll)

`CodeGen::EmitCode` sets the target machine's layout later. Under the Linux
x86-64 target layout LLVM gives that inner type 16 bytes, so the four extra
bytes produce a 20-byte element stride. The ELF constant contains the second
`i64` at offset 20 and the second `i32` at offset 28. Running the same LLVM
element type through InstCombine gives a 16-byte stride with the default layout
and 20 bytes with the target layout. [Object bytes](object-bytes.txt) ·
[Probe](layout-probe.ll) · [Default layout evaluation](default-layout.ll) ·
[Target layout evaluation](x86_64-layout.ll)

The same repro also reveals a distinct required alignment for the constant
global. Giving that global 8-byte alignment satisfies the memcpy source
alignment. It does not change the stored element offsets. The stride mismatch is
a separate follow-up from the constant aggregate object/value changes in #8252
and #8254.

Relevant source locations are `toolchain/lower/type.cpp` in the array overload
of `BuildTypeForInst` and `toolchain/codegen/codegen.cpp` in
`CodeGen::EmitCode`. The lower-only IR dump omits a target datalayout, and the
Linux x86-64 target datalayout specifies `i64:64`.

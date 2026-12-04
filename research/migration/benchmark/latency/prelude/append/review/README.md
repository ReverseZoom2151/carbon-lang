# Appending at the end of the constant store

<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

Commit `586ed2b26` appends the known constant only when the instruction index
equals the current size. Sparse writes resize directly through the requested
slot. The baseline was Carbon trunk `5902d5048`.
[Compiler change](https://github.com/carbon-language/carbon-lang/pull/8259) ·
[Initial experiment](../README.md)

When checking `fn F() {}` with Core, Callgrind counted 102,494 constant-store
resize calls on trunk and 7,360 on the revised compiler. The checks executed
407,610,174 and 403,389,031 guest instructions respectively.
[Counts](reviewed-resizes.json)

Each timing session used 64 paired, order-balanced edits of the Mandelbrot
kernel on logical CPU 24 of the same Linux x86-64 machine. Both arms used the
same linker. Each arm checked the executable's tile and row checksums, and each
pair of compiler builds produced byte-identical kernel objects within its
session.

| Installation | Median paired rebuild improvement | Bootstrap 95% interval |
| --- | ---: | ---: |
| Separate installation trees, first run | 11.80 ms | 10.77 to 13.36 ms |
| Separate installation trees, repeat | 11.91 ms | 11.22 to 12.81 ms |
| Shared support files | 7.23 ms | 6.81 to 7.79 ms |

For the third session both installation trees were cloned from the same baseline
install on tmpfs with hard-linked regular files and identical symlinks. The
candidate tree substituted just the Carbon compiler executable. The smaller
effect in that session shows that the wall-time estimate depends on the
installation and run conditions. Both earlier sessions used the development
installs associated with each build. The published raw records omit the machine
name.

[First session](reviewed-fixed-link.json) ·
[First summary](reviewed-summary.json) · [Repeat](reviewed-repeat.json) ·
[Repeat summary](repeat-summary.json) · [Shared support files](shared-data.json)
· [Shared summary](shared-summary.json) ·
[Measurement harness](../../measure.py)

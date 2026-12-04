// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Library;
fn Early() -> i32 { return Library.First.(Library.Value.Get)(); }
class Missing {}
fn Late() -> i32 { return Missing.(Library.Value.Get)(); }

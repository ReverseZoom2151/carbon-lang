// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

library "lib";
class Element { var n: i32; }
fn Take(t: (Element, i32)) -> i32 { return t.0.n + t.1; }
fn TakeRecord(s: {.item: Element, .n: i32}) -> i32 { return s.item.n + s.n; }

// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

class Item { var n: i32; }
fn Take(t: (Item, i32)) -> i32 { return t.0.n + t.1; }
fn Run() -> i32 {
  if (Take(({.n = 19} as Item, 23)) != 42) { return 1; }
  return 0;
}

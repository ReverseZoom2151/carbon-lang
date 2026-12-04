// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

var First: i32 = 17;
var Second: i32 = 23;
fn Run() -> i32 {
  var t: array({.ptr: i32*, .n: i32}, 2) =
      ({.ptr = &First, .n = 3}, {.ptr = &Second, .n = 7});
  if (*t[0].ptr != 17 or t[0].n != 3 or *t[1].ptr != 23 or t[1].n != 7) { return 1; }
  return 0;
}

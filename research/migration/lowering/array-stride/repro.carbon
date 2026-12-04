// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

fn Run() -> i32 {
  var t: array({.wide: i64, .short: i32}, 2) =
      ({.wide = 3, .short = 5}, {.wide = 7, .short = 11});
  if (t[0].wide != 3 or t[0].short != 5 or t[1].wide != 7 or t[1].short != 11) { return 1; }
  return 0;
}

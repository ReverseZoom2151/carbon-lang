// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

fn Sum(p: (i32, i32)) -> i32 { return p.0 + p.1; }
fn Run() -> i32 {
  var a: (i32, i32) = (2, 7);
  if (Sum((2, 7)) != a.0 + a.1) { return 1; }
  let first: i32 = Sum((13, 19));
  var b: (i32, i32) = (13, 19);
  if (first != b.0 + b.1) { return 2; }
  return 0;
}

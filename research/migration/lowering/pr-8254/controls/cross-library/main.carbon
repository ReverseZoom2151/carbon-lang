// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import library "lib";
fn Read[T: Core.Copy](unused x: T) -> i32 {
  var item: (Element, i32) = ({.n = 19} as Element, 23);
  var record: {.item: Element, .n: i32} = {.item = {.n = 5} as Element, .n = 37};
  if (item.0.n != 19 or item.1 != 23 or record.item.n != 5 or record.n != 37) {
    return 1;
  }
  if (Take(({.n = 19} as Element, 23)) != 42) { return 2; }
  if (TakeRecord({.item = {.n = 5} as Element, .n = 37}) != 42) { return 3; }
  return 0;
}
fn Run() -> i32 { return Read(false) + Read(0 as i32); }

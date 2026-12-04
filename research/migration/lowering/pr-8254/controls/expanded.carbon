// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

var First: i32 = 17;
var Second: i32 = 23;
class Item { var n: i32; }
class Box(T: type) { var payload: T; }

let shared: (Item, i32) = ({.n = 31} as Item, 11);
let one: (Item,) = ({.n = 37} as Item,);

fn Read(t: (Item, i32)) -> i32 { return t.0.n + t.1; }
fn ReadSingle(t: (Item,)) -> i32 { return t.0.n; }
fn ReadArray(t: array(Item, 2)) -> i32 { return t[0].n + t[1].n; }

fn Run() -> i32 {
  if (Read(shared) != 42 or ReadSingle(one) != 37) { return 1; }
  let x: i32 = Read(({.n = 3} as Item, 5));
  var a: (Item, i32) = ({.n = 3} as Item, 5);
  if (x != a.0.n + a.1) { return 2; }
  var b: (Item, i32) = ({.n = 7} as Item, 9);
  let y: i32 = Read(({.n = 7} as Item, 9));
  if (y != b.0.n + b.1) { return 3; }
  var arr: array(Item, 2) = ({.n = 11} as Item, {.n = 23} as Item);
  if (arr[0].n != 11 or arr[1].n != 23) { return 4; }
  if (ReadArray(({.n = 17} as Item, {.n = 19} as Item)) != 36) { return 5; }
  var packed: array({.ptr: i32*, .short: i32}, 2) =
      ({.ptr = &First, .short = 5}, {.ptr = &Second, .short = 11});
  if (*packed[1].ptr != 23 or packed[1].short != 11) { return 6; }
  var gen: (Box(i32), i32) = ({.payload = 39} as Box(i32), 3);
  if (gen.0.payload + gen.1 != 42) { return 7; }
  var single: (Item,) = ({.n = 29} as Item,);
  if (single.0.n != 29) { return 8; }
  return 0;
}

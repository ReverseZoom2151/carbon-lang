// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

class Item {
  var n: i32;
}

fn TakeTuple(t: (Item, i32)) -> i32 {
  return t.0.n * 10 + t.1;
}

fn TakeStruct(s: {.item: Item, .marker: i32}) -> i32 {
  return s.item.n * 10 + s.marker;
}

fn TakeOneTuple(t: (Item,)) -> i32 {
  return t.0.n;
}

fn TakeOneStruct(s: {.item: Item}) -> i32 {
  return s.item.n;
}

fn TakeNested(t: ((Item, i32), {.item: Item, .marker: i32})) -> i32 {
  return t.0.0.n * 1000 + t.0.1 * 100 + t.1.item.n * 10 + t.1.marker;
}

fn Run() -> i32 {
  var stored: (Item, i32) = ({.n = 3} as Item, 7);
  if (stored.0.n != 3 or stored.1 != 7) {
    return 1;
  }
  if (TakeTuple(({.n = 3} as Item, 7)) != 37) {
    return 2;
  }
  if (TakeStruct({.item = {.n = 4} as Item, .marker = 9}) != 49) {
    return 3;
  }
  if (TakeOneTuple(({.n = 5} as Item,)) != 5) {
    return 4;
  }
  if (TakeOneStruct({.item = {.n = 6} as Item}) != 6) {
    return 5;
  }
  if (TakeNested((({.n = 1} as Item, 2),
                  {.item = {.n = 3} as Item, .marker = 4})) != 1234) {
    return 6;
  }
  return 0;
}

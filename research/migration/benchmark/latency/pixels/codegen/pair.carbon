// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Cpp library "pair_driver.hpp";

fn FinishPixel(x: i32, y: i32, cap: i32, var zx: i32, var zy: i32,
               var count: i32) -> i32 {
  let scale: i32 = 4096;
  while (count < cap and zx * zx + zy * zy <= 4 * scale * scale) {
    let next_x: i32 = (zx * zx - zy * zy) / scale + x;
    let next_y: i32 = (2 * zx * zy) / scale + y;
    zx = next_x;
    zy = next_y;
    count += 1;
  }
  return count;
}

fn PairCount(x0: i32, x1: i32, y: i32, cap: i32) -> i32 {
  let x: array(i32, 2) = (x0, x1);
  var zx: array(i32, 2) = (0, 0);
  var zy: array(i32, 2) = (0, 0);
  var count: i32 = 0;
  while (count < cap) {
    var xx: array(i32, 2) = (0, 0);
    var yy: array(i32, 2) = (0, 0);
    var headroom: i32 = 0;
    var i: i32 = 0;
    while (i < 2) {
      xx[i] = zx[i] * zx[i];
      yy[i] = zy[i] * zy[i];
      headroom |= 4 * 4096 * 4096 - (xx[i] + yy[i]);
      i += 1;
    }
    if (headroom < 0) { break; }
    i = 0;
    while (i < 2) {
      let next_y: i32 = (2 * zx[i] * zy[i]) / 4096 + y;
      zx[i] = (xx[i] - yy[i]) / 4096 + x[i];
      zy[i] = next_y;
      i += 1;
    }
    count += 1;
  }
  var total: i32 = 0;
  var i: i32 = 0;
  while (i < 2) {
    total += (i + 1) * FinishPixel(x[i], y, cap, zx[i], zy[i], count);
    i += 1;
  }
  return total;
}

inline Cpp '''
int RunCarbonPairs() { return RunPairs(&Carbon::PairCount); }
''';

fn Run() -> i32 { return Cpp.RunCarbonPairs(); }

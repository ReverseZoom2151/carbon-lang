// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

namespace {
constexpr int Scale = 4096;
constexpr int Limit = 4 * Scale * Scale;

auto FinishPixel(int x, int y, int cap, int zx, int zy, int count) -> int {
  while (count < cap && zx * zx + zy * zy <= Limit) {
    const int next_x = (zx * zx - zy * zy) / Scale + x;
    const int next_y = (2 * zx * zy) / Scale + y;
    zx = next_x;
    zy = next_y;
    ++count;
  }
  return count;
}
}  // namespace

auto PairCount(int x0, int x1, int y, int cap) -> int {
  const int x[2] = {x0, x1};
  int zx[2]{};
  int zy[2]{};
  int count = 0;
  while (count < cap) {
    int xx[2];
    int yy[2];
    int headroom = 0;
    for (int i = 0; i < 2; ++i) {
      xx[i] = zx[i] * zx[i];
      yy[i] = zy[i] * zy[i];
      headroom |= 4 * 4096 * 4096 - (xx[i] + yy[i]);
    }
    if (headroom < 0) {
      break;
    }
    for (int i = 0; i < 2; ++i) {
      const int next_y = (2 * zx[i] * zy[i]) / 4096 + y;
      zx[i] = (xx[i] - yy[i]) / 4096 + x[i];
      zy[i] = next_y;
    }
    ++count;
  }
  int total = 0;
  for (int i = 0; i < 2; ++i) {
    const int n = FinishPixel(x[i], y, cap, zx[i], zy[i], count);
    total += (i + 1) * n;
  }
  return total;
}

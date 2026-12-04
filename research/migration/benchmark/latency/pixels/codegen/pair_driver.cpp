// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

#include "pair_driver.hpp"

#include <chrono>
#include <cinttypes>
#include <cstdio>
#include <vector>

auto RunPairs(PairKernel kernel) -> int {
  struct Pair {
    int x0;
    int x1;
    int y;
    int cap;
  };
  std::vector<Pair> cases;
  Pair p;
  int repeats;
  if (std::scanf("%d", &repeats) != 1 || repeats < 1) {
    return 2;
  }
  int fields;
  while ((fields = std::scanf("%d%d%d%d", &p.x0, &p.x1, &p.y, &p.cap)) == 4) {
    cases.push_back(p);
  }
  if (fields != EOF || cases.empty()) {
    return 2;
  }
  for (auto v : cases) {
    std::printf("%d\n", kernel(v.x0, v.x1, v.y, v.cap));
  }
  std::int64_t sum = 0;
  auto start = std::chrono::steady_clock::now();
  for (int i = 0; i < repeats; ++i) {
    for (auto v : cases) {
      sum += kernel(v.x0, v.x1, v.y, v.cap);
    }
  }
  auto elapsed = std::chrono::steady_clock::now() - start;
  auto ns = std::chrono::duration_cast<std::chrono::nanoseconds>(elapsed);
  std::printf("%" PRId64 " %" PRId64 "\n", sum,
              static_cast<std::int64_t>(ns.count()));
  return 0;
}

// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

#include "io.h"

#include <array>
#include <cstdio>
#include <memory>
#include <new>
#include <vector>

namespace snappy_demo {
namespace {
std::vector<char> input;
std::unique_ptr<char[]> output;
}  // namespace

auto ReadInput() -> bool {
  std::array<char, 8192> chunk;
  while (auto count = std::fread(chunk.data(), 1, chunk.size(), stdin)) {
    input.insert(input.end(), chunk.data(), chunk.data() + count);
  }
  return std::ferror(stdin) == 0;
}

auto InputData() -> const char* { return input.empty() ? "" : input.data(); }
auto InputSize() -> Size { return input.size(); }

auto AllocateOutput(Size size) -> bool {
  output.reset(new (std::nothrow) char[size == 0 ? 1 : size]);
  return output != nullptr;
}

auto OutputData() -> char* { return output.get(); }
auto WriteOutput(Size size) -> bool {
  return std::fwrite(output.get(), 1, size, stdout) == size &&
         std::fflush(stdout) == 0;
}
}  // namespace snappy_demo

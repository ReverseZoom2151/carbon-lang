// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

#include "io.h"
#include "snappy-c.h"

auto main() -> int {
  if (!snappy_demo::ReadInput()) {
    return 1;
  }
  auto length = snappy_max_compressed_length(snappy_demo::InputSize());
  if (!snappy_demo::AllocateOutput(length)) {
    return 2;
  }
  if (snappy_compress(snappy_demo::InputData(), snappy_demo::InputSize(),
                      snappy_demo::OutputData(), &length) != SNAPPY_OK) {
    return 3;
  }
  return snappy_demo::WriteOutput(length) ? 0 : 4;
}

// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

#include "io.h"
#include "snappy.h"

auto main() -> int {
  if (!snappy_demo::ReadInput()) {
    return 1;
  }
  const char* input = snappy_demo::InputData();
  auto size = snappy_demo::InputSize();
  snappy_demo::Size length = 0;
  if (!snappy::GetUncompressedLength(input, size, &length) ||
      !snappy_demo::AllocateOutput(length)) {
    return 2;
  }
  if (!snappy::RawUncompress(input, size, snappy_demo::OutputData())) {
    return 3;
  }
  return snappy_demo::WriteOutput(length) ? 0 : 4;
}

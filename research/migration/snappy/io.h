// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

#ifndef CARBON_RESEARCH_MIGRATION_SNAPPY_IO_H_
#define CARBON_RESEARCH_MIGRATION_SNAPPY_IO_H_

#include <cstddef>

namespace snappy_demo {
using Size = std::size_t;
using InputBytes = const char*;

auto ReadInput() -> bool;
auto InputData() -> const char*;
auto InputSize() -> Size;
auto AllocateOutput(Size size) -> bool;
auto OutputData() -> char*;
auto WriteOutput(Size size) -> bool;
}  // namespace snappy_demo

#endif  // CARBON_RESEARCH_MIGRATION_SNAPPY_IO_H_

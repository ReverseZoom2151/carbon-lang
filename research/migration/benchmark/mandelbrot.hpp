// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

#pragma once

#include <cstdint>

auto MandelbrotRows(int width, int height, int cap, int first_row, int end_row)
    -> std::int64_t;

// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

#include "mandelbrot.hpp"
#include "suite.hpp"

auto main() -> int { return RunSuite(&MandelbrotRows); }

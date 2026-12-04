// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

impl package Frame;
import Cpp library "frame_io.h";

fn Literal(size: i32) -> i32 {
  if (size < 4 or size - 4 > MaxBlock) { return DataError; }
  Cpp.frame_io.SelectLiteral();
  return VerifyAndWrite(size - 4);
}

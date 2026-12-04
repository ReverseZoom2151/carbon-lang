// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

impl package Frame;
import Cpp library "frame_io.h";

fn VerifyAndWrite(size: i32) -> i32 {
  let expected: u32 = Cpp.frame_io.ChunkByte(0) |
      (Cpp.frame_io.ChunkByte(1) << 8) | (Cpp.frame_io.ChunkByte(2) << 16) |
      (Cpp.frame_io.ChunkByte(3) << 24);
  if (MaskedCrc(size) != expected) { return DataError; }
  if (not Cpp.frame_io.Write(size)) { return 1; }
  return 0;
}

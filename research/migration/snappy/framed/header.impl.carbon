// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

impl package Frame;
import Cpp library "frame_io.h";

fn Length() -> i32 {
  let lo: i32 = Cpp.frame_io.NextByte();
  let mid: i32 = Cpp.frame_io.NextByte();
  let hi: i32 = Cpp.frame_io.NextByte();
  if (lo < 0 or mid < 0 or hi < 0) { return -1; }
  return lo + mid * 256 + hi * 65536;
}

fn IsStreamId(size: i32) -> bool {
  // The format specifies the six ASCII bytes "sNaPpY".
  return size == 6 and Cpp.frame_io.ChunkByte(0) == 115 and
      Cpp.frame_io.ChunkByte(1) == 78 and Cpp.frame_io.ChunkByte(2) == 97 and
      Cpp.frame_io.ChunkByte(3) == 80 and Cpp.frame_io.ChunkByte(4) == 112 and
      Cpp.frame_io.ChunkByte(5) == 89;
}

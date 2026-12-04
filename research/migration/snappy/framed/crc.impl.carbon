// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

impl package Frame;
import Cpp library "frame_io.h";

fn MaskedCrc(size: i32) -> u32 {
  var crc: u32 = 0xFFFFFFFF;
  var i: i32 = 0;
  while (i < size) {
    crc ^= Cpp.frame_io.OutputByte(i);
    var bit: i32 = 0;
    while (bit < 8) {
      let low: u32 = crc & 1;
      crc >>= 1;
      if (low != 0) { crc ^= 0x82F63B78; }
      bit += 1;
    }
    i += 1;
  }
  crc ^= 0xFFFFFFFF;
  return ((crc >> 15) | (crc << 17)) + 0xA282EAD8;
}

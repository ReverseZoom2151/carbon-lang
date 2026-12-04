// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

impl package Frame;
import Cpp library "frame_io.h";
import Cpp library "snappy.h";

fn Compressed(size: i32) -> i32 {
  if (size < 4) { return DataError; }
  let encoded: Cpp.frame_io.Bytes = Cpp.frame_io.Encoded();
  let count: Cpp.frame_io.Size = Cpp.frame_io.EncodedSize();
  var length: Cpp.frame_io.Size = 0;
  if (not Cpp.snappy.GetUncompressedLength(encoded, count, &length) or
      length > MaxBlock) {
    return DataError;
  }
  if (not Cpp.snappy.RawUncompress(encoded, count, Cpp.frame_io.SelectDecoded())) {
    return DataError;
  }
  return VerifyAndWrite(length as i32);
}

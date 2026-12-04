// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Frame;
import Cpp library "frame_io.h";

fn Run() -> i32 {
  var identified: bool = false;
  while (true) {
    let kind: i32 = Cpp.frame_io.NextByte();
    if (kind < 0) {
      if (kind == -1 and identified) {
        if (Cpp.frame_io.Flush()) { return 0; }
        return 1;
      }
      return Frame.DataError;
    }
    if ((not identified and kind != 255) or (kind >= 2 and kind < 128)) {
      return Frame.DataError;
    }
    let size: i32 = Frame.Length();
    if (size < 0 or not Cpp.frame_io.ReadChunk(size)) { return Frame.DataError; }
    var status: i32 = 0;
    if (kind == 255) {
      if (not Frame.IsStreamId(size)) { return Frame.DataError; }
      identified = true;
    } else if (kind == 1) {
      status = Frame.Literal(size);
    } else if (kind == 0) {
      status = Frame.Compressed(size);
    }
    if (status != 0) { return status; }
  }
  return 0;
}

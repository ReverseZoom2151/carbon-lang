// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Cpp library "io.h";
import Cpp library "snappy.h";

fn Run() -> i32 {
  if (not Cpp.snappy_demo.ReadInput()) {
    return 1;
  }
  let input: Cpp.snappy_demo.InputBytes = Cpp.snappy_demo.InputData();
  let size: Cpp.snappy_demo.Size = Cpp.snappy_demo.InputSize();
  var length: Cpp.snappy_demo.Size = 0;
  if (not Cpp.snappy.GetUncompressedLength(input, size, &length) or
      not Cpp.snappy_demo.AllocateOutput(length)) {
    return 2;
  }
  if (not Cpp.snappy.RawUncompress(input, size, Cpp.snappy_demo.OutputData())) {
    return 3;
  }
  if (not Cpp.snappy_demo.WriteOutput(length)) {
    return 4;
  }
  return 0;
}

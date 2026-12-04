// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

class Payload {
  var value: i32;
}

fn Run() -> i32 {
  var tuple_value: (Payload, i32) = ({.value = 3} as Payload, 4);
  if (tuple_value.0.value != 3) {
    return 1;
  }
  if (tuple_value.1 != 4) {
    return 2;
  }

  var struct_value: {.payload: Payload, .sentinel: i32} =
      {.payload = {.value = 17} as Payload, .sentinel = 29};
  if (struct_value.payload.value != 17) {
    return 3;
  }
  if (struct_value.sentinel != 29) {
    return 4;
  }
  return 0;
}

// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

package Library;
interface Value { fn Get() -> i32; }
interface Other { fn Get() -> i32; }
class First {}
impl First as Value { fn Get() -> i32 { return 11; } }
impl First as Other { fn Get() -> i32 { return 17; } }

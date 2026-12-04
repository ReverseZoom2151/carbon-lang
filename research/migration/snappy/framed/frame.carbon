// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

package Frame;

alias DataError = 2;
alias MaxBlock = 65536;

fn Length() -> i32;
fn IsStreamId(size: i32) -> bool;
fn MaskedCrc(size: i32) -> u32;
fn VerifyAndWrite(size: i32) -> i32;
fn Literal(size: i32) -> i32;
fn Compressed(size: i32) -> i32;

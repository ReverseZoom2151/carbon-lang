// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

#ifndef CARBON_RESEARCH_MIGRATION_SNAPPY_FRAMED_FRAME_IO_H_
#define CARBON_RESEARCH_MIGRATION_SNAPPY_FRAMED_FRAME_IO_H_

#include <cstddef>
#include <cstdint>

namespace frame_io {
using Size = std::size_t;
using Bytes = const char*;

auto NextByte() -> int;
auto ReadChunk(int size) -> bool;
auto ChunkByte(int offset) -> std::uint32_t;
auto Encoded() -> Bytes;
auto EncodedSize() -> Size;
auto SelectDecoded() -> char*;
auto SelectLiteral() -> void;
auto OutputByte(int offset) -> std::uint32_t;
auto Write(int size) -> bool;
auto Flush() -> bool;
}  // namespace frame_io

#endif  // CARBON_RESEARCH_MIGRATION_SNAPPY_FRAMED_FRAME_IO_H_

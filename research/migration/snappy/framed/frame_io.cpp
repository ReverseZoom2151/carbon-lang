// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

#include "frame_io.h"

#include <array>
#include <cstdio>
#include <vector>

namespace frame_io {
namespace {
std::vector<char> chunk;
std::array<char, 65536> decoded;
const char* output;
}  // namespace

auto NextByte() -> int {
  int byte = std::fgetc(stdin);
  return byte == EOF && std::ferror(stdin) ? -2 : byte;
}
auto ReadChunk(int size) -> bool {
  chunk.resize(size);
  return size == 0 || std::fread(chunk.data(), 1, size, stdin) == chunk.size();
}
auto ChunkByte(int offset) -> std::uint32_t {
  return static_cast<unsigned char>(chunk[offset]);
}
auto Encoded() -> Bytes { return chunk.data() + 4; }
auto EncodedSize() -> Size { return chunk.size() - 4; }
auto SelectDecoded() -> char* {
  output = decoded.data();
  return decoded.data();
}
auto SelectLiteral() -> void { output = Encoded(); }
auto OutputByte(int offset) -> std::uint32_t {
  return static_cast<unsigned char>(output[offset]);
}
auto Write(int size) -> bool {
  return std::fwrite(output, 1, size, stdout) == static_cast<Size>(size);
}
auto Flush() -> bool { return std::fflush(stdout) == 0; }
}  // namespace frame_io

#!/usr/bin/env bash
# Part of the Carbon Language project, under the Apache License v2.0 with LLVM
# Exceptions. See /LICENSE for license information.
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

# Ninja marks an entire edge dirty. Compile just the members whose inputs
# changed, then publish their objects only after a successful compile.
set -eu
stage=$1
driver=$2
headers=$3
build_headers=$4
shift 4
dirty=()
for name in "$@"; do
  obj=$name.o
  if [[ ! -e $obj || $name.carbon -nt $obj || frame.carbon -nt $obj ||
        frame_io.h -nt $obj || group.sh -nt $obj || build.ninja -nt $obj ||
        $driver -nt $obj ]]; then
    dirty+=("$name")
  elif [[ $name == compressed.impl &&
          ( $headers/snappy.h -nt $obj ||
            $build_headers/snappy-stubs-public.h -nt $obj ) ]]; then
    dirty+=("$name")
  fi
done
# This also handles a forced rebuild or a changed build command.
if [[ ${#dirty[@]} == 0 ]]; then
  dirty=("$@")
fi

flags=(compile --optimize=speed --no-debug-info --target=x86_64-unknown-linux-gnu
       --target-cpu=x86-64 --target-cpu-tune=generic)
includes=(-- -std=c++11 "-I$PWD" "-I$headers" "-I$build_headers")
if [[ ${#dirty[@]} == 1 ]]; then
  name=${dirty[0]}
  "$driver" "${flags[@]}" --output-last-input-only "--output=$stage/one.o" \
      frame.carbon "$name.carbon" "${includes[@]}"
  mv -f "$stage/one.o" "$name.o"
else
  files=(frame.carbon)
  for name in "${dirty[@]}"; do files+=("$name.carbon"); done
  (cd "$stage" && "$driver" "${flags[@]}" "${files[@]}" "${includes[@]}")
  for name in "${dirty[@]}"; do mv -f "$stage/$name.o" "$name.o"; done
fi

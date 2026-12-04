#!/usr/bin/env bash
# Part of the Carbon Language project, under the Apache License v2.0 with LLVM
# Exceptions. See /LICENSE for license information.
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

# Ninja tells us which group is dirty. Select only its stale members.
set -eu
stage=$1
shift
members=()
dirty=()
while [[ $1 != -- ]]; do
  name=$1
  shift
  members+=("$name")
done
shift
for name in "${members[@]}"; do
  if [[ ! -f $name.o || settings.carbon -nt $name.o ||
        $name.carbon -nt $name.o || $name.impl.carbon -nt $name.o ||
        build.ninja -nt $name.o || compile_group.sh -nt $name.o ||
        $1 -nt $name.o ]]; then
    dirty+=("$name")
  fi
done
# A changed command or an explicit Ninja rebuild can dirty the edge
# even when each object's recorded source files still look current.
if [[ ${#dirty[@]} == 0 ]]; then
  dirty=("${members[@]}")
fi
if [[ ${#dirty[@]} == 1 ]]; then
  name=${dirty[0]}
  "$@" --output-last-input-only --output="$stage/one.o" settings.carbon \
    "$name.carbon" "$name.impl.carbon"
  mv -f "$stage/one.o" "$name.o"
else
  inputs=(settings.carbon)
  for name in "${dirty[@]}"; do
    inputs+=("$name.carbon" "$name.impl.carbon")
  done
  # The stock driver puts output alongside each input. A private directory
  # avoids concurrent writes to settings.o and isolates unfinished builds.
  (cd "$stage" && "$@" "${inputs[@]}")
  for name in "${dirty[@]}"; do
    mv -f "$stage/$name.impl.o" "$name.o"
  done
fi

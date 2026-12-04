# Constant aggregate runtime checks

<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

PR #8252 obtains a constant object's LLVM storage type from the declared Carbon
type. PR #8254 adds the separate value representation needed for calls and
bindings. The linked controls exercise local initialization, calls, array
elements, packed storage and global bindings.
[Object storage PR](https://github.com/carbon-language/carbon-lang/pull/8252) ·
[Value representation PR](https://github.com/carbon-language/carbon-lang/pull/8254)
· [Tested revisions](verification.json)

The two-library example uses the same constant in a generic call and a local
initialization. From this directory, set `CARBON` to the built #8254 compiler
and run the following. Both executables should return zero.

```bash
for mode in none speed; do
  "$CARBON" build --optimize="$mode" --output="/tmp/aggregate-$mode" \
    controls/cross-library/lib.carbon controls/cross-library/main.carbon &&
    "/tmp/aggregate-$mode" || exit 1
done
```

[Other runtime controls](controls) · [Recorded results](linked-controls.txt) ·
[Diff relative to #8252](https://github.com/ReverseZoom2151/carbon-lang/compare/f0e8bf9140f391ee1093a625cd9c3fcb5e2fdce0...5c4d0904e8c388a2e6470d3862929a7e10a51f01)

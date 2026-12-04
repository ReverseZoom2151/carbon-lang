# Carbon inputs in C++ dependency files

<!--
Part of the Carbon Language project, under the Apache License v2.0 with LLVM
Exceptions. See /LICENSE for license information.
SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
-->

The proposed `carbon clang --carbon-input` integration lets C++ call a Carbon
library. A C++ caller that uses a Carbon default argument embeds that default in
its object file. Updating just the Carbon library and relinking can therefore
leave the program using the old value.
[Upstream interop PR #8250](https://github.com/carbon-language/carbon-lang/pull/8250)

The local branch `fix/cpp-host-carbon-dependencies` builds directly on upstream
PR head `b2f5b73ea11797edb0b1b3a1f5523f2edd8abaa8`. The patch sends the Carbon
compilation units to Clang's dependency collectors. Clang handles Make escaping,
phony targets and system dependency filtering. Its preprocessor continues to
register the C++ source and the headers it reads. The synthetic Carbon host
exists only during compilation and has no corresponding file for a build system
to watch.

## Reproduce the incremental build

The verifier requires Linux, Python 3, Ninja, a system C++ linker driver
(`c++`), and the specified build of the Carbon compiler. Each run creates a
temporary project. Ninja has an explicit source for each compile rule and learns
all cross-language inputs from the compiler-generated dependency file.

```bash
python3 verify.py /path/to/8250/bin/carbon --expect-stale
python3 verify.py /path/to/patched/bin/carbon
```

The program calls `Carbon::Math::Add(0)`. The verifier changes the default for
its second argument from 7 to 11, records which objects are rebuilt, and checks
the value that reaches the caller. A clean rebuild after the baseline's stale
result establishes what the executable should have returned.

## Results on Linux x86-64

The local fix is commit `8cd243e990b5a3760a22c8a9d722f1ebfe075789`. The source
and regression tests can be applied to PR #8250 with `git am
cpp-host-dependencies.patch`. [Patch](cpp-host-dependencies.patch)

| Check | Result |
| --- | --- |
| Unpatched Ninja build | Changing the default rebuilt the library and relinked. The program still returned 7. A clean build returned 11. [Baseline transcript](ninja-baseline.log) |
| Patched Ninja build | Changing the default also rebuilt the C++ caller, and the program returned 11. The following build was idle. [Patched transcript](ninja-fixed.log) |
| Dependency modes | Both explicit Carbon files appeared under `-MD` and `-MMD`. The 30 installed prelude sources appeared under `-MD`. Preprocess-only modes retained their C++ dependencies. A missing Carbon input produced a diagnostic and Clang removed its unusable depfile. [Mode checks](mode-checks.log) |
| Repository regression tests | All 1,806 toolchain file tests passed, including both new checks. The `-MD` regression failed on the exact unpatched PR head. All applicable Prek checks passed. [Suite transcript](file-tests.log) |
| Independent GNU Make build | Editing a Carbon class changed the C++ caller's reported size from 4 to 8. The unrelated object retained its timestamp and contents under both dependency modes. [Make audit](../cpp-host-make/) |

## Runnable compiler

The Linux x86-64 toolchain used for these tests was built from `8cd243e99` with
`bazelisk build -c fastbuild //toolchain/install:carbon_toolchain_tar`. It
contains 380,579,840 bytes. SHA-256 verification matched the Bazel output before
and after copying. The extracted `bin/carbon` passed the Ninja regression using
the archived compiler. [SHA-256](archive-sha256.txt) ·
[Packaged compiler transcript](packaged-ninja.log)

Set `TOOLCHAIN_TAR` to the archive produced by the install target.

```bash
tar -xf "$TOOLCHAIN_TAR"
python3 verify.py "$PWD/carbon_toolchain-0.0.0-0.dev/bin/carbon"
```

## Upstream coordination

PR #8250 is the prerequisite for this change. A review discussion can use the
two-file example to agree on the treatment of installed prelude sources under
`-MD` and `-MMD`. The earlier depfile patch adds dependency output to the
separate `carbon compile` subcommand, which a Carbon-owning target uses.
[Earlier depfile PR #8256](https://github.com/carbon-language/carbon-lang/pull/8256)

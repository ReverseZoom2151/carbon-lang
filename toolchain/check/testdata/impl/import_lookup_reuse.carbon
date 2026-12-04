// Part of the Carbon Language project, under the Apache License v2.0 with LLVM
// Exceptions. See /LICENSE for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
// INCLUDE-FILE: toolchain/testing/testdata/min_prelude/none.carbon
//
// AUTOUPDATE
// TIP: To test this file alone, run:
// TIP:   bazel test //toolchain/testing:file_test --test_arg=--file_tests=toolchain/check/testdata/impl/import_lookup_reuse.carbon
// TIP: To dump output, run:
// TIP:   bazel run //toolchain/testing:file_test -- --dump_output --file_tests=toolchain/check/testdata/impl/import_lookup_reuse.carbon

// --- interfaces.carbon
library "[[@TEST_NAME]]";

interface FirstInterface { fn Run(); }
interface SecondInterface { fn Run(); }
class Imported {}
impl Imported as FirstInterface { fn Run() {} }
impl Imported as SecondInterface { fn Run() {} }

// --- consumer.carbon
library "[[@TEST_NAME]]";
import library "interfaces";

// Resolve an imported witness before introducing a local impl.
let Early: FirstInterface = Imported;

class Local {}
impl Local as FirstInterface { fn Run() {} }

fn Late() {
  //@dump-sem-ir-begin
  Imported.(SecondInterface.Run)();
  Local.(FirstInterface.Run)();
  //@dump-sem-ir-end
}

// CHECK:STDOUT: --- consumer.carbon = $consumer
// CHECK:STDOUT:
// CHECK:STDOUT: constants {
// CHECK:STDOUT:   type: type = facet_type <type> [concrete]
// CHECK:STDOUT:   %FirstInterface.type: type = facet_type <@FirstInterface> [concrete]
// CHECK:STDOUT:   %Self.13d: %FirstInterface.type = symbolic_binding Self, 0 [symbolic]
// CHECK:STDOUT:   %FirstInterface.WithSelf.Run.type.7d0: type = fn_type @FirstInterface.WithSelf.Run, @FirstInterface.WithSelf(%Self.13d) [symbolic]
// CHECK:STDOUT:   %FirstInterface.WithSelf.Run.1e7: %FirstInterface.WithSelf.Run.type.7d0 = struct_value () [symbolic]
// CHECK:STDOUT:   %Imported: type = class_type @Imported [concrete]
// CHECK:STDOUT:   %Local: type = class_type @Local [concrete]
// CHECK:STDOUT:   %FirstInterface.impl_witness.a1b: <witness> = impl_witness @Local.as.FirstInterface.impl.%FirstInterface.impl_witness_table [concrete]
// CHECK:STDOUT:   %Local.as.FirstInterface.impl.Run.type: type = fn_type @Local.as.FirstInterface.impl.Run [concrete]
// CHECK:STDOUT:   %empty_tuple.type: type = tuple_type () [concrete]
// CHECK:STDOUT:   %Local.as.FirstInterface.impl.Run: %Local.as.FirstInterface.impl.Run.type = struct_value () [concrete]
// CHECK:STDOUT:   %FirstInterface.facet.27d: %FirstInterface.type = facet_value %Local, (%FirstInterface.impl_witness.a1b) [concrete]
// CHECK:STDOUT:   %FirstInterface.WithSelf.Run.type.fb5: type = fn_type @FirstInterface.WithSelf.Run, @FirstInterface.WithSelf(%FirstInterface.facet.27d) [concrete]
// CHECK:STDOUT:   %SecondInterface.type: type = facet_type <@SecondInterface> [concrete]
// CHECK:STDOUT:   %Self.8c0: %SecondInterface.type = symbolic_binding Self, 0 [symbolic]
// CHECK:STDOUT:   %SecondInterface.WithSelf.Run.type.f41: type = fn_type @SecondInterface.WithSelf.Run, @SecondInterface.WithSelf(%Self.8c0) [symbolic]
// CHECK:STDOUT:   %SecondInterface.WithSelf.Run.46a: %SecondInterface.WithSelf.Run.type.f41 = struct_value () [symbolic]
// CHECK:STDOUT:   %SecondInterface.assoc_type: type = assoc_entity_type @SecondInterface [concrete]
// CHECK:STDOUT:   %assoc0.c33: %SecondInterface.assoc_type = assoc_entity element0, imports.%Main.import_ref.9fa9 [concrete]
// CHECK:STDOUT:   %SecondInterface.impl_witness: <witness> = impl_witness imports.%SecondInterface.impl_witness_table [concrete]
// CHECK:STDOUT:   %SecondInterface.facet: %SecondInterface.type = facet_value %Imported, (%SecondInterface.impl_witness) [concrete]
// CHECK:STDOUT:   %SecondInterface.WithSelf.Run.type.522: type = fn_type @SecondInterface.WithSelf.Run, @SecondInterface.WithSelf(%SecondInterface.facet) [concrete]
// CHECK:STDOUT:   %.01f: type = fn_type_with_self_type %SecondInterface.WithSelf.Run.type.522, %SecondInterface.facet [concrete]
// CHECK:STDOUT:   %Imported.as.SecondInterface.impl.Run.type: type = fn_type @Imported.as.SecondInterface.impl.Run [concrete]
// CHECK:STDOUT:   %Imported.as.SecondInterface.impl.Run: %Imported.as.SecondInterface.impl.Run.type = struct_value () [concrete]
// CHECK:STDOUT:   %FirstInterface.assoc_type: type = assoc_entity_type @FirstInterface [concrete]
// CHECK:STDOUT:   %assoc0.489: %FirstInterface.assoc_type = assoc_entity element0, imports.%Main.import_ref.9fa7 [concrete]
// CHECK:STDOUT:   %.df3: type = fn_type_with_self_type %FirstInterface.WithSelf.Run.type.fb5, %FirstInterface.facet.27d [concrete]
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: imports {
// CHECK:STDOUT:   %Main.FirstInterface: type = import_ref Main//interfaces, FirstInterface, loaded [concrete = constants.%FirstInterface.type]
// CHECK:STDOUT:   %Main.SecondInterface: type = import_ref Main//interfaces, SecondInterface, loaded [concrete = constants.%SecondInterface.type]
// CHECK:STDOUT:   %Main.Imported: type = import_ref Main//interfaces, Imported, loaded [concrete = constants.%Imported]
// CHECK:STDOUT:   %Main.import_ref.18c: %FirstInterface.assoc_type = import_ref Main//interfaces, loc3_36, loaded [concrete = constants.%assoc0.489]
// CHECK:STDOUT:   %Main.import_ref.d35: %SecondInterface.assoc_type = import_ref Main//interfaces, loc4_37, loaded [concrete = constants.%assoc0.c33]
// CHECK:STDOUT:   %Main.import_ref.9fa9: @SecondInterface.WithSelf.%SecondInterface.WithSelf.Run.type (%SecondInterface.WithSelf.Run.type.f41) = import_ref Main//interfaces, loc4_37, loaded [symbolic = @SecondInterface.WithSelf.%SecondInterface.WithSelf.Run (constants.%SecondInterface.WithSelf.Run.46a)]
// CHECK:STDOUT:   %Main.import_ref.ee8: %Imported.as.SecondInterface.impl.Run.type = import_ref Main//interfaces, loc7_45, loaded [concrete = constants.%Imported.as.SecondInterface.impl.Run]
// CHECK:STDOUT:   %SecondInterface.impl_witness_table = impl_witness_table (%Main.import_ref.ee8), @Imported.as.SecondInterface.impl [concrete]
// CHECK:STDOUT:   %Main.import_ref.9fa7: @FirstInterface.WithSelf.%FirstInterface.WithSelf.Run.type (%FirstInterface.WithSelf.Run.type.7d0) = import_ref Main//interfaces, loc3_36, loaded [symbolic = @FirstInterface.WithSelf.%FirstInterface.WithSelf.Run (constants.%FirstInterface.WithSelf.Run.1e7)]
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: fn @Late() {
// CHECK:STDOUT: !entry:
// CHECK:STDOUT:   %Imported.ref: type = name_ref Imported, imports.%Main.Imported [concrete = constants.%Imported]
// CHECK:STDOUT:   %SecondInterface.ref: type = name_ref SecondInterface, imports.%Main.SecondInterface [concrete = constants.%SecondInterface.type]
// CHECK:STDOUT:   %Run.ref.loc12: %SecondInterface.assoc_type = name_ref Run, imports.%Main.import_ref.d35 [concrete = constants.%assoc0.c33]
// CHECK:STDOUT:   %SecondInterface.facet: %SecondInterface.type = facet_value %Imported.ref, (constants.%SecondInterface.impl_witness) [concrete = constants.%SecondInterface.facet]
// CHECK:STDOUT:   %.loc12: %SecondInterface.type = converted %Imported.ref, %SecondInterface.facet [concrete = constants.%SecondInterface.facet]
// CHECK:STDOUT:   %impl.elem0.loc12: %.01f = impl_witness_access constants.%SecondInterface.impl_witness, element0 [concrete = constants.%Imported.as.SecondInterface.impl.Run]
// CHECK:STDOUT:   %Imported.as.SecondInterface.impl.Run.call: init %empty_tuple.type = call %impl.elem0.loc12()
// CHECK:STDOUT:   %Local.ref: type = name_ref Local, file.%Local.decl [concrete = constants.%Local]
// CHECK:STDOUT:   %FirstInterface.ref: type = name_ref FirstInterface, imports.%Main.FirstInterface [concrete = constants.%FirstInterface.type]
// CHECK:STDOUT:   %Run.ref.loc13: %FirstInterface.assoc_type = name_ref Run, imports.%Main.import_ref.18c [concrete = constants.%assoc0.489]
// CHECK:STDOUT:   %FirstInterface.facet: %FirstInterface.type = facet_value %Local.ref, (constants.%FirstInterface.impl_witness.a1b) [concrete = constants.%FirstInterface.facet.27d]
// CHECK:STDOUT:   %.loc13: %FirstInterface.type = converted %Local.ref, %FirstInterface.facet [concrete = constants.%FirstInterface.facet.27d]
// CHECK:STDOUT:   %impl.elem0.loc13: %.df3 = impl_witness_access constants.%FirstInterface.impl_witness.a1b, element0 [concrete = constants.%Local.as.FirstInterface.impl.Run]
// CHECK:STDOUT:   %Local.as.FirstInterface.impl.Run.call: init %empty_tuple.type = call %impl.elem0.loc13()
// CHECK:STDOUT:   <elided>
// CHECK:STDOUT: }
// CHECK:STDOUT:
// CHECK:STDOUT: fn @__global_init() {
// CHECK:STDOUT: !entry:
// CHECK:STDOUT:   <elided>
// CHECK:STDOUT: }
// CHECK:STDOUT:

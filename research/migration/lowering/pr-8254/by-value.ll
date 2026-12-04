; ---
; ModuleID = 'controls/by-value.carbon'
source_filename = "controls/by-value.carbon"

@Item.val = internal constant { i32 } { i32 19 }
@Item.val.loc4_34.4 = internal constant { i32 } { i32 19 }
@tuple.dc1.loc4_34.4 = internal constant <{ ptr, i32 }> <{ ptr @Item.val.loc4_34.4, i32 23 }>, align 8

; Function Attrs: nounwind
define i32 @_CTake.Main(ptr %t) #0 {
entry:
  %tuple.elem0.tuple.elem = getelementptr inbounds nuw i8, ptr %t, i64 0
  %tuple.elem0.tuple.elem.load = load ptr, ptr %tuple.elem0.tuple.elem, align 8
  %.loc2_44.1.n = getelementptr inbounds nuw i8, ptr %tuple.elem0.tuple.elem.load, i64 0
  %.loc2_44.2 = load i32, ptr %.loc2_44.1.n, align 4
  %tuple.elem1.tuple.elem = getelementptr inbounds nuw i8, ptr %t, i64 8
  %tuple.elem1.tuple.elem.load = load i32, ptr %tuple.elem1.tuple.elem, align 4
  %Int.as.AddWith.impl.Op.call = add i32 %.loc2_44.2, %tuple.elem1.tuple.elem.load
  ret i32 %Int.as.AddWith.impl.Op.call
}

; Function Attrs: nounwind
define i32 @main() #0 {
entry:
  %.loc4_21.3.temp = alloca { i32 }, align 4
  call void @llvm.lifetime.start.p0(ptr %.loc4_21.3.temp)
  %.loc4_21.4.n = getelementptr inbounds nuw i8, ptr %.loc4_21.3.temp, i64 0
  %Take.call = call i32 @_CTake.Main(ptr @tuple.dc1.loc4_34.4)
  %Int.as.EqWith.impl.NotEqual.call = icmp ne i32 %Take.call, 42
  br i1 %Int.as.EqWith.impl.NotEqual.call, label %if.then, label %if.else

if.then:                                          ; preds = %entry
  ret i32 1

if.else:                                          ; preds = %entry
  ret i32 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

attributes #0 = { nounwind }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }

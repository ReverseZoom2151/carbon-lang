; ---
; ModuleID = '/mnt/carbon-roadmap-build/pr-8254/packed-object.carbon'
source_filename = "/mnt/carbon-roadmap-build/pr-8254/packed-object.carbon"

@array.loc2_3 = internal constant [2 x <{ { i64, i32 }, [4 x i8] }>] [<{ { i64, i32 }, [4 x i8] }> <{ { i64, i32 } { i64 3, i32 5 }, [4 x i8] poison }>, <{ { i64, i32 }, [4 x i8] }> <{ { i64, i32 } { i64 7, i32 11 }, [4 x i8] poison }>]

; Function Attrs: nounwind
define i32 @main() #0 {
entry:
  %t.var = alloca [2 x <{ { i64, i32 }, [4 x i8] }>], align 8
  call void @llvm.lifetime.start.p0(ptr %t.var)
  %.loc3_57.2.array.index = getelementptr inbounds i8, ptr %t.var, i64 0
  %.loc3_30.3.wide = getelementptr inbounds nuw i8, ptr %.loc3_57.2.array.index, i64 0
  %.loc3_30.6.short = getelementptr inbounds nuw i8, ptr %.loc3_57.2.array.index, i64 8
  %.loc3_57.4.array.index = getelementptr inbounds i8, ptr %t.var, i64 16
  %.loc3_56.3.wide = getelementptr inbounds nuw i8, ptr %.loc3_57.4.array.index, i64 0
  %.loc3_56.6.short = getelementptr inbounds nuw i8, ptr %.loc3_57.4.array.index, i64 8
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %t.var, ptr align 8 @array.loc2_3, i64 32, i1 false)
  %.loc4_10.array.index = getelementptr inbounds i8, ptr %t.var, i64 0
  %.loc4_11.1.wide = getelementptr inbounds nuw i8, ptr %.loc4_10.array.index, i64 0
  %.loc4_11.2 = load i64, ptr %.loc4_11.1.wide, align 8
  %Int.as.EqWith.impl.NotEqual.call.loc4_17 = icmp ne i64 %.loc4_11.2, 3
  %.loc4_22.3 = xor i1 %Int.as.EqWith.impl.NotEqual.call.loc4_17, true
  br i1 %.loc4_22.3, label %or.rhs.loc4_22, label %or.result.loc4_22

or.rhs.loc4_22:                                   ; preds = %entry
  %.loc4_28.array.index = getelementptr inbounds i8, ptr %t.var, i64 0
  %.loc4_29.1.short = getelementptr inbounds nuw i8, ptr %.loc4_28.array.index, i64 8
  %.loc4_29.2 = load i32, ptr %.loc4_29.1.short, align 4
  %Int.as.EqWith.impl.NotEqual.call.loc4_36 = icmp ne i32 %.loc4_29.2, 5
  br label %or.result.loc4_22

or.result.loc4_22:                                ; preds = %or.rhs.loc4_22, %entry
  %0 = phi i1 [ true, %entry ], [ %Int.as.EqWith.impl.NotEqual.call.loc4_36, %or.rhs.loc4_22 ]
  %.loc4_41.1 = xor i1 %0, true
  br i1 %.loc4_41.1, label %or.rhs.loc4_41, label %or.result.loc4_41

or.rhs.loc4_41:                                   ; preds = %or.result.loc4_22
  %.loc4_47.array.index = getelementptr inbounds i8, ptr %t.var, i64 16
  %.loc4_48.1.wide = getelementptr inbounds nuw i8, ptr %.loc4_47.array.index, i64 0
  %.loc4_48.2 = load i64, ptr %.loc4_48.1.wide, align 8
  %Int.as.EqWith.impl.NotEqual.call.loc4_54 = icmp ne i64 %.loc4_48.2, 7
  br label %or.result.loc4_41

or.result.loc4_41:                                ; preds = %or.rhs.loc4_41, %or.result.loc4_22
  %1 = phi i1 [ true, %or.result.loc4_22 ], [ %Int.as.EqWith.impl.NotEqual.call.loc4_54, %or.rhs.loc4_41 ]
  %.loc4_59.1 = xor i1 %1, true
  br i1 %.loc4_59.1, label %or.rhs.loc4_59, label %or.result.loc4_59

or.rhs.loc4_59:                                   ; preds = %or.result.loc4_41
  %.loc4_65.array.index = getelementptr inbounds i8, ptr %t.var, i64 16
  %.loc4_66.1.short = getelementptr inbounds nuw i8, ptr %.loc4_65.array.index, i64 8
  %.loc4_66.2 = load i32, ptr %.loc4_66.1.short, align 4
  %Int.as.EqWith.impl.NotEqual.call.loc4_73 = icmp ne i32 %.loc4_66.2, 11
  br label %or.result.loc4_59

or.result.loc4_59:                                ; preds = %or.rhs.loc4_59, %or.result.loc4_41
  %2 = phi i1 [ true, %or.result.loc4_41 ], [ %Int.as.EqWith.impl.NotEqual.call.loc4_73, %or.rhs.loc4_59 ]
  br i1 %2, label %if.then, label %if.else

if.then:                                          ; preds = %or.result.loc4_59
  ret i32 1

if.else:                                          ; preds = %or.result.loc4_59
  ret i32 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

attributes #0 = { nounwind }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }

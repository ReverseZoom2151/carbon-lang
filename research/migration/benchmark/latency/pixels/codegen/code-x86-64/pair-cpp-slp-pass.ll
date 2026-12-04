; *** IR Dump Before SLPVectorizerPass on _Z9PairCountiiii ***
; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local noundef i32 @_Z9PairCountiiii(i32 noundef %0, i32 noundef %1, i32 noundef %2, i32 noundef %3) local_unnamed_addr #0 {
  %5 = icmp sgt i32 %3, 0
  br i1 %5, label %6, label %39

6:                                                ; preds = %4, %22
  %7 = phi i32 [ %36, %22 ], [ 0, %4 ]
  %8 = phi i32 [ %29, %22 ], [ 0, %4 ]
  %9 = phi i32 [ %33, %22 ], [ 0, %4 ]
  %10 = phi i32 [ %26, %22 ], [ 0, %4 ]
  %11 = phi i32 [ %37, %22 ], [ 0, %4 ]
  %12 = mul nsw i32 %8, %8
  %13 = mul nsw i32 %10, %10
  %14 = add nuw i32 %12, %13
  %15 = sub i32 67108864, %14
  %16 = mul nsw i32 %7, %7
  %17 = mul nsw i32 %9, %9
  %18 = add nuw i32 %16, %17
  %19 = sub i32 67108864, %18
  %20 = or i32 %19, %15
  %21 = icmp slt i32 %20, 0
  br i1 %21, label %39, label %22

22:                                               ; preds = %6
  %23 = shl nsw i32 %8, 1
  %24 = mul nsw i32 %23, %10
  %25 = sdiv i32 %24, 4096
  %26 = add nsw i32 %25, %2
  %27 = sub nsw i32 %12, %13
  %28 = sdiv i32 %27, 4096
  %29 = add nsw i32 %28, %0
  %30 = shl nsw i32 %7, 1
  %31 = mul nsw i32 %30, %9
  %32 = sdiv i32 %31, 4096
  %33 = add nsw i32 %32, %2
  %34 = sub nsw i32 %16, %17
  %35 = sdiv i32 %34, 4096
  %36 = add nsw i32 %35, %1
  %37 = add nuw nsw i32 %11, 1
  %38 = icmp eq i32 %37, %3
  br i1 %38, label %46, label %6

39:                                               ; preds = %6, %4
  %40 = phi i32 [ 0, %4 ], [ %7, %6 ]
  %41 = phi i32 [ 0, %4 ], [ %8, %6 ]
  %42 = phi i32 [ 0, %4 ], [ %9, %6 ]
  %43 = phi i32 [ 0, %4 ], [ %10, %6 ]
  %44 = phi i32 [ 0, %4 ], [ %11, %6 ]
  %45 = icmp slt i32 %44, %3
  br i1 %45, label %49, label %46

46:                                               ; preds = %22, %39
  %47 = phi i32 [ %44, %39 ], [ %3, %22 ]
  %48 = mul i32 %47, 3
  br label %91

49:                                               ; preds = %39, %57
  %50 = phi i32 [ %60, %57 ], [ %41, %39 ]
  %51 = phi i32 [ %64, %57 ], [ %43, %39 ]
  %52 = phi i32 [ %65, %57 ], [ %44, %39 ]
  %53 = mul nsw i32 %50, %50
  %54 = mul nsw i32 %51, %51
  %55 = add nuw nsw i32 %54, %53
  %56 = icmp samesign ult i32 %55, 67108865
  br i1 %56, label %57, label %67

57:                                               ; preds = %49
  %58 = sub nsw i32 %53, %54
  %59 = sdiv i32 %58, 4096
  %60 = add nsw i32 %59, %0
  %61 = shl i32 %50, 1
  %62 = mul i32 %61, %51
  %63 = sdiv i32 %62, 4096
  %64 = add nsw i32 %63, %2
  %65 = add nuw nsw i32 %52, 1
  %66 = icmp eq i32 %65, %3
  br i1 %66, label %67, label %49, !llvm.loop !14

67:                                               ; preds = %57, %49
  %68 = phi i32 [ %52, %49 ], [ %3, %57 ]
  br label %69

69:                                               ; preds = %77, %67
  %70 = phi i32 [ %80, %77 ], [ %40, %67 ]
  %71 = phi i32 [ %84, %77 ], [ %42, %67 ]
  %72 = phi i32 [ %85, %77 ], [ %44, %67 ]
  %73 = mul nsw i32 %70, %70
  %74 = mul nsw i32 %71, %71
  %75 = add nuw nsw i32 %74, %73
  %76 = icmp samesign ult i32 %75, 67108865
  br i1 %76, label %77, label %87

77:                                               ; preds = %69
  %78 = sub nsw i32 %73, %74
  %79 = sdiv i32 %78, 4096
  %80 = add nsw i32 %79, %1
  %81 = shl i32 %70, 1
  %82 = mul i32 %81, %71
  %83 = sdiv i32 %82, 4096
  %84 = add nsw i32 %83, %2
  %85 = add nuw nsw i32 %72, 1
  %86 = icmp eq i32 %85, %3
  br i1 %86, label %87, label %69, !llvm.loop !14

87:                                               ; preds = %77, %69
  %88 = phi i32 [ %72, %69 ], [ %3, %77 ]
  %89 = shl i32 %88, 1
  %90 = add nsw i32 %89, %68
  br label %91

91:                                               ; preds = %46, %87
  %92 = phi i32 [ %90, %87 ], [ %48, %46 ]
  ret i32 %92
}
; *** IR Dump After SLPVectorizerPass on _Z9PairCountiiii ***
; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none) uwtable
define dso_local noundef i32 @_Z9PairCountiiii(i32 noundef %0, i32 noundef %1, i32 noundef %2, i32 noundef %3) local_unnamed_addr #0 {
  %5 = icmp sgt i32 %3, 0
  br i1 %5, label %6, label %42

6:                                                ; preds = %4, %23
  %7 = phi i32 [ %40, %23 ], [ 0, %4 ]
  %8 = phi <4 x i32> [ %39, %23 ], [ zeroinitializer, %4 ]
  %9 = extractelement <4 x i32> %8, i64 1
  %10 = mul nsw i32 %9, %9
  %11 = extractelement <4 x i32> %8, i64 3
  %12 = mul nsw i32 %11, %11
  %13 = add nuw i32 %10, %12
  %14 = sub i32 67108864, %13
  %15 = extractelement <4 x i32> %8, i64 0
  %16 = mul nsw i32 %15, %15
  %17 = extractelement <4 x i32> %8, i64 2
  %18 = mul nsw i32 %17, %17
  %19 = add nuw i32 %16, %18
  %20 = sub i32 67108864, %19
  %21 = or i32 %20, %14
  %22 = icmp slt i32 %21, 0
  br i1 %22, label %42, label %23

23:                                               ; preds = %6
  %24 = sub nsw i32 %10, %12
  %25 = shufflevector <4 x i32> %8, <4 x i32> poison, <2 x i32> <i32 0, i32 1>
  %26 = shl nsw <2 x i32> %25, splat (i32 1)
  %27 = shufflevector <4 x i32> %8, <4 x i32> poison, <2 x i32> <i32 2, i32 3>
  %28 = mul nsw <2 x i32> %26, %27
  %29 = sub nsw i32 %16, %18
  %30 = insertelement <4 x i32> poison, i32 %29, i64 0
  %31 = insertelement <4 x i32> %30, i32 %24, i64 1
  %32 = shufflevector <2 x i32> %28, <2 x i32> poison, <4 x i32> <i32 0, i32 1, i32 poison, i32 poison>
  %33 = shufflevector <4 x i32> %31, <4 x i32> %32, <4 x i32> <i32 0, i32 1, i32 4, i32 5>
  %34 = sdiv <4 x i32> %33, splat (i32 4096)
  %35 = insertelement <4 x i32> poison, i32 %1, i64 0
  %36 = insertelement <4 x i32> %35, i32 %0, i64 1
  %37 = insertelement <4 x i32> %36, i32 %2, i64 2
  %38 = shufflevector <4 x i32> %37, <4 x i32> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 2>
  %39 = add nsw <4 x i32> %34, %38
  %40 = add nuw nsw i32 %7, 1
  %41 = icmp eq i32 %40, %3
  br i1 %41, label %49, label %6

42:                                               ; preds = %6, %4
  %43 = phi i32 [ 0, %4 ], [ %15, %6 ]
  %44 = phi i32 [ 0, %4 ], [ %9, %6 ]
  %45 = phi i32 [ 0, %4 ], [ %17, %6 ]
  %46 = phi i32 [ 0, %4 ], [ %11, %6 ]
  %47 = phi i32 [ 0, %4 ], [ %7, %6 ]
  %48 = icmp slt i32 %47, %3
  br i1 %48, label %52, label %49

49:                                               ; preds = %23, %42
  %50 = phi i32 [ %47, %42 ], [ %3, %23 ]
  %51 = mul i32 %50, 3
  br label %94

52:                                               ; preds = %42, %60
  %53 = phi i32 [ %63, %60 ], [ %44, %42 ]
  %54 = phi i32 [ %67, %60 ], [ %46, %42 ]
  %55 = phi i32 [ %68, %60 ], [ %47, %42 ]
  %56 = mul nsw i32 %53, %53
  %57 = mul nsw i32 %54, %54
  %58 = add nuw nsw i32 %57, %56
  %59 = icmp samesign ult i32 %58, 67108865
  br i1 %59, label %60, label %70

60:                                               ; preds = %52
  %61 = sub nsw i32 %56, %57
  %62 = sdiv i32 %61, 4096
  %63 = add nsw i32 %62, %0
  %64 = shl i32 %53, 1
  %65 = mul i32 %64, %54
  %66 = sdiv i32 %65, 4096
  %67 = add nsw i32 %66, %2
  %68 = add nuw nsw i32 %55, 1
  %69 = icmp eq i32 %68, %3
  br i1 %69, label %70, label %52, !llvm.loop !14

70:                                               ; preds = %60, %52
  %71 = phi i32 [ %55, %52 ], [ %3, %60 ]
  br label %72

72:                                               ; preds = %80, %70
  %73 = phi i32 [ %83, %80 ], [ %43, %70 ]
  %74 = phi i32 [ %87, %80 ], [ %45, %70 ]
  %75 = phi i32 [ %88, %80 ], [ %47, %70 ]
  %76 = mul nsw i32 %73, %73
  %77 = mul nsw i32 %74, %74
  %78 = add nuw nsw i32 %77, %76
  %79 = icmp samesign ult i32 %78, 67108865
  br i1 %79, label %80, label %90

80:                                               ; preds = %72
  %81 = sub nsw i32 %76, %77
  %82 = sdiv i32 %81, 4096
  %83 = add nsw i32 %82, %1
  %84 = shl i32 %73, 1
  %85 = mul i32 %84, %74
  %86 = sdiv i32 %85, 4096
  %87 = add nsw i32 %86, %2
  %88 = add nuw nsw i32 %75, 1
  %89 = icmp eq i32 %88, %3
  br i1 %89, label %90, label %72, !llvm.loop !14

90:                                               ; preds = %80, %72
  %91 = phi i32 [ %75, %72 ], [ %3, %80 ]
  %92 = shl i32 %91, 1
  %93 = add nsw i32 %92, %71
  br label %94

94:                                               ; preds = %49, %90
  %95 = phi i32 [ %93, %90 ], [ %51, %49 ]
  ret i32 %95
}

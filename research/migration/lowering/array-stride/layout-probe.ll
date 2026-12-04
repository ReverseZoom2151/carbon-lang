define i64 @plain_size() {
  ret i64 ptrtoint (ptr getelementptr ({ i64, i32 }, ptr null, i64 1) to i64)
}
define i64 @padded_stride() {
  ret i64 ptrtoint (ptr getelementptr (<{ { i64, i32 }, [4 x i8] }>, ptr null, i64 1) to i64)
}

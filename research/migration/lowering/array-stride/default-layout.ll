; ModuleID = 'layout-probe.ll'
source_filename = "layout-probe.ll"

define i64 @plain_size() {
  ret i64 12
}

define i64 @padded_stride() {
  ret i64 16
}

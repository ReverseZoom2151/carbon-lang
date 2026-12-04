; ModuleID = '/mnt/carbon-roadmap-build/pr-8254/with-target-layout.ll'
source_filename = "/mnt/carbon-roadmap-build/pr-8254/with-target-layout.ll"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"

define i64 @plain_size() {
  ret i64 16
}

define i64 @padded_stride() {
  ret i64 20
}

import Library;
fn Early() -> i32 { return Library.First.(Library.Value.Get)(); }
class Second {}
impl Second as Library.Value { fn Get() -> i32 { return 23; } }
fn Run() -> i32 {
  return Early() + Library.First.(Library.Other.Get)() + Second.(Library.Value.Get)();
}

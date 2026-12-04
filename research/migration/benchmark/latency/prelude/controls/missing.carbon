import Library;
fn Early() -> i32 { return Library.First.(Library.Value.Get)(); }
class Missing {}
fn Late() -> i32 { return Missing.(Library.Value.Get)(); }

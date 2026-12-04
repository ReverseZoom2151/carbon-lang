package Library;
interface Value { fn Get() -> i32; }
interface Other { fn Get() -> i32; }
class First {}
impl First as Value { fn Get() -> i32 { return 11; } }
impl First as Other { fn Get() -> i32 { return 17; } }

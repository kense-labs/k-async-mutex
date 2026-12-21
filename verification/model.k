import std;
import async_mutex from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for closed in 2 { for held in 2 { for i in 32 {
        var m = async_mutex::open_mutex();
        var ok = async_mutex::is_open(m) && !async_mutex::is_locked(m);
        if closed == 1 { let _ = async_mutex::close_mutex(m); }
        else if held == 1 { if async_mutex::try_lock(m) != 0 { ok = false; } }
        let rc = async_mutex::try_lock(m);
        let want = closed == 0 && held == 0;
        if want {
            if rc != 0 || !async_mutex::is_locked(m) || !async_mutex::unlock(m) { ok = false; }
        } else {
            let exp_rc = if closed == 1 { 1 } else { 2 };
            if rc != exp_rc { ok = false; }
        }
        if closed == 0 {
            if held == 1 { if !async_mutex::unlock(m) { ok = false; } }
            if async_mutex::is_locked(m) || !async_mutex::close_mutex(m) { ok = false; }
        }
        law(k, want, rc == 0, ok && !async_mutex::is_open(m));
        k += 1;
    } } }
}

import std;
import async_mutex from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
async fn guarded_value(v: i64) -> i64 { return v; }
async fn main() {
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

    // Also run the task-based fast path while another owner holds the ticket.
    for held in 2 {
        var m = async_mutex::open_mutex();
        if held == 1 { assert(async_mutex::try_lock(m) == 0); }
        let reply = await async_mutex::lock_guard(m, guarded_value(41), false);
        let held_now = async_mutex::is_locked(m);
        let ok = if held == 1 { reply.status == 2 && held_now } else { reply.status == 0 && reply.value == 41 && !held_now };
        if held_now { let _ = async_mutex::unlock(m); }
        let closed = async_mutex::close_mutex(m);
        law(k, held == 0, reply.status == 0, ok && closed);
        k += 1;
    }
}

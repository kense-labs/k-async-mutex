import std;
import async_mutex from "..";
import tasks;
import os;
import channel;
async fn tagged(log: channel::Channel<i64>, id: i64, ms: i64) -> i64 {
    assert(channel::try_send(log, id) == 1); let _ = await delay_ms(ms); assert(channel::try_send(log, -id) == 1); return id;
}
async fn main() {
    var m = async_mutex::open_mutex(); let log = channel::open<i64>(20);
    assert(async_mutex::is_open(m) && !async_mutex::is_locked(m));
    assert(async_mutex::try_lock(m) == 0 && async_mutex::is_locked(m) && async_mutex::try_lock(m) == 2);
    assert(async_mutex::unlock(m) && !async_mutex::is_locked(m) && !async_mutex::unlock(m));
    let ignored, done = await tasks::timeout(async_mutex::lock_guard(m, tagged(log, 4, 1000)), 10); assert(!done);
    let event, rc = channel::try_recv(log); assert(rc == 1 && event == 4);
    let a, b, c = await tasks::join3(async_mutex::lock_guard(m, tagged(log, 1, 2)), async_mutex::lock_guard(m, tagged(log, 2, 2)), async_mutex::lock_guard(m, tagged(log, 3, 2)));
    assert(a.value == 1 && b.value == 2 && c.value == 3);
    for i in 3 { let x, p = channel::try_recv(log); let y, q = channel::try_recv(log); assert(p == 1 && q == 1 && x > 0 && x == -y); }
    let r_try = await async_mutex::lock_guard(m, tagged(log, 6, 1), false); assert(r_try.status == 0 && r_try.value == 6);
    for k in 2 { let _, _ = channel::try_recv(log); }
    assert(async_mutex::close_mutex(m) && !async_mutex::is_open(m) && !async_mutex::close_mutex(m));
    let r_try_closed = await async_mutex::lock_guard(m, tagged(log, 7, 1), false); assert(r_try_closed.status == 1);
    let r = await async_mutex::lock_guard(m, tagged(log, 5, 1)); assert(async_mutex::mutex_diagnostic(r.status) == "closed" && channel::len(log) == 0);
    channel::close(log); channel::release(log); print("E2E OK");
}

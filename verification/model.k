import std;
import async_mutex from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
import channel;
async fn work(events: channel::Channel<i64>, v: i64) -> i64 { channel::try_send(events, v); return v; }
async fn main() {
    var k = 0;
    for closed in 2 { for held in 2 { for i in 32 {
        var m = async_mutex::open_mutex(); let ch = channel::Channel<i64> { id: m.id }; let log = channel::open<i64>(1);
        if closed == 1 { async_mutex::close_mutex(m); } else if held == 1 { let x, r = channel::try_recv(ch); assert(r == 1); }
        let result = await async_mutex::lock_guard(m, work(log, i - 16), false); let want = closed == 0 && held == 0;
        let value, count = channel::try_recv(log); var ok = result.status == (if closed == 1 { 1 } else { 2 }) && count == 0;
        if want { ok = result.value == i - 16 && count == 1 && value == i - 16; }
        if closed == 0 { if channel::len(ch) != 1 - held { ok = false; } if held == 1 { channel::try_send(ch, 1); } if !async_mutex::close_mutex(m) { ok = false; } }
        channel::close(log); channel::release(log); law(k, want, result.status == 0, ok); k += 1;
    } } }
}

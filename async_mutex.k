namespace async_mutex;
import std;
import channel;
struct Mutex { id: u64 = 0 }
struct Result { status: i64 = 1, value: i64 = 0 }

inline fn mutex_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 2 { return "busy"; }
    return "closed";
}

inline fn is_open(m: Mutex&) -> bool {
    return m.id != 0;
}

inline fn open_mutex() -> Mutex {
    let c = channel::open<i64>(1);
    if channel::try_send(c, 1) != 1 { channel::release(c); return Mutex { .. }; }
    return Mutex { id: c.id };
}

inline fn is_locked(m: Mutex) -> bool {
    if m.id == 0 { return false; }
    let ch = channel::Channel<i64> { id: m.id };
    if channel::is_closed(ch) { return false; }
    return channel::len(ch) == 0;
}

// Returns 0=acquired, 2=busy, 1=closed.
inline fn try_lock(m: Mutex) -> i64 {
    if m.id == 0 { return 1; }
    let ch = channel::Channel<i64> { id: m.id };
    let _, rc = channel::try_recv(ch);
    if rc == 1 { return 0; }
    return if rc == 0 { 2 } else { 1 };
}

inline fn unlock(m: Mutex) -> bool {
    if m.id == 0 { return false; }
    let ch = channel::Channel<i64> { id: m.id };
    if channel::is_closed(ch) || channel::len(ch) != 0 { return false; }
    return channel::try_send(ch, 1) == 1;
}

// The lazy body runs only while this task owns the sole permit.
async fn lock_guard(m: Mutex, body: task<i64>, wait: bool = true) -> Result {
    if m.id == 0 { body.cancel(); return Result { .. }; }
    let ch = channel::Channel<i64> { id: m.id };
    if wait {
        let ticket, ok = await channel::recv_async(ch);
        if !ok { body.cancel(); return Result { .. }; }
    } else {
        let ticket, rc = channel::try_recv(ch);
        if rc != 1 { body.cancel(); return Result { status: if rc == 0 { 2 } else { 1 }, .. }; }
    }
    defer { channel::try_send(ch, 1); }
    let value = await body;
    return Result { status: 0, value: value };
}

inline fn close_mutex(m: Mutex&) -> bool {
    if m.id == 0 { return false; }
    let ch = channel::Channel<i64> { id: m.id };
    if channel::len(ch) != 1 { return false; }
    channel::close(ch);
    channel::release(ch);
    m.id = 0;
    return true;
}

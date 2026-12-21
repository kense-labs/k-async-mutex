# async_mutex API

Namespace: `async_mutex`

## Types

- `struct Mutex` — Channel-backed async mutual exclusion handle.
- `struct Result` — Outcome of `lock_guard` (`status`: `0` ok, `1` closed, `2` busy; `value`).

## Functions

- `mutex_diagnostic(rc: i64) -> const u8[:]` — Human-readable diagnostic for status codes.
- `is_open(m: Mutex&) -> bool` — Return `true` if the mutex handle is open.
- `open_mutex() -> Mutex` — Create a new unlocked mutex.
- `is_locked(m: Mutex) -> bool` — Non-blocking check whether the mutex is currently held.
- `try_lock(m: Mutex) -> i64` — Non-blocking lock attempt (`0` acquired, `2` busy, `1` closed).
- `unlock(m: Mutex) -> bool` — Release a held mutex permit.
- `lock_guard(m: Mutex, body: task<i64>, wait: bool = true) -> Result` (async) — Acquire the mutex, execute `body`, and automatically release on completion or cancellation.
- `close_mutex(m: Mutex&) -> bool` — Close and release an unlocked mutex.

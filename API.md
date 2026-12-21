# async_scope API

Namespace: `async_scope`

## Structured Results

- `struct Results` — Fixed 3-slot task result container with one-shot delivery tracking.
- `gather(a: task<i64>, b: task<i64>, c: task<i64>) -> Results` (async) — Await all three tasks.
- `join_all(a: task<i64>, b: task<i64>, c: task<i64>, ms: i64) -> Results` (async) — Await all three tasks with timeout.
- `scope_diagnostic(r: Results&, i: i64) -> const u8[:]` — Return diagnostic message for slot `i`, or `""` if available.
- `take(r: Results&, i: i64) -> i64, bool` — Take result `i` once.
- `remaining(r: Results&) -> i64` — Return the number of untaken ready results.

## ErrGroup

- `struct ErrGroup` — Bounded concurrency group with first-error retention and cancellation.
- `eg_init(limit: i64) -> ErrGroup` — Initialize with optional concurrency limit (`0` = unlimited).
- `eg_try_go(g: ErrGroup&) -> bool` — Reserve a slot for a new task.
- `eg_finish(g: ErrGroup&, rc: i64) -> bool` — Mark a task finished with exit/error code `rc`.
- `eg_cancel(g: ErrGroup&, err: i64) -> bool` — Cancel the group and record `err` if no error is set yet.
- `eg_is_canceled(g: ErrGroup&) -> bool` — Check whether the group has been canceled.
- `eg_active(g: ErrGroup&) -> i64` — Return the count of currently active tasks.
- `eg_wait(g: ErrGroup&, err_out: i64&) -> bool` — Finalize the group once `active == 0` and write the first error.

## SingleFlight

- `struct SingleFlight` — Coalesce duplicate in-flight requests by key (up to 32 concurrent keys).
- `sf_reset(sf: SingleFlight&)` — Reset all slots for reuse.
- `sf_in_flight(sf: SingleFlight&) -> i64` — Return the number of active flights.
- `sf_enter(sf: SingleFlight&, key: const u8[:], call_id_out: i64&) -> i64` — Enter as leader (`1`), shared waiter (`2`), or `-1` on invalid/full.
- `sf_complete(sf: SingleFlight&, call_id: i64, waiters_out: i64&) -> bool` — Complete a flight and report total waiters.
- `sf_forget(sf: SingleFlight&, key: const u8[:]) -> bool` — Detach a key so subsequent callers start a new leader flight.

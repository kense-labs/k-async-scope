namespace async_scope;

import std;
import tasks;

struct Results { values: i64[3] = [0; 3], ready: bool = false, taken: bool[3] = [false; 3] }
async fn gather(a: task<i64>, b: task<i64>, c: task<i64>) -> Results {
    let x, y, z = await tasks::join3(a, b, c);
    return Results { [x, y, z], true, .. };
}
async fn join_all(a: task<i64>, b: task<i64>, c: task<i64>, ms: i64) -> Results {
    let r, ok = await tasks::timeout(gather(a, b, c), max(ms, 0));
    if !ok { return Results { .. }; } return r;
}
inline fn scope_diagnostic(r: Results&, i: i64) -> const u8[:] {
    if !r.ready || i < 0 || i >= 3 { return "not available"; }
    if r.taken[i] { return "already delivered"; } return "";
}
inline fn take(r: Results&, i: i64) -> i64, bool {
    if scope_diagnostic(r, i).len != 0 { return 0, false; }
    r.taken[i] = true; return r.values[i], true;
}
inline fn remaining(r: Results&) -> i64 {
    if !r.ready { return 0; }
    var c = 0;
    for i in 3 { if !r.taken[i] { c += 1; } }
    return c;
}

// ErrGroup (golang.org/x/sync/errgroup): bounded concurrency + first-error cancellation.
struct ErrGroup {
    limit:     i64  = 0,
    active:    i64  = 0,
    first_err: i64  = 0,
    canceled:  bool = false,
    done:      bool = false,
}
inline fn eg_init(limit: i64) -> ErrGroup {
    return ErrGroup { limit: if limit < 0 { 0 } else { limit }, .. };
}
inline fn eg_try_go(g: ErrGroup&) -> bool {
    if g.done { return false; }
    if g.limit > 0 && g.active >= g.limit { return false; }
    g.active += 1;
    return true;
}
inline fn eg_finish(g: ErrGroup&, rc: i64) -> bool {
    if g.active <= 0 { return false; }
    g.active -= 1;
    if rc != 0 && g.first_err == 0 { g.first_err = rc; g.canceled = true; }
    return true;
}
inline fn eg_cancel(g: ErrGroup&, err: i64) -> bool {
    if g.done { return false; }
    if err != 0 && g.first_err == 0 { g.first_err = err; }
    g.canceled = true;
    return true;
}
inline fn eg_is_canceled(g: ErrGroup&) -> bool {
    return g.canceled;
}
inline fn eg_active(g: ErrGroup&) -> i64 {
    return g.active;
}
inline fn eg_wait(g: ErrGroup&, err_out: i64&) -> bool {
    if g.active != 0 { return false; }
    g.done = true;
    err_out = g.first_err;
    return true;
}

// SingleFlight (golang.org/x/sync/singleflight): coalesce duplicate in-flight keys.
struct FlightSlot {
    active:   bool      = false,
    detached: bool      = false,
    call_id:  i64       = 0,
    waiters:  i64       = 0,
    key:      u8[..128] = "",
}
struct SingleFlight {
    slots:   FlightSlot[32] = [FlightSlot { .. }; 32],
    next_id: i64            = 1,
}
inline fn sf_reset(sf: SingleFlight&) {
    for i in 32 {
        sf.slots[i].active = false;
    }
    sf.next_id = 1;
}
inline fn sf_in_flight(sf: SingleFlight&) -> i64 {
    var c = 0;
    for i in 32 {
        if sf.slots[i].active { c += 1; }
    }
    return c;
}
// Returns: 1=LEADER, 2=SHARED, -1=invalid or full.
inline fn sf_enter(sf: SingleFlight&, key: const u8[:], call_id_out: i64&) -> i64 {
    if key.len == 0 || key.len > 128 { return -1; }
    var free_idx: i64 = -1;
    for i in 32 {
        if sf.slots[i].active {
            if !sf.slots[i].detached && sf.slots[i].key[..] == key {
                sf.slots[i].waiters += 1;
                call_id_out = sf.slots[i].call_id;
                return 2;
            }
        } else if free_idx < 0 {
            free_idx = i;
        }
    }
    if free_idx < 0 { return -1; }
    let cid = sf.next_id;
    sf.next_id += 1;
    sf.slots[free_idx].active = true;
    sf.slots[free_idx].detached = false;
    sf.slots[free_idx].call_id = cid;
    sf.slots[free_idx].waiters = 1;
    sf.slots[free_idx].key = key;
    call_id_out = cid;
    return 1;
}
inline fn sf_complete(sf: SingleFlight&, call_id: i64, waiters_out: i64&) -> bool {
    if call_id <= 0 { return false; }
    for i in 32 {
        if sf.slots[i].active && sf.slots[i].call_id == call_id {
            waiters_out = sf.slots[i].waiters;
            sf.slots[i].active = false;
            return true;
        }
    }
    return false;
}
inline fn sf_forget(sf: SingleFlight&, key: const u8[:]) -> bool {
    if key.len == 0 || key.len > 128 { return false; }
    for i in 32 {
        if sf.slots[i].active && !sf.slots[i].detached && sf.slots[i].key[..] == key {
            sf.slots[i].detached = true;
            return true;
        }
    }
    return false;
}

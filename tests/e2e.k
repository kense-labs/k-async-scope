import std;
import async_scope from "..";
import os;
async fn job(x: i64, ms: i64) -> i64 { let _ = await delay_ms(ms); return x; }

async fn main() {
    var r = await async_scope::join_all(job(3, 0), job(2, 12), job(1, 3), 1000);
    assert(async_scope::remaining(r) == 3);
    for i in 3 { let v, ok = async_scope::take(r, i); assert(ok && v == 3 - i); }
    assert(async_scope::remaining(r) == 0);
    var t = await async_scope::join_all(job(9, 0), job(8, 200), job(7, 200), 5);
    assert(async_scope::remaining(t) == 0);
    let v, ok = async_scope::take(t, 0); assert(!ok);
    // ErrGroup checks: bounded limit, first-error retention, cancel, wait gating.
    var g = async_scope::eg_init(2);
    assert(async_scope::eg_try_go(g) && async_scope::eg_try_go(g) && !async_scope::eg_try_go(g));
    assert(async_scope::eg_active(g) == 2 && !async_scope::eg_is_canceled(g));
    var err: i64 = 0;
    assert(!async_scope::eg_wait(g, err));
    assert(async_scope::eg_finish(g, 11) && async_scope::eg_is_canceled(g) && async_scope::eg_finish(g, 22));
    assert(async_scope::eg_active(g) == 0);
    assert(async_scope::eg_wait(g, err) && err == 11 && !async_scope::eg_try_go(g) && !async_scope::eg_cancel(g, 99));
    var g2 = async_scope::eg_init(0);
    assert(async_scope::eg_cancel(g2, 42) && async_scope::eg_is_canceled(g2));
    assert(async_scope::eg_wait(g2, err) && err == 42);
    // SingleFlight checks: leader/shared coalescing, forget detachment, completion, in_flight, reset.
    var sf = async_scope::SingleFlight { .. };
    var c1: i64 = 0; var c2: i64 = 0; var c3: i64 = 0; var w: i64 = 0;
    assert(async_scope::sf_in_flight(sf) == 0);
    assert(async_scope::sf_enter(sf, "manifest/a", c1) == 1 && async_scope::sf_in_flight(sf) == 1);
    assert(async_scope::sf_enter(sf, "manifest/a", c2) == 2 && c2 == c1);
    assert(async_scope::sf_forget(sf, "manifest/a"));
    assert(async_scope::sf_enter(sf, "manifest/a", c3) == 1 && c3 != c1 && async_scope::sf_in_flight(sf) == 2);
    assert(async_scope::sf_complete(sf, c1, w) && w == 2);
    assert(async_scope::sf_complete(sf, c3, w) && w == 1 && async_scope::sf_in_flight(sf) == 0);
    assert(!async_scope::sf_complete(sf, 999999, w) && !async_scope::sf_forget(sf, "missing"));
    var full = async_scope::SingleFlight { .. }; var cid: i64 = 0;
    for i in 32 { assert(async_scope::sf_enter(full, str("k", i), cid) == 1); }
    assert(async_scope::sf_enter(full, "k32", cid) == -1 && async_scope::sf_in_flight(full) == 32);
    async_scope::sf_reset(full);
    assert(async_scope::sf_in_flight(full) == 0 && async_scope::sf_enter(full, "k0", cid) == 1);
    print("E2E OK");
}

import std;
import async_scope from "..";
import os;
async fn job(x: i64, ms: i64) -> i64 { let _ = await delay_ms(ms); return x; }

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    for i in 48 { let mask = i / 6; let idx = i % 6 - 1;
        var r = async_scope::Results { [1, 2, 3], i % 6 != 5, .. };
        for k in 3 { r.taken[k] = (mask & (1 << k)) != 0; }
        let x, ok = async_scope::take(r, idx);
        let expected = idx >= 0 && idx < 3 && (mask & (1 << idx)) == 0;
        let y, again = async_scope::take(r, idx);
        var valid = !again && (!ok || x == idx + 1);
        for k in 3 { valid = valid && r.taken[k] == ((mask & (1 << k)) != 0 || (k == idx && expected)); }
        law(i, expected, ok, valid); }

    var idx = 48;
    // 48..95 (48): ErrGroup limit, first-error preservation, cancellation, wait, post-wait rejection.
    let errs = [0, 7, 19];
    for lim_i in 2 { for e1 in 3 { for e2 in 3 { for post_go in 2 {
        if idx >= 84 { break; }
        let lim = if lim_i == 0 { 0 } else { 2 };
        var g = async_scope::eg_init(lim);
        let g1 = async_scope::eg_try_go(g);
        let g2 = async_scope::eg_try_go(g);
        let g3 = async_scope::eg_try_go(g);
        let want_g3 = lim == 0;
        let f1 = async_scope::eg_finish(g, errs[e1]);
        let f2 = async_scope::eg_finish(g, errs[e2]);
        let f3 = if want_g3 { async_scope::eg_finish(g, 0) } else { !async_scope::eg_finish(g, 0) };
        var out_err: i64 = -1;
        let w = async_scope::eg_wait(g, out_err);
        let want_err = if errs[e1] != 0 { errs[e1] } else { errs[e2] };
        let after = if post_go == 1 { !async_scope::eg_try_go(g) } else { true };
        law(idx, true, g1 && g2 && g3 == want_g3 && f1 && f2 && f3 && w, out_err == want_err && g.canceled == (want_err != 0) && after);
        idx += 1;
    } } } }
    // 84..95 (12): ErrGroup wait while active rejected & extra finish rejected.
    for i in 12 {
        var g = async_scope::eg_init(i % 3);
        let _ = async_scope::eg_try_go(g);
        var e: i64 = 99;
        let bad_wait = async_scope::eg_wait(g, e);
        let _ = async_scope::eg_finish(g, if i % 2 == 0 { 5 } else { 0 });
        let bad_fin = async_scope::eg_finish(g, 1);
        let ok_wait = async_scope::eg_wait(g, e);
        law(idx, true, !bad_wait && !bad_fin && ok_wait, e == (if i % 2 == 0 { 5 } else { 0 }));
        idx += 1;
    }

    // 96..143 (48): SingleFlight leader/shared coalescing, forget, completion, invalid keys.
    for mode in 6 { for k in 8 {
        var sf = async_scope::SingleFlight { .. };
        var c1: i64 = 0; var c2: i64 = 0; var c3: i64 = 0; var w: i64 = 0;
        let key = str("k", k);
        if mode == 0 {
            let r1 = async_scope::sf_enter(sf, key, c1);
            let r2 = async_scope::sf_enter(sf, key, c2);
            let done = async_scope::sf_complete(sf, c1, w);
            law(idx, true, r1 == 1 && r2 == 2 && done, c1 == c2 && w == 2);
        } else if mode == 1 {
            let r1 = async_scope::sf_enter(sf, key, c1);
            let fg = async_scope::sf_forget(sf, key);
            let r2 = async_scope::sf_enter(sf, key, c2);
            let d1 = async_scope::sf_complete(sf, c1, w);
            var w2: i64 = 0;
            let d2 = async_scope::sf_complete(sf, c2, w2);
            law(idx, true, r1 == 1 && fg && r2 == 1 && d1 && d2, c1 != c2 && w == 1 && w2 == 1);
        } else if mode == 2 {
            let r1 = async_scope::sf_enter(sf, key, c1);
            let r2 = async_scope::sf_enter(sf, str("other", k), c2);
            let d1 = async_scope::sf_complete(sf, c1, w);
            var w2: i64 = 0;
            let d2 = async_scope::sf_complete(sf, c2, w2);
            law(idx, true, r1 == 1 && r2 == 1 && d1 && d2, c1 != c2 && w == 1 && w2 == 1);
        } else if mode == 3 {
            let r1 = async_scope::sf_enter(sf, key, c1);
            let d1 = async_scope::sf_complete(sf, c1, w);
            let d2 = async_scope::sf_complete(sf, c1, w);
            let r2 = async_scope::sf_enter(sf, key, c2);
            law(idx, true, r1 == 1 && d1 && !d2 && r2 == 1, c2 != c1);
        } else if mode == 4 {
            // Multiple shared waiters accumulate exact count.
            let r1 = async_scope::sf_enter(sf, key, c1);
            var all_shared = true;
            for j in k { let rj = async_scope::sf_enter(sf, key, c2); if rj != 2 || c2 != c1 { all_shared = false; } }
            let d1 = async_scope::sf_complete(sf, c1, w);
            law(idx, true, r1 == 1 && all_shared && d1, w == k + 1);
        } else {
            // Invalid empty key, missing forget, invalid complete.
            let bad = if k % 3 == 0 { async_scope::sf_enter(sf, "", c1) == -1 }
                else if k % 3 == 1 { !async_scope::sf_forget(sf, "missing") }
                else { !async_scope::sf_complete(sf, 999, w) };
            law(idx, true, bad, true);
        }
        idx += 1;
    } }
}

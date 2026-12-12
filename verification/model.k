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
}

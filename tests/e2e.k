import std;
import async_scope from "..";
import os;
async fn job(x: i64, ms: i64) -> i64 { let _ = await delay_ms(ms); return x; }

async fn main() {
    var r = await async_scope::join_all(job(3, 0), job(2, 12), job(1, 3), 1000);
    for i in 3 { let v, ok = async_scope::take(r, i); assert(ok && v == 3 - i); }
    var t = await async_scope::join_all(job(9, 0), job(8, 200), job(7, 200), 5); let v, ok = async_scope::take(t, 0); assert(!ok);
    print("E2E OK");
}

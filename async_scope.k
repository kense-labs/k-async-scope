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
fn scope_diagnostic(r: Results&, i: i64) -> const u8[:] {
    if !r.ready || i < 0 || i >= 3 { return "not available"; }
    if r.taken[i] { return "already delivered"; } return "";
}
fn take(r: Results&, i: i64) -> i64, bool {
    if scope_diagnostic(r, i).len != 0 { return 0, false; }
    r.taken[i] = true; return r.values[i], true;
}

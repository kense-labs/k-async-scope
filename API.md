# 结构化任务组接口草案

建议导入名为 `async_scope`。以下为讨论用伪签名，未承诺 K ABI。

```text
join_all(input, options) -> Result
scope_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 任务与调度事件，首个夹具使用「为结构化任务组构造最小有效任务与调度事件，调用 join_all。对照组覆盖一个已完成任务和两个等待任务」 |
| 成功 | 返回完成或取消结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。取消竞争后不得重复通知 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

## ErrGroup 与 SingleFlight（golang.org/x/sync）

- `ErrGroup`：`eg_init(limit)`、`eg_try_go(g)`（遵守并发上限 `limit`，`done` 后拒绝）、`eg_finish(g, rc)`（仅保留首个非零错误并置取消标志）、`eg_wait(g, err_out)`（仅 `active == 0` 时完成并交付首个错误）。
- `SingleFlight`（最多 32 个并发在途键）：`sf_enter(sf, key, call_id)` 对首个调用者返回 `1(LEADER)`、对相同在途键的后续调用者返回 `2(SHARED)` 并复用 `call_id`；`sf_complete(sf, call_id, rc)` 完成在途请求并释放槽位；`sf_forget(sf, key)` 解绑在途键使后续调用启动新请求。

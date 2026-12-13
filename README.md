# k-async-scope

K 语言的结构化任务组库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

三任务结构化等待，按提交顺序返回整数，整体超时后取消。结果只可取走一次。新增面向 `golang.org/x/sync` 的有界 `ErrGroup`（并发上限、首个非零错误保留与取消、等待收尾）与 `SingleFlight`（同键在途合并、等待者计数与 `Forget` 解绑）。未覆盖跨 OS 线程无锁竞争。

## 使用

```k
import async_scope from "kense-labs/k-async-scope@main";
```

[实际接口](async_scope.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为保留原 48 项结果领取组合，新增 48 项 `ErrGroup`（并发限额、双错顺序、等待门控）与 48 项 `SingleFlight`（leader/shared 合并、完成释放与 forget 解绑），共 144 项。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。

# k-async-scope

K 语言的结构化任务组库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

三任务结构化等待，按提交顺序返回整数，整体超时后取消。结果只可取走一次。

## 使用

```k
import async_scope from "kense-labs/k-async-scope@main";
```

[实际接口](async_scope.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为三项完成标记的全部组合及逐项重复领取。异步超时仅做端到端测试。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。

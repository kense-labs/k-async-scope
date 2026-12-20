# k-async-scope

K0142 · 结构化任务组 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

三任务结构化等待，按提交顺序返回整数，整体超时后取消。结果只可取走一次。新增面向 golang.org/x/sync 的有界 ErrGroup（并发上限、首个非零错误保留与取消、等待收尾）与 SingleFlight（同键在途合并、等待者计数与 Forget 解绑）。未覆盖跨 OS 线程无锁竞争。

## 架构与安装

公开接口与实现位于 [`async_scope.k`](async_scope.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import async_scope;`：

```sh
k add kense-labs/k-async-scope --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](async_scope.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：保留原 48 项结果领取组合，新增 48 项 ErrGroup（并发限额、双错顺序、等待门控）与 48 项 SingleFlight（leader/shared 合并、完成释放与 forget 解绑），共 144 项。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。

# 有限域契约验证

- 实现提交 `a86aee0e7d631a3468d43d76c6008636148975ac`，工具 `k v0.2.2-1-gad64ed9-dirty (runtime 2f7840622c2e)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为三任务结构化等待，按提交顺序返回整数，整体超时后取消。结果只可取走一次。新增面向 golang.org/x/sync 的有界 ErrGroup（并发上限、首个非零错误保留与取消、等待收尾）与 SingleFlight（同键在途合并、等待者计数与 Forget 解绑）。未覆盖跨 OS 线程无锁竞争。
- [独立判据及枚举](model.k) 生成 144 个观察值，期望为真的有 108 个，为假的有 36 个。
- 输入边界为保留原 48 项结果领取组合，新增 48 项 ErrGroup（并发限额、双错顺序、等待门控）与 48 项 SingleFlight（leader/shared 合并、完成释放与 forget 解绑），共 144 项。
- 契约文件 SHA-256 为 `786dc62c754edf90e4e3c5e723ec1ffe4c7fdc09f36abc713fde482b56a19869`。

## 结果

```text
states: 287 generated, 144 distinct, 0 left on queue, depth 2
actions (times enabled): Done=143 Evaluate=143
VERDICT: PASS
states: 289 generated, 145 distinct, 0 left on queue, depth 2
actions (times enabled): Done=144 Evaluate=144
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if rc != 0 && g.first_err == 0 { g.first_err = rc; g.canceled = true; }` 改为 `    if rc != 0 { g.first_err = rc; g.canceled = true; }` 后，第 58 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。

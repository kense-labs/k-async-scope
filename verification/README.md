# 有限域契约验证

- 实现提交 `a932f25bd613517732e842b975c29559c2614cb6`，工具 `k v0.2.2-1-gad64ed9-dirty (runtime 2f7840622c2e)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为三任务结构化等待，按提交顺序返回整数，整体超时后取消。结果只可取走一次。
- [独立判据及枚举](model.k) 生成 48 个观察值，期望为真的有 12 个，为假的有 36 个。
- 输入边界为三项完成标记的全部组合及逐项重复领取。异步超时仅做端到端测试。
- 契约文件 SHA-256 为 `7dd1f1a22a2634ce81478c31226556772cb2ca30e1eb000aac51b2d2620722f4`。

## 结果

```text
states: 95 generated, 48 distinct, 0 left on queue, depth 2
actions (times enabled): Done=47 Evaluate=47
VERDICT: PASS
states: 97 generated, 49 distinct, 0 left on queue, depth 2
actions (times enabled): Done=48 Evaluate=48
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if r.taken[i] { return "already delivered"; } return "";` 改为 `    if !r.taken[i] { return "already delivered"; } return "";` 后，第 1 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。

# 结构化任务组设计

## 责任范围

在并发调度场景中处理任务与调度事件，仅负责结构化任务组，向调用方交付完成或取消结果。同领域的其他功能保持独立，见[职责分工](https://github.com/kense-labs/kense/tree/main/ecosystem/tracks/async.md)。

## 技术路径

- 建议采用标准模块扩展。先核对 tasks,channel 已提供的能力，记录可以直接复用的接口和缺口。
- 依赖评审建议为「[k-time-clock](https://github.com/kense-labs/k-time-clock)」。这些引用只用于设计评审，不代表运行时依赖。
- 调用 `join_all` 时的约束为「取消竞争后不得重复通知」。资源的归属、失败后的状态和释放时机须写入实现说明。

## 首版完成条件

提交最小调用示例，独立运行[验收用例](ACCEPTANCE.md)，记录 K 编译器版本、平台和失败输出。完成后在主仓库更新成熟度。

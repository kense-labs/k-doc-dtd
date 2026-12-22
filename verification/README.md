# 有限域契约验证

- 实现提交 `0624e8aaad9a75e025a3cdbb5871bea9ab0ef5d5`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为读取 https://www.w3.org/TR/xml/ 内部子集中的 ELEMENT 和简单内部 ENTITY 声明，返回名称及原始内容范围，检查分组、重复声明、根名和文档闭合。分组上限取调用预算与 128 的较小值。拒绝外部标识符、参数实体和其他声明，不展开自定义实体，不做内容有效性验证。
- [独立判据及枚举](model.k) 生成 101 个观察值，期望为真的有 15 个，为假的有 86 个。
- 输入边界为五种分组深度、五档预算、重复声明与根名错配开关，核对错误优先级、精确位置、声明范围和失败保留。另测序列与选择嵌套、混用分隔符、转义文本、空输入、外部声明拒绝及重放。
- 契约文件 SHA-256 为 `e02a7915ef21e53b495edb62991592311e1aa0ddb5f34e37b77cd833328b179f`。

## 结果

```text
states: 201 generated, 101 distinct, 0 left on queue, depth 2
actions (times enabled): Done=100 Evaluate=100
VERDICT: PASS
states: 203 generated, 102 distinct, 0 left on queue, depth 2
actions (times enabled): Done=101 Evaluate=101
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `d.kind == kind &&` 改为 `d.kind != kind &&` 后，第 0 号观察值出现反例。预期 0，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。

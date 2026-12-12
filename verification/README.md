# 有限域契约验证

- 实现提交 `5dd408494927954062d1922336557f4721145a5b`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为读取 https://www.w3.org/TR/xml/ 内部子集中的 ELEMENT 和简单内部 ENTITY 声明，返回名称及原始内容范围，检查分组、重复声明、根名和文档闭合。分组上限取调用预算与 128 的较小值。拒绝外部标识符、参数实体和其他声明，不展开自定义实体，不做内容有效性验证。
- [独立判据及枚举](model.k) 生成 100 个观察值，期望为真的有 14 个，为假的有 86 个。
- 输入边界为五种分组深度、五档预算、重复声明与根名错配开关，核对错误优先级、精确位置、声明范围和失败保留。另测序列与选择嵌套、混用分隔符、转义文本、空输入、外部声明拒绝及重放。
- 契约文件 SHA-256 为 `34a9434907d1f5ca89f261b7d6d92da1a1b0ced0496d63e74f1e8c72c7818738`。

## 结果

```text
states: 199 generated, 100 distinct, 0 left on queue, depth 2
actions (times enabled): Done=99 Evaluate=99
VERDICT: PASS
states: 201 generated, 101 distinct, 0 left on queue, depth 2
actions (times enabled): Done=100 Evaluate=100
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `d.kind == kind &&` 改为 `d.kind != kind &&` 后，第 0 号观察值出现反例。预期 0，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。

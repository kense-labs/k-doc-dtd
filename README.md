# k-doc-dtd

K0252 · 文档类型读取 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

读取 https://www.w3.org/TR/xml/ 内部子集中的 ELEMENT 和简单内部 ENTITY 声明，返回名称及原始内容范围，检查分组、重复声明、根名和文档闭合。分组上限取调用预算与 128 的较小值。拒绝外部标识符、参数实体和其他声明，不展开自定义实体，不做内容有效性验证。

## 使用与验证

在消费项目运行 `k add kense-labs/k-doc-dtd` 和 `k lock`，然后在源码中使用 `import doc_dtd;`。

[实现](doc_dtd.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

五种分组深度、五档预算、重复声明与根名错配开关，核对错误优先级、精确位置、声明范围和失败保留。另测序列与选择嵌套、混用分隔符、转义文本、空输入、外部声明拒绝及重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。

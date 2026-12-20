# k-doc-dtd

K0252 · 文档类型读取 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

读取 https://www.w3.org/TR/xml/ 内部子集中的 ELEMENT 和简单内部 ENTITY 声明，返回名称及原始内容范围，检查分组、重复声明、根名和文档闭合。分组上限取调用预算与 128 的较小值。拒绝外部标识符、参数实体和其他声明，不展开自定义实体，不做内容有效性验证。

## 架构与安装

根门面 [`doc_dtd.k`](doc_dtd.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import doc_dtd;`：

```sh
k add kense-labs/k-doc-dtd --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](doc_dtd.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：五种分组深度、五档预算、重复声明与根名错配开关，核对错误优先级、精确位置、声明范围和失败保留。另测序列与选择嵌套、混用分隔符、转义文本、空输入、外部声明拒绝及重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。

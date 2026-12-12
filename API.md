# 文档类型读取接口草案

建议导入名为 `doc_dtd`。以下为讨论用伪签名，未承诺 K ABI。

```text
read_declarations(input, options) -> Result
dtd_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 文档内容与解析选项，首个夹具使用「为文档类型读取构造最小有效文档内容与解析选项，调用 read_declarations。对照组覆盖多层节点、空文档和转义字符」 |
| 成功 | 返回节点树或转换结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。非法闭合或重复键必须可定位 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

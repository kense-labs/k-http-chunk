# 分块传输编码接口草案

建议导入名为 `http_chunk`。以下为讨论用伪签名，未承诺 K ABI。

```text
decode_chunk(input, options) -> Result
chunk_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 请求及传输选项，首个夹具使用「为分块传输编码构造最小有效请求及传输选项，调用 decode_chunk。对照组覆盖空正文、多段正文和连续请求」 |
| 成功 | 返回响应或消息状态，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。截断报文不得污染下一个请求 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

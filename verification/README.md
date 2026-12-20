# 有限域契约验证

- 实现提交 `031d5b85dcc00d4bc30cc3733b99ef30bd5dfb41`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RFC 9112 HTTP/1.1 分块传输编码解码：支持块扩展、尾随头部、精确消费边界（不污染管线后续请求）与最大正文预算。
- [独立判据及枚举](model.k) 生成 42 个观察值，期望为真的有 14 个，为假的有 28 个。
- 输入边界为空正文、多块报文、管线余留字节、截断报文与超预算正文。
- 契约文件 SHA-256 为 `b16d06b7522871386473a657080531f01ad8627244154ffa4166e0102df3d6df`。

## 结果

```text
states: 83 generated, 42 distinct, 0 left on queue, depth 2
actions (times enabled): Done=41 Evaluate=41
VERDICT: PASS
states: 85 generated, 43 distinct, 0 left on queue, depth 2
actions (times enabled): Done=42 Evaluate=42
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `tmp.len + sz > max_body` 改为 `tmp.len + sz >= max_body` 后，第 9 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。

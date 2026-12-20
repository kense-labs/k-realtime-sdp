# 有限域契约验证

- 实现提交 `f247f27bff6cc8439e3af7990e08e4b010535996`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RFC 4566 SDP 会话描述解析：强制校验 v=0、o=、s= 必填行，统计音视频 m= 媒体段与 ICE/DTLS 属性。
- [独立判据及枚举](model.k) 生成 7 个观察值，期望为真的有 2 个，为假的有 5 个。
- 输入边界为合法音视频 SDP Offer、缺失必填行、非法版本 v=1 与无媒体段组合。
- 契约文件 SHA-256 为 `2baa20d52ba617b1e3b534f9acdab596e13ac4b8178b994926e801b9894a89f4`。

## 结果

```text
states: 13 generated, 7 distinct, 0 left on queue, depth 2
actions (times enabled): Done=6 Evaluate=6
VERDICT: PASS
states: 15 generated, 8 distinct, 0 left on queue, depth 2
actions (times enabled): Done=7 Evaluate=7
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `media_count == 0` 改为 `media_count > 0` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。

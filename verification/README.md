# 有限域契约验证

- 实现提交 `4b35579c77a635837466b5f146e5e561a99d1a49`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为跨平台稳定 64 位指纹 (FarmHash64 风格)，保证字节序无关确定性与种子隔离，支持分段流式哈希校验并拒绝未知算法编号。
- [独立判据及枚举](model.k) 生成 24 个观察值，期望为真的有 6 个，为假的有 18 个。
- 输入边界为覆盖合法/非法算法编号、空输入、短输入、跨块输入及单字节翻转雪崩校验共 32 组样本。
- 契约文件 SHA-256 为 `f9d421bad66c5b1421e37450f28bda86880783b3c8300bec3106354740419922`。

## 结果

```text
states: 47 generated, 24 distinct, 0 left on queue, depth 2
actions (times enabled): Done=23 Evaluate=23
VERDICT: PASS
states: 49 generated, 25 distinct, 0 left on queue, depth 2
actions (times enabled): Done=24 Evaluate=24
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if alg_id != 64 {` 改为 `if alg_id != 64 && alg_id != 32 {` 后，第 6 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。

# 有限域契约验证

- 实现提交 `8eb87d83a83de068946d5b6932154fafce0740b8`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为用单容量通道管理唯一许可，异步等待或立即尝试进入，持有期间执行延迟启动的 i64 任务。正常返回和任务取消通过 defer 归还许可。由所有者在等待者排空后关闭，未验证公平性、递归加锁、外部修改通道或跨线程关闭竞争。
- [独立判据及枚举](model.k) 生成 128 个观察值，期望为真的有 32 个，为假的有 96 个。
- 输入边界为开放或已关闭、许可可用或由测试持有、32 个结果值，核对立即尝试的状态、任务是否运行、返回值和许可数量。端到端另测持锁时取消、三个并发任务的进入退出日志与重复关闭。
- 契约文件 SHA-256 为 `7c550a4cf541645c8c5747882672563dc6f90c57da957023efb0c855d5959e03`。

## 结果

```text
states: 255 generated, 128 distinct, 0 left on queue, depth 2
actions (times enabled): Done=127 Evaluate=127
VERDICT: PASS
states: 257 generated, 129 distinct, 0 left on queue, depth 2
actions (times enabled): Done=128 Evaluate=128
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if rc != 1` 改为 `if rc < 0` 后，第 32 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。

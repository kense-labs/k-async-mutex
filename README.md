# k-async-mutex

K0149 · 互斥保护 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

用单容量通道管理唯一许可，异步等待或立即尝试进入，持有期间执行延迟启动的 i64 任务。正常返回和任务取消通过 defer 归还许可。由所有者在等待者排空后关闭，未验证公平性、递归加锁、外部修改通道或跨线程关闭竞争。

## 使用与验证

在消费项目运行 `k add kense-labs/k-async-mutex` 和 `k lock`，然后在源码中使用 `import async_mutex;`。

[实现](async_mutex.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

开放或已关闭、许可可用或由测试持有、32 个结果值，核对立即尝试的状态、任务是否运行、返回值和许可数量。端到端另测持锁时取消、三个并发任务的进入退出日志与重复关闭。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。

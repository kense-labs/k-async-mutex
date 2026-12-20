# k-async-mutex

K0149 · 互斥保护 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

用单容量通道管理唯一许可，异步等待或立即尝试进入，持有期间执行延迟启动的 i64 任务。正常返回和任务取消通过 defer 归还许可。由所有者在等待者排空后关闭，未验证公平性、递归加锁、外部修改通道或跨线程关闭竞争。

## 架构与安装

公开接口与实现位于 [`async_mutex.k`](async_mutex.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import async_mutex;`：

```sh
k add kense-labs/k-async-mutex --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](async_mutex.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：开放或已关闭、许可可用或由测试持有、32 个结果值，核对立即尝试的状态、任务是否运行、返回值和许可数量。端到端另测持锁时取消、三个并发任务的进入退出日志与重复关闭。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。

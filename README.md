# k-proc-pidfile

K0133 · 进程标识文件 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

独占进程标识文件锁，拒绝非法 PID 与活跃进程冲突，支持同 PID 幂等重入与死进程陈旧锁接管。

## 架构与安装

根门面 [`proc_pidfile.k`](proc_pidfile.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import proc_pidfile;`：

```sh
k add kense-labs/k-proc-pidfile --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](proc_pidfile.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：锁状态(未锁/活跃锁/陈旧锁)搭配申请 PID -1..3，验证独占冲突拒绝、陈旧锁接管与持有者释放一致性。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。

# 进程标识文件接口草案

建议导入名为 `proc_pidfile`。以下为讨论用伪签名，未承诺 K ABI。

```text
is_locked(pf: PidFile&) -> bool
is_stale(pf: PidFile&) -> bool
is_owner(pf: PidFile&, pid: i64) -> bool
parse_pid(text: const u8[:]) -> i64
format_pid(pid: i64, out: u8[>..]&) -> i64
claim_pid(pf: PidFile&, pid: i64) -> i64
mark_owner_dead(pf: PidFile&)
release_pid(pf: PidFile&, pid: i64) -> i64
pidfile_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 进程描述与事件，首个夹具使用「为进程标识文件构造最小有效进程描述与事件，调用 claim_pid。对照组覆盖正常退出和超时子进程」 |
| 成功 | 返回进程状态快照，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。禁止重复回收或泄漏描述符 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

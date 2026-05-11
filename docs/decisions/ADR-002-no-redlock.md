# ADR-002: 分布式锁不使用 Redlock

- **Status**: Accepted
- **Date**: 2026-05-11
- **Deciders**: 架构组
- **Affected Services**: 全部（通过 `pkg/lock`）

---

## Context

FanChat 多处使用分布式锁：建群防重、好友关系一致、定时任务互斥等。业界常见方案有：

1. **单 Redis + SETNX**：简单高效，但主从切换窗口内可能双持。
2. **Redlock**（Martin Kleppmann 争议点）：跨多个独立 Redis 实例，抗单点。
3. **基于 etcd/ZooKeeper**：强一致但 QPS 受限。

## Decision

选用 **单 Redis Cluster + Lua 原子 SETNX + 看门狗自动续期 + 可重入**。

实现位于 `pkg/lock/`：

- `Acquire(ctx, key, opts)`：Lua 脚本保证 SETNX + EXPIRE 原子性。
- 看门狗：独立 goroutine 每 1/3 TTL 续期，直到 context 取消或 `Release`。
- 可重入：Value 存储 `{holder_id}:{reentry_count}`。
- TTL 默认 30s。

## Alternatives Considered

- **Redlock**：
  - 优点：主从切换下更安全。
  - 缺点：延迟加倍、实现复杂度高、Kleppmann 论文指出存在时钟漂移风险。
  - 1w 规模 + Redis Cluster 本身已足够可靠，主从切换窗口 < 秒级，对业务影响有限。
- **etcd 分布式锁**：
  - 优点：线性一致。
  - 缺点：单次加锁 10ms+，不适合高频场景（如 msg 幂等兜底锁）。
- **单 Redis Cluster + Lua + 看门狗（选中）**：
  - 优点：延迟低、实现清晰、工程上足够。
  - 缺点：极端主从切换可能双持 —— 用**业务幂等层**兜底，不依赖锁本身的强一致。

## Consequences

- ✅ 延迟低，适合 IM 高频场景。
- ✅ 面试可讲清楚"为什么不用 Redlock" —— 展示判断力。
- ⚠️ 任何使用分布式锁的业务路径必须自行实现幂等兜底（也是本项目重点之一）。
- ⚠️ 看门狗 goroutine 必须随 context 取消而终止，禁止泄漏。

## References

- Martin Kleppmann, "How to do distributed locking"
- Redis 官方 Redlock 文档
- `CLAUDE.md §3.2` 分布式锁实现基线

# ADR-001: 微服务拆分与所有权

- **Status**: Accepted
- **Date**: 2026-05-11
- **Deciders**: 架构组
- **Affected Services**: 全部

---

## Context

FanChat 采用多 Agent 并行开发模式。若不事先明确服务边界与所有权，会出现：

1. 多 Agent 修改同一目录导致合并冲突。
2. 服务之间通过 `internal/*` 直接 import，耦合失控。
3. 重复造轮子（每个服务各写一套 Kafka 生产者）。

## Decision

1. **按业务域 + 读写分离**拆分微服务，见 `docs/arch.md §2`。
2. 每个服务有唯一 **Owner Agent**，见 `CLAUDE.md §2.1`。
3. 服务间通信 **仅** 通过 `api/*/v1/*.proto` 生成的 gRPC 接口，不得 `import` 对方 `internal/`。
4. 跨服务共享代码放在 `pkg/*`，修改需走 ADR。
5. 异步事件走 Kafka，不允许业务服务互相写对方的 DB/Redis。

## Alternatives Considered

- **按 CRUD 拆分（user-read / user-write）**：过早优化，1w 规模用不上，放弃。
- **单体 Monolith**：与项目「练生产级微服务」的目标不符，放弃。
- **Monorepo + 按业务域拆**（选中）：兼顾协作效率与练手目标。

## Consequences

- ✅ 多 Agent 可按服务并行；冲突面最小化。
- ✅ proto 变更成为显式契约，必须审阅。
- ⚠️ 服务间调用链变长，必须有链路追踪（OpenTelemetry）。
- ⚠️ 公共库变更影响面大，需 ADR 把关。

## References

- `CLAUDE.md §2` 服务所有权表
- `docs/arch.md §2` 服务清单

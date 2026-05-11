# Architecture Decision Records (ADR)

每一次影响架构的决策都在此留痕，便于后续所有 Agent 理解"为什么这么做"。

## 编写规则

1. 文件命名：`ADR-{三位数字}-{kebab-case-title}.md`（例：`ADR-001-microservice-split.md`）。
2. 一份 ADR 一个决策，保持原子性。
3. 一旦合并 **不删除，不改写**；若被推翻，新增一份 ADR 在 `Status` 标注为 `Superseded by ADR-XXX`。
4. 新 Agent 开工前应扫一遍目录，对你所负责模块相关的 ADR 必须读完。

## 模板

参见 [`TEMPLATE.md`](TEMPLATE.md)。

## 索引

| ID | 标题 | 状态 |
|---|---|---|
| ADR-001 | 微服务拆分与所有权 | Draft |
| ADR-002 | 分布式锁方案（不使用 Redlock） | Draft |
| ADR-003 | Redis 缓存设计 | TBD |
| ADR-004 | 幂等实现 | TBD |
| ADR-005 | 消息顺序性保证 | TBD |
| ADR-006 | 缓存一致性（Canal + Kafka） | TBD |

（实现 Agent 在首个 PR 中补全对应 ADR。）

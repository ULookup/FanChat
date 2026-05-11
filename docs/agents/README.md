# Agent 登记册

> 多 Agent 并行协作时，每位 Agent 开工前在本目录登记一份个人档案。

## 登记规则

1. 文件命名：`{role}.md`，例如 `msg-engineer.md`、`gateway-engineer.md`。
2. 内容参考 [`TEMPLATE.md`](TEMPLATE.md)。
3. 更新频率：
   - 领取新任务 → 更新 `Current Task`
   - 完成任务 → 追加到 `Completed`
   - 遇到阻塞 → 写入 `Blocked`，并 @ 相关 Agent
4. 修改自己档案时**不要改别人的档案**，避免竞态。

## 活跃 Agent 一览

| Role | Owner Service | Agent ID | 当前任务 | 状态 |
|---|---|---|---|---|
| — | — | — | — | — |

> 实际上岗后由各 Agent 自行登记后，由调度者（人或主 Agent）更新此表。

## 推荐的角色与对应服务

| Role | 主要服务 | 公共库涉及 |
|---|---|---|
| scaffold-engineer | `pkg/*`, `go.work`, `Makefile`, `deploy/compose` | 所有 pkg |
| gateway-engineer | `gateway-ws`, `gateway-api` | mq, trace |
| auth-engineer | `auth-service`, `user-service` | cache, errs |
| relation-engineer | `friend-service`, `group-service` | lock, cache |
| msg-engineer ⭐ | `msg-service` | idgen, sharding, idempotent |
| delivery-engineer ⭐ | `msg-router`, `presence-service` | mq, cache |
| search-engineer | `search-service`, sync-worker | mq |
| media-engineer | `media-service` | — |
| sre-engineer | `deploy/k8s`, 可观测 | trace |

⭐ 标注的是核心路径，建议优先由最资深的 Agent 接手。

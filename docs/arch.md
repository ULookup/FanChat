# FanChat 架构文档

> 本文档是所有微服务/Agent 的共同事实源。任何架构级变更必须先在 `docs/decisions/` 下写 ADR，再更新本文。

---

## 1. 总体架构

```
┌────────────────────────────────────────────────────────────────┐
│                       Client (Web / Mobile)                    │
└──────────────────────────┬─────────────────────────────────────┘
                           │ HTTPS / WSS
                   ┌───────▼────────┐
                   │  Ingress / LB  │
                   └───┬────────┬───┘
                       │        │
          ┌────────────▼──┐ ┌───▼──────────┐
          │  gateway-ws   │ │ gateway-api  │
          └──────┬────────┘ └──────┬───────┘
                 │        gRPC     │
   ┌─────────────▼─────────────────▼──────────────────────┐
   │                  Business Services                   │
   │ user · auth · friend · group · msg · msg-router ·    │
   │ presence · media · search · notice · signal(P2)      │
   └──┬──────────────┬────────────────┬──────────────┬────┘
      │              │                │              │
  ┌───▼──┐      ┌────▼──────┐   ┌─────▼──────┐  ┌────▼───┐
  │MySQL │      │   Redis   │   │   Kafka    │  │  ES    │
  └───┬──┘      └───────────┘   └─────┬──────┘  └────▲───┘
      │                               │              │
      │ binlog                  ┌─────▼──────┐       │
      └────────────────────────►│   Canal    ├───────┘
                                └────────────┘
                             (binlog.sync 同步链路)
```

- **接入层**：长连走 `gateway-ws`，短连走 `gateway-api`（由 grpc-gateway 反射生成）。
- **业务层**：按业务域拆分微服务，彼此仅通过 gRPC 同步调用；异步事件走 Kafka。
- **数据层**：MySQL 为 SoT；Redis 缓存热数据；Kafka 承担解耦与顺序流；ES 做搜索。
- **同步链路**：MySQL Binlog → Canal → Kafka → `sync-worker` → Redis/ES，实现最终一致。

---

## 2. 微服务清单

| 服务 | 职责 | 状态 | 对外端口 | 内部 gRPC |
|---|---|---|---|---|
| `gateway-ws` | WebSocket 长连接、下行推送 | 有状态 | 8001 | — |
| `gateway-api` | HTTP/REST 对外网关 | 无状态 | 8000 | — |
| `user-service` | 账号、资料、组织 | 无状态 | — | 9001 |
| `auth-service` | 登录、Token、设备 | 无状态 | — | 9002 |
| `friend-service` | 好友、黑名单 | 无状态 | — | 9003 |
| `group-service` | 群组、成员、角色 | 无状态 | — | 9004 |
| `msg-service` | 消息收发/存储 | 无状态 | — | 9005 |
| `msg-router` | 写扩散投递 | 无状态 | — | 9006 |
| `presence-service` | 在线状态、心跳 | 无状态 | — | 9007 |
| `push-service` | 离线推送（P1） | 无状态 | — | 9008 |
| `media-service` | 富媒体上传 | 无状态 | — | 9009 |
| `search-service` | 搜索 | 无状态 | — | 9010 |
| `notice-service` | 通知、已读 | 无状态 | — | 9011 |
| `signal-service` | 音视频信令（P2） | — | — | 9012 |

---

## 3. 数据模型

### 3.1 MySQL 表

| 表 | 分表策略 | 分表键 |
|---|---|---|
| `user` | 单表 | — |
| `friend` | 单表 | — |
| `group_info` | 单表 | — |
| `group_member` | 单表 | — |
| `conversation` | 单表 | — |
| `read_pointer` | 单表 | — |
| `message_{00..15}` | **16 分表** | `conv_id % 16` |
| `user_msg_inbox_{00..15}` | **16 分表** | `owner_id % 16` |

完整 DDL 见 `scripts/migration/`。

### 3.2 Redis Key 登记表

> **新增 Key 必须在此登记**，否则视为规范外 Key。

| Key 模式 | 类型 | 作用 | TTL |
|---|---|---|---|
| `u:{uid}` | String(PB) | 用户资料 | 30min + 抖动 |
| `u:bf` | Bloom | 用户存在性布隆 | 永久（定期重建） |
| `tok:{token}` | String | Token → uid | 7d 滑动 |
| `conv:list:{uid}` | ZSet | 会话列表 | 1h |
| `conv:unread:{uid}` | Hash | 各会话未读数 | 永久（Redis 为 SoT） |
| `conv:seq:{conv_id}` | String | 会话 seq 生成器 | 永久 |
| `msg:recent:{conv_id}` | ZSet | 最近 500 条消息 | 1h |
| `msg:idem:{client_msg_id}` | String | 消息幂等标记 | 24h |
| `online:{uid}` | String | 在线网关地址 | 心跳续期 |
| `g:members:{gid}` | Set | 群成员 | 10min + 抖动 |
| `g:info:{gid}` | String(PB) | 群信息 | 30min + 抖动 |
| `lock:{biz}:{key}` | String | 分布式锁 | 30s + 看门狗 |

### 3.3 Kafka Topic 登记表

| Topic | 分区 | Key | 生产者 | 消费者 |
|---|---|---|---|---|
| `msg.send` | 16 | `conv_id` | gateway-ws / gateway-api | msg-router |
| `msg.inbox` | 16 | `owner_id` | msg-router | sync-worker |
| `msg.fanout` | 16 | `receiver_uid` | msg-router | gateway-ws |
| `user.event` | 8 | `uid` | user-service | search / notice |
| `group.event` | 8 | `gid` | group-service | search / msg |
| `binlog.sync` | 16 | 表主键 | canal | sync-worker |

---

## 4. 核心链路

### 4.1 消息发送（同会话严格有序）

```
Client
  │ ① WebSocket Send(client_msg_id, conv_id, content)
  ▼
gateway-ws
  │ ② 鉴权 + 基础校验
  │ ③ produce msg.send (partition key = conv_id)
  ▼
Kafka.msg.send[partition = hash(conv_id)]
  │ ④ 单分区串行消费
  ▼
msg-router
  │ ⑤ Redis INCR conv:seq:{conv_id}      —— 生成 seq
  │ ⑥ SETNX msg:idem:{client_msg_id}     —— 幂等预检
  │ ⑦ 写 message_{conv_id%16} (唯一索引 client_msg_id 兜底)
  │ ⑧ 写扩散：对每个接收者 produce msg.inbox (key=owner_id)
  │ ⑨ produce msg.fanout (key=receiver_uid)
  ▼
gateway-ws (订阅 msg.fanout)
  │ ⑩ 按 online:{uid} 路由到对应长连，下发
```

关键技术点：
- ③ + ④：Kafka 分区键保证同 conv 进同分区 → 分区内严格有序。
- ⑤ + ⑥ + ⑦：三层幂等（SETNX → 唯一索引 → UPSERT），无论重试几次结果唯一。
- ⑧：写扩散，直接把 msg_id 推入接收者收件箱。

### 4.2 缓存一致性（会话列表）

```
msg-router 写 message 表
  │
  ▼
MySQL binlog
  │
  ▼
Canal → Kafka.binlog.sync
  │
  ▼
sync-worker (按表主键分区串行)
  │ 更新 conv:list:{uid} ZSet
  │ 删除 conv:list:{uid} 旧缓存（延迟双删兜底）
```

### 4.3 未读数（Redis 为 SoT）

- 所有未读数读/写全走 Redis `HINCRBY conv:unread:{uid} {conv_id} +1`。
- 每 10 分钟批量 dump 到 `read_pointer` 表。
- Redis 崩溃恢复：从 `read_pointer` 重建。

---

## 5. 五大技术重点 —— 实现索引

| 主题 | 实现位置 | 文档 |
|---|---|---|
| Redis 缓存 | `pkg/cache/` | `docs/decisions/ADR-003-cache-design.md` |
| 分布式锁 | `pkg/lock/` | `docs/decisions/ADR-002-no-redlock.md` |
| 幂等 | `pkg/idempotent/` + `msg-service` | `docs/decisions/ADR-004-idempotent.md` |
| 消息顺序 | `pkg/idgen/` + `msg-router` | `docs/decisions/ADR-005-msg-ordering.md` |
| 缓存一致性 | `sync-worker` + Canal | `docs/decisions/ADR-006-consistency.md` |

> ADR 文档由首个实现者同时提交。

---

## 6. 部署拓扑（K8s）

| 组件 | 副本 | HPA | 资源 |
|---|---|---|---|
| gateway-ws | 2+ | CPU 70% | 500m / 1Gi |
| gateway-api | 2+ | CPU 70% | 200m / 256Mi |
| 业务服务 | 2 起 | CPU 70% | 200m / 256Mi |
| MySQL | 1 主 1 从 | — | 2C / 4Gi |
| Redis | Cluster 3 主 3 从 | — | 1C / 1Gi |
| Kafka | 3 节点 | — | 1C / 2Gi |
| ES | 3 节点 | — | 1C / 2Gi |
| etcd | 3 节点 | — | 500m / 512Mi |

Helm Chart 见 `deploy/k8s/`。

---

## 7. 可观测性

- **Metrics**：Prometheus，暴露 `/metrics`，遵循 OpenMetrics 规范。
- **Tracing**：OpenTelemetry + Jaeger，跨服务透传 `traceparent`。
- **Logging**：结构化 JSON 日志，收集至 Loki。
- **告警**：Grafana + Alertmanager，关键告警见 `deploy/k8s/alerts.yaml`。

---

## 8. 变更流程

1. 重大架构变更 → 写 ADR → 评审 → 更新本文对应章节。
2. 新增 Redis Key / Kafka Topic → 登记本文 §3.2 / §3.3。
3. 新增 MySQL 表 → 在 `scripts/migration/` 新增 Up/Down。
4. Proto 接口变更 → 独立 PR，其他服务在下游 PR 中引用。

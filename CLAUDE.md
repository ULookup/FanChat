# CLAUDE.md — FanChat 多 Agent 协作规约

> 这份文档是 **所有 Claude Agent 在本仓库工作时必须遵守的契约**。
> 人类开发者请读 `README.md`；Agent 请以此文件为准。

---

## 0. 项目一句话介绍

**FanChat** 是对标飞书的企业办公 IM，基于 Go 微服务架构，目标规模 1w 在线用户，面向 K8s 生产上线。
重点锤炼：**Redis 缓存设计、分布式锁、接口幂等性、消息顺序性、缓存一致性**。

---

## 1. 技术栈（不要替换，不要引入同类替代品）

| 类别 | 选型 | 备注 |
|---|---|---|
| 语言 | Go 1.22+ | 使用 `go.work` 多模块 |
| RPC | gRPC + Protobuf | 服务间唯一同步通信方式 |
| HTTP 网关 | grpc-gateway | 对外 REST 由 gRPC 反射生成 |
| 长连接 | `github.com/gorilla/websocket` | 自定义 Protobuf 帧 |
| 消息队列 | Kafka (segmentio/kafka-go) | 异步事件 + 消息流 |
| 数据库 | MySQL 8.0 (GORM v2) | user/group 单库；msg 预埋 16 分表 |
| 缓存 | Redis Cluster (go-redis v9) | |
| 搜索 | Elasticsearch 8 | |
| 对象存储 | MinIO (S3 兼容) | |
| 注册/配置 | etcd v3 | K8s 原生友好 |
| Binlog 订阅 | Canal → Kafka | 缓存/ES 最终一致性 |
| 部署 | Kubernetes + Helm | 本地开发用 docker-compose |
| 可观测 | OpenTelemetry + Prometheus + Loki + Jaeger | |

**音视频（signal-service）P2 阶段再做，目前仅保留目录占位。**

---

## 2. 模块划分与 Agent 所有权（⭐并行开发关键）

为避免多 Agent 并行时文件冲突，**每个服务由唯一 Owner Agent 负责**。
跨服务修改必须通过 `api/` 下的 proto 接口，不得跨 `internal/{service}/` 直接 import。

### 2.1 服务清单（可认领）

| 服务 | 目录 | 推荐 Agent 角色 | 依赖 |
|---|---|---|---|
| `gateway-ws` | `app/gateway-ws/` | 长连接网关工程师 | msg, presence, auth |
| `gateway-api` | `app/gateway-api/` | API 网关工程师 | 所有业务服务 |
| `user-service` | `app/user-service/` | 账号/资料工程师 | MySQL, Redis |
| `auth-service` | `app/auth-service/` | 认证工程师 | Redis, user |
| `friend-service` | `app/friend-service/` | 关系链工程师 | user, MySQL |
| `group-service` | `app/group-service/` | 群组工程师 | user, MySQL, Redis |
| `msg-service` | `app/msg-service/` | **核心：消息工程师** | MySQL(分表), Redis, Kafka |
| `msg-router` | `app/msg-router/` | **核心：投递工程师** | Kafka, Redis, gateway-ws |
| `presence-service` | `app/presence-service/` | 在线状态工程师 | Redis |
| `media-service` | `app/media-service/` | 富媒体工程师 | MinIO |
| `search-service` | `app/search-service/` | 搜索工程师 | ES, Kafka |
| `notice-service` | `app/notice-service/` | 通知/已读工程师 | Kafka, Redis |
| `signal-service` | `app/signal-service/` | （P2 占位） | — |

### 2.2 公共库（需协调修改）

`pkg/` 下为跨服务共享库，修改需在 PR 描述中注明受影响服务。
**严禁** Agent 在业务服务里重复造 pkg 里已有的轮子。

| 包 | 职责 | 关键 API |
|---|---|---|
| `pkg/idgen` | Snowflake、会话 seq 生成 | `NewID() int64`, `NextSeq(convID)` |
| `pkg/lock` | 分布式锁（可重入 + 看门狗） | `Acquire`, `Release`, `WithLock` |
| `pkg/cache` | 多级缓存（Caffeine + Redis） | `GetOrLoad`, `Invalidate` |
| `pkg/sharding` | 分表路由 | `MsgTable(convID)`, `InboxTable(uid)` |
| `pkg/idempotent` | 幂等中间件 | `Once(key, fn)` |
| `pkg/mq` | Kafka 生产/消费封装 | `Publish`, `Subscribe` |
| `pkg/trace` | OpenTelemetry 封装 | — |
| `pkg/errs` | 统一错误码 | — |

---

## 3. 五大技术重点 —— 实现基线（不可妥协）

> 这五点是本项目的立身之本，任何 Agent 提交的代码违反下面规则将被拒。

### 3.1 Redis 缓存
- Key 必须遵循 §5 的命名规范，禁止自造前缀。
- **热数据必须设 TTL + 随机抖动**（±10%），避免雪崩。
- 读路径默认走 `pkg/cache.GetOrLoad`，已内置单飞 (singleflight) + 空值缓存 + 布隆过滤器钩子。
- 禁止直接 `redis.Get/Set` 写业务缓存，除非是「以 Redis 为 SoT 的数据」（如未读数、seq）。

### 3.2 分布式锁
- 所有分布式锁必须使用 `pkg/lock`，**禁止裸写 SETNX**。
- 锁 Key 格式固定为 `lock:{biz}:{key}`；默认 TTL 30s，看门狗自动续期。
- 可重入：同 goroutine + 同 key 允许重入（基于 context 注入的持有者 ID）。
- 不使用红锁（Redlock），理由见 `docs/decisions/ADR-002-no-redlock.md`。

### 3.3 幂等
- **所有「写」类 gRPC 接口必须幂等**。
- 消息发送：`(sender_id, client_msg_id)` DB 唯一索引 + Redis SETNX 预检。
- 其他写接口：经过 `pkg/idempotent.Once(key, fn)` 包裹，Key 由业务自定义。
- 客户端重试不应产生重复数据，**这是验收标准**。

### 3.4 消息顺序性
- **同会话严格有序；跨会话不保证**。这是铁律。
- Kafka `msg.send` 分区键 = `conv_id`；`msg.inbox` 分区键 = `owner_id`。
- seq 生成走 `pkg/idgen.NextSeq(convID)`（Redis INCR 实现）。
- 消费端：单分区单 goroutine 串行处理；如需并发，按 `conv_id` hash 到固定 worker。

### 3.5 缓存一致性
- 默认策略：**Cache Aside（先更 DB 后删 Cache）+ 延迟双删**。
- 对「会话列表、群成员、用户资料」等高频数据，**必须接入 Canal → Kafka → sync-worker** 的最终一致性链路。
- 未读数：**以 Redis 为 SoT**，定时批量落库（每 10 min 或关机时）。
- 任何新写入场景必须在 PR 里说明一致性策略。

---

## 4. 代码规范

### 4.1 目录规范（每个服务内部）
```
app/{service}/
├── main.go              # 入口
├── wire.go              # 依赖注入（使用 google/wire）
├── config.yaml          # 默认配置
└── ...
internal/{service}/
├── biz/                 # 业务逻辑（不依赖框架）
├── service/             # gRPC handler（thin layer）
├── dao/                 # 数据访问
├── cache/               # 缓存访问
└── event/               # Kafka producer/consumer
```

### 4.2 命名
- 包名：小写单词，不用复数、不用下划线。
- Proto message：`PascalCase`；field：`snake_case`。
- gRPC 方法：动词开头 `SendMessage`, `GetUser`, `ListGroups`。
- 错误码：参见 `pkg/errs/codes.go`，禁止散落 magic number。

### 4.3 日志
- 统一使用 `log/slog`（Go 标准库）。
- 日志必须携带 `trace_id`、`span_id`（由 `pkg/trace` 注入）。
- `ERROR` 级别必须包含足以复现的上下文（uid、conv_id、req_id）。

### 4.4 测试
- 每个 `biz/` 包必须有单测，覆盖率目标 **70%+**。
- Kafka/Redis/MySQL 集成测试使用 `testcontainers-go`。
- 关键链路（消息发送、幂等、顺序）必须有 E2E 测试。

---

## 5. Key / Topic / 表命名规范（全局统一）

### 5.1 Redis Key
见 `docs/arch.md#redis-key`。新增 Key 前先到该表登记。

### 5.2 Kafka Topic
| Topic | 分区 | Key | 语义 |
|---|---|---|---|
| `msg.send` | 16 | conv_id | 原始消息入口 |
| `msg.inbox` | 16 | owner_id | 写扩散收件箱 |
| `msg.fanout` | 16 | receiver_uid | 下行推送事件 |
| `user.event` | 8 | uid | 用户事件 |
| `group.event` | 8 | gid | 群事件 |
| `binlog.sync` | 16 | 表主键 | Canal 输出 |

新增 Topic 需在 `docs/decisions/` 下写 ADR。

### 5.3 MySQL 表
- 单库表：`user`, `friend`, `group_info`, `group_member`, `conversation`, `read_pointer`。
- 分表：`message_{00..15}`（按 `conv_id % 16`）、`user_msg_inbox_{00..15}`（按 `owner_id % 16`）。
- 所有 `message_*` / `user_msg_inbox_*` 访问必须经过 `pkg/sharding`，**严禁裸 SQL**。

---

## 6. 开发工作流

### 6.1 构建/运行
```bash
make proto            # 生成 proto
make lint             # golangci-lint
make test             # 单元测试
make test-integration # 集成测试（起 testcontainers）
make up               # docker-compose 起依赖
make run.{service}    # 启动单个服务
```

### 6.2 提交规范
- Commit：`feat(msg): 支持撤回消息`、`fix(lock): 修复看门狗泄漏`。
- PR 标题：`[<service>] <动词短语>`。
- PR 必须包含：变更摘要 / 影响范围 / 测试方式 / 是否影响缓存一致性。

### 6.3 多 Agent 并行协作纪律
1. **领取任务前先声明**：在 PR 描述或 commit 里写清「我是 {role} Agent，负责 {service}」。
2. **修改 `pkg/` 必须先开 ADR**：在 `docs/decisions/` 新建一份，其他 Agent 审查后再合并。
3. **不跨服务直接 import** `internal/*`：必须通过 `api/*/v1` proto 调用。
4. **proto 变更作为单独 PR**：其他服务基于 proto 生成桩代码，proto PR 合并后再发依赖 PR。
5. **DB schema 变更走 migration**：放在 `scripts/migration/` 下，Up/Down 必须成对。
6. **Redis Key / Kafka Topic 新增** 在 `docs/arch.md` 表格登记后方可使用。

---

## 7. 禁止事项（硬红线）

- ❌ 引入新的同类中间件（如换成 RabbitMQ / MongoDB / Nacos）。
- ❌ 在业务代码里写 `time.Sleep` 做同步。
- ❌ 把 Goroutine 泄漏到 request 作用域外（必须 `context.Context` 控生命周期）。
- ❌ 用 `panic` 处理可预期错误。
- ❌ 业务服务间直接访问对方的 MySQL/Redis（必须通过 gRPC）。
- ❌ 在 PR 里一次性修改多个服务 + pkg 多个包（拆开提交）。
- ❌ 跳过 CI（`--no-verify`）。
- ❌ 私自扩大 pkg 的公共 API，不加 ADR。

---

## 8. 给 Agent 的起手式

每个 Agent 开工时请：
1. 读完本文件 + `README.md` + `docs/arch.md`。
2. 在 `docs/agents/{role}.md` 登记自己的 Agent 身份、负责模块、当前任务。
3. 拉取最新 `main`，基于 `feat/{service}-{topic}` 分支开工。
4. 有疑问 → 读 `docs/decisions/` 下相关 ADR；没有答案 → 先写 ADR 再动代码。

> **准则**：写的每一行代码都要能回答「这对顺序/幂等/一致性/锁/缓存 五大重点带来了什么」。

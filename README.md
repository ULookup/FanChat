# FanChat

> 一款对标飞书的企业级即时通讯系统 —— 基于 Go 微服务架构，面向 Kubernetes 生产环境。

[![Go](https://img.shields.io/badge/Go-1.22+-00ADD8?logo=go)](https://go.dev)
[![gRPC](https://img.shields.io/badge/gRPC-Protobuf-blue)](https://grpc.io)
[![K8s](https://img.shields.io/badge/Kubernetes-Ready-326CE5?logo=kubernetes)](https://kubernetes.io)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

---

## 项目简介

FanChat 是一个从零设计、用于生产上线的企业 IM 系统，目标规模 **1w 在线用户**。
系统以**微服务 + K8s** 部署，采用 Go + gRPC + Kafka + MySQL + Redis + Elasticsearch 主流技术栈，
重点实践并锤炼以下五大高并发核心能力：

| 技术主题 | 典型落地场景 |
|---|---|
| **Redis 缓存体系** | 会话列表、未读数、用户资料、群成员 —— 多级缓存 + 穿透/击穿/雪崩防护 |
| **分布式锁** | 创建群聊防重、好友双向一致、定时任务互斥 —— 可重入 + 看门狗 |
| **接口幂等性** | 消息发送 `client_msg_id` 三层幂等 —— Redis + 唯一索引 + 状态机 |
| **消息顺序性** | 同会话严格有序 —— Kafka 分区键 + Redis INCR seq + 单分区串行消费 |
| **缓存一致性** | Cache Aside + 延迟双删 + Canal Binlog → Kafka → 异步同步 |

---

## 架构总览

```
               ┌──────────────────────────────────────┐
               │   Client (Web / Mobile / Desktop)    │
               └───────────────┬──────────────────────┘
                               │ WS / HTTPS
               ┌───────────────▼──────────────────────┐
               │         LB (Nginx / Ingress)         │
               └──────┬───────────────┬───────────────┘
                      │               │
           ┌──────────▼──────┐  ┌─────▼──────────┐
           │   gateway-ws    │  │  gateway-api   │
           │ (长连接/推送)    │  │ (REST/grpc-gw) │
           └────────┬────────┘  └────────┬───────┘
                    │         gRPC       │
┌───────────────────▼────────────────────▼────────────────────┐
│                       Business Services                     │
│  user · auth · friend · group · msg · msg-router ·          │
│  presence · media · search · notice · signal(P2)            │
└──────────┬────────────────────┬─────────────────┬───────────┘
           │                    │                 │
      ┌────▼────┐         ┌─────▼─────┐     ┌─────▼──────┐
      │  MySQL  │         │   Redis   │     │   Kafka    │
      │ (分库   │         │  Cluster  │     │  (顺序链)   │
      │  分表)  │         │           │     │            │
      └────┬────┘         └───────────┘     └─────┬──────┘
           │                                      │
           │       ┌───────────┐                  │
           └──────►│   Canal   ├──────────────────┘
                   └───────────┘         binlog.sync
                        │
                   ┌────▼─────┐         ┌──────────┐
                   │ sync-wkr ├────────►│    ES    │
                   └──────────┘         └──────────┘
```

详细架构见 [`docs/arch.md`](docs/arch.md)。

---

## 核心功能

### MVP (M1–M3)
- [x] 账号注册/登录、JWT + 设备管理
- [x] 好友申请 / 黑名单
- [x] 单聊：文本 / 图片 / 文件
- [x] 群聊：建群 / 成员管理 / @
- [x] 会话列表、未读数、消息漫游
- [x] 已读回执、撤回、编辑

### P1 (M4–M5)
- [ ] 全文搜索（消息 / 用户 / 群）
- [ ] 离线推送（APNs / FCM）
- [ ] 多端同步
- [ ] 系统通知、机器人

### P2（规划中）
- [ ] 音视频通话（SFU + 信令）
- [ ] 企业组织架构、权限
- [ ] 端到端加密

---

## 技术栈速览

| 领域 | 选型 |
|---|---|
| 语言 | Go 1.22+ (`go.work` 多模块) |
| RPC | gRPC + Protobuf + grpc-gateway |
| 长连接 | WebSocket (gorilla) + Protobuf 帧 |
| 消息队列 | Kafka (segmentio/kafka-go) |
| 数据库 | MySQL 8.0 (GORM v2，msg 预埋 16 分表) |
| 缓存 | Redis Cluster (go-redis v9) |
| 搜索 | Elasticsearch 8 |
| 对象存储 | MinIO (S3 兼容) |
| 注册/配置 | etcd v3 |
| 同步管道 | Canal → Kafka → sync-worker |
| 部署 | Kubernetes + Helm |
| 可观测 | OpenTelemetry + Prometheus + Loki + Jaeger |

---

## 目录结构

```
fanchat/
├── api/                  # .proto 定义（服务接口 + 对外 API）
├── app/                  # 各微服务入口（main.go）
│   ├── gateway-ws/       # WebSocket 长连接网关
│   ├── gateway-api/      # HTTP/REST 网关
│   ├── user-service/
│   ├── auth-service/
│   ├── friend-service/
│   ├── group-service/
│   ├── msg-service/      # 消息收发/存储（分表路由）
│   ├── msg-router/       # 写扩散投递
│   ├── presence-service/
│   ├── media-service/
│   ├── search-service/
│   ├── notice-service/
│   └── signal-service/   # (P2 占位)
├── internal/             # 每个服务的业务代码（不对外 import）
├── pkg/                  # 跨服务共享库
│   ├── idgen/            # Snowflake + 会话 seq
│   ├── lock/             # 分布式锁 (可重入 + 看门狗)
│   ├── cache/            # 多级缓存
│   ├── sharding/         # 分表路由
│   ├── idempotent/       # 幂等中间件
│   ├── mq/               # Kafka 封装
│   ├── trace/            # OpenTelemetry
│   └── errs/             # 错误码
├── deploy/
│   ├── k8s/              # Helm Chart
│   ├── docker/
│   └── compose/          # 本地开发 docker-compose
├── scripts/
│   ├── migration/        # MySQL schema 迁移
│   └── proto-gen.sh
├── docs/
│   ├── arch.md           # 架构文档
│   ├── api.md            # 对外 API
│   ├── decisions/        # ADR（架构决策记录）
│   └── agents/           # 多 Agent 协作登记
├── go.work
├── Makefile
├── CLAUDE.md             # 多 Agent 协作规约（Agent 必读）
└── README.md
```

---

## 快速开始

### 前置依赖

- Go 1.22+
- Docker + Docker Compose
- `protoc` + `protoc-gen-go` + `protoc-gen-go-grpc`
- Make

### 一键本地启动

```bash
# 1. 克隆仓库
git clone git@github.com:your-org/fanchat.git
cd fanchat

# 2. 起依赖（MySQL/Redis/Kafka/ES/MinIO/etcd）
make up

# 3. 初始化 schema
make migrate

# 4. 生成 proto
make proto

# 5. 构建并运行网关
make run.gateway-api &
make run.gateway-ws &
make run.user-service &
make run.msg-service &
# ... 其他服务

# 6. 打开 Web UI
open http://localhost:8000
```

### 常用命令

```bash
make proto            # 生成 Go proto 代码
make lint             # 运行 golangci-lint
make test             # 单元测试
make test-integration # 集成测试（testcontainers）
make up               # 启动本地依赖
make down             # 停止本地依赖
make run.<service>    # 启动指定服务
make docker.<service> # 构建 Docker 镜像
```

---

## 多 Agent 并行开发

> 本项目规划为 **多 Claude Agent 扮演不同角色并行开发**。
> 所有 Agent 必须先读 [`CLAUDE.md`](CLAUDE.md) —— 那是协作契约。

### Agent 角色分工（节选）

| 角色 | 负责模块 | 核心交付 |
|---|---|---|
| 🧱 **脚手架工程师** | `pkg/*`, `go.work`, `Makefile` | 公共库 + 构建体系 |
| 🔐 **认证工程师** | `auth-service`, `user-service` | 注册/登录/Token |
| 🔗 **关系链工程师** | `friend-service`, `group-service` | 好友/群组 |
| 📨 **消息工程师** | `msg-service` | 收发/存储/分表 ⭐ |
| 🚚 **投递工程师** | `msg-router`, `gateway-ws` | 写扩散/推送 ⭐ |
| 🔍 **搜索工程师** | `search-service` | ES + Canal 同步 |
| 📦 **富媒体工程师** | `media-service` | MinIO 上传 |
| 🏥 **SRE 工程师** | `deploy/`, 可观测 | K8s Helm + 监控 |

详见 [`docs/agents/`](docs/agents/) 与 `CLAUDE.md §2`。

---

## 性能目标

| 指标 | 目标 |
|---|---|
| 同时在线连接 | 1w（单网关 5k+） |
| 单聊消息端到端延迟 P99 | < 200ms |
| 消息吞吐 | 5000 QPS |
| 消息可靠性 | 至少一次 + 客户端幂等去重 |
| 同会话顺序性 | 严格有序 |
| 服务可用性 | 99.9%+ |

---

## 路线图

| 里程碑 | 内容 | 状态 |
|---|---|---|
| **M0** 脚手架 | proto / pkg / docker-compose | 🟡 进行中 |
| **M1** 用户 + 好友 | 注册/登录/关系链 | ⬜ |
| **M2** 单聊 | 收发/历史/幂等/顺序 | ⬜ |
| **M3** 群聊 | 群管/写扩散/读扩散 | ⬜ |
| **M4** 一致性 | Canal + ES | ⬜ |
| **M5** 上线 | K8s / Helm / 监控 | ⬜ |
| **M6** 增强 | 推送/回执/撤回 | ⬜ |
| **P2** 音视频 | SFU + 信令 | ⬜ |

---

## 贡献指南

1. 阅读 [`CLAUDE.md`](CLAUDE.md) 了解协作规约。
2. 查看 [`docs/decisions/`](docs/decisions/) 了解已有架构决策。
3. 新功能请基于 `feat/{service}-{topic}` 分支开发。
4. Commit 风格：`feat(msg): xxx` / `fix(lock): xxx`。
5. PR 必须通过 CI（lint + test + 集成测试）。

---

## License

MIT © FanChat Authors

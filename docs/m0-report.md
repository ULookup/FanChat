# FanChat M0 脚手架交付报告

> 角色：scaffold-engineer Agent
> 日期：2026-05-11
> 里程碑：M0 — 构建体系 + 公共库骨架 + 多服务最小可编译

---

## 1. 交付清单

| 类别 | 数量 | 说明 |
|---|---|---|
| 可编译服务 | **14** | 13 个业务服务 + 1 个 `sync-worker`（Kafka 消费者） |
| `pkg/` 公共模块 | **8** | `cache / errs / idempotent / idgen / lock / mq / sharding / trace` |
| `.proto` 源文件 | **11** | `common / user / auth / friend / group / msg / presence / media / search / notice / ws` |
| 生成的 `.pb.go` + `_grpc.pb.go` | **20** | 由 `make proto`（buf）产出 |
| 生成的 `.pb.gw.go` | **7** | `auth / user / friend / group / msg / media / search`（有 REST 映射的服务） |
| MySQL migration（up/down 成对） | **7 + 7 = 14** | 含 16 张 `message_*` + 16 张 `user_msg_inbox_*` |
| OpenAPI v2 文件 | **11** | 输出到 `docs/openapi/`，按 proto 一一对应 |
| docker-compose 服务 | **9** | MySQL / Redis / Kafka(KRaft) / ES / MinIO / etcd / Jaeger / Prometheus / Grafana |
| 构建产物（`bin/`） | **14** | 每个服务一个 ELF，约 2.6 MB |

占位目录（M0 不写代码，仅保留结构）：

- `app/signal-service/` —— P2 音视频信令，只留 `README.md` + `.gitkeep`。
- `internal/signal/` —— 同上。

---

## 2. 目录结构（顶层）

```
FanChat/
├── go.work                       # 统一 23 个模块
├── buf.yaml / buf.gen.yaml        # buf v2 配置
├── buf.lock                       # buf 依赖锁
├── .golangci.yml                  # govet + errcheck + staticcheck + revive + ...
├── Makefile                       # proto / lint / test / build / migrate / up / down
├── api/                           # 单一 module；11 proto + 生成代码
│   └── <svc>/v1/*.proto
├── app/<svc>/                     # 每个服务独立 module
│   ├── main.go                    # slog JSON 启动横幅 + SIGINT/SIGTERM 优雅停机
│   ├── wire.go                    # wireinject 占位
│   ├── config.yaml                # 端口/依赖地址默认值
│   └── go.mod
├── internal/                      # 单一 module，按 svc/{biz,service,dao,cache,event} 子包占位
│   └── <svc>/<layer>/doc.go
├── pkg/<name>/                    # 每个公共库独立 module
│   ├── doc.go / *.go / *_test.go
│   ├── README.md
│   └── go.mod
├── deploy/compose/                # 本地开发依赖
│   ├── docker-compose.yml
│   ├── prometheus.yml
│   └── README.md
├── scripts/
│   ├── proto/gen.sh               # buf dep update + lint + generate + 清理 gateway 空文件
│   └── migration/*.sql            # MySQL DDL（成对 up/down）
└── docs/
    ├── arch.md / api.md           # 既有架构/API 约定
    ├── decisions/                 # ADR
    ├── openapi/                   # 生成产物
    └── m0-report.md               # 本文件
```

---

## 3. 质量门禁执行结果

所有命令均在仓库根目录运行，PATH 已加入 `/usr/local/go/bin:$HOME/go/bin`。

### 3.1 `make proto`

```
[proto] buf dep update
[proto] buf lint
[proto] buf generate
[proto] done
```

说明：
- buf v2 依赖 `buf.build/googleapis/googleapis`（用于 `google/api/annotations.proto`），由 `buf dep update` 自动拉取并记录在 `buf.lock`，无需手工 vendor。
- 纯 `local:` 插件引用，不走 buf 远程插件（离线环境也能跑）。
- `gen.sh` 末尾会删除 `presence / notice / ws` 三个服务的 `*.pb.gw.go`，因为它们没有 `google.api.http` 注解，生成的文件会是空的。

### 3.2 `make build`

```
[build] gateway-ws
[build] gateway-api
[build] user-service
...
[build] sync-worker
```

14 个可执行文件全部产出在 `bin/`：

```
$ ls bin/
auth-service   gateway-api     group-service  msg-router      notice-service    presence-service  search-service
friend-service gateway-ws      media-service  msg-service     push-service      sync-worker       user-service
```

冒烟：任取一个服务执行，输出结构化 JSON 启动日志，SIGTERM 优雅退出：

```
$ ./bin/msg-service
{"time":"...","level":"INFO","msg":"msg-service starting on :9005","service":"msg-service","port":"9005"}
$ ./bin/sync-worker
{"time":"...","level":"INFO","msg":"sync-worker starting (no listen port)","service":"sync-worker"}
```

### 3.3 `make test`

全部模块 `go test -race -cover ./...` 通过（节选）：

```
ok  github.com/ulookup/fanchat/pkg/cache       coverage: 100.0% of statements
ok  github.com/ulookup/fanchat/pkg/errs        coverage: 51.9% of statements
ok  github.com/ulookup/fanchat/pkg/idempotent  coverage: 100.0% of statements
ok  github.com/ulookup/fanchat/pkg/idgen       coverage: 88.9% of statements
ok  github.com/ulookup/fanchat/pkg/lock        coverage: 100.0% of statements
ok  github.com/ulookup/fanchat/pkg/mq          coverage: 75.0% of statements
ok  github.com/ulookup/fanchat/pkg/sharding    coverage: 87.5% of statements
ok  github.com/ulookup/fanchat/pkg/trace       coverage: 100.0% of statements
```

`app/*` 模块仅含一个 `main` package，故无覆盖率数字，`go test` 报告 `0.0%` 但无失败。

### 3.4 `make vet` / `make lint`

- `make vet`：23 个模块零告警。
- `make lint`：`golangci-lint v1.60.3` 23 个模块零告警，启用的 linter 见 `.golangci.yml`（govet / errcheck / staticcheck / revive / gosimple / ineffassign / unused / gofmt / goimports）。生成文件 (`*.pb.go`, `*_grpc.pb.go`, `*.pb.gw.go`) 通过 `issues.exclude-rules` 已跳过。

### 3.5 `docker compose config`

```
$ docker compose -f deploy/compose/docker-compose.yml config >/dev/null && echo OK
OK
```

语法校验通过。**没有真实拉取镜像**（按任务要求）。

---

## 4. 模块依赖总览

`go.work` 目前登记 **23** 个模块：

```
./api
./internal
./pkg/{cache,errs,idempotent,idgen,lock,mq,sharding,trace}
./app/{gateway-ws,gateway-api,user-service,auth-service,friend-service,
       group-service,msg-service,msg-router,presence-service,push-service,
       media-service,search-service,notice-service,sync-worker}
```

关键第三方依赖版本（为兼容 Go 1.22.10 刻意锁定）：

| 库 | 版本 | 所属模块 |
|---|---|---|
| `google.golang.org/grpc` | v1.66.0 | `api` |
| `google.golang.org/protobuf` | v1.34.2 | `api` |
| `github.com/grpc-ecosystem/grpc-gateway/v2` | v2.22.0 | `api` |
| `google.golang.org/genproto/googleapis/api` | v0.0.0-20240814 | `api` |
| `github.com/bwmarrin/snowflake` | v0.3.0 | `pkg/idgen` |

> 选择这些版本是因为 gRPC / protobuf / grpc-gateway 的最新版本 `go.mod` 声明 `go 1.25`，与项目锁定的 Go 1.22.10 不兼容。业务 Agent 若要升级需先升 Go 版本并在 ADR 中记录。

---

## 5. 服务端口矩阵（与 `docs/arch.md §2` 对齐）

| 服务 | 端口 (`defaultPort`) | 入口 |
|---|---|---|
| gateway-ws       | 8001 | `app/gateway-ws/main.go` |
| gateway-api      | 8000 | `app/gateway-api/main.go` |
| user-service     | 9001 | `app/user-service/main.go` |
| auth-service     | 9002 | `app/auth-service/main.go` |
| friend-service   | 9003 | `app/friend-service/main.go` |
| group-service    | 9004 | `app/group-service/main.go` |
| msg-service      | 9005 | `app/msg-service/main.go` |
| msg-router       | 9006 | `app/msg-router/main.go` |
| presence-service | 9007 | `app/presence-service/main.go` |
| push-service     | 9008 | `app/push-service/main.go` |
| media-service    | 9009 | `app/media-service/main.go` |
| search-service   | 9010 | `app/search-service/main.go` |
| notice-service   | 9011 | `app/notice-service/main.go` |
| sync-worker      | —    | `app/sync-worker/main.go`（Kafka 消费者，不监听） |
| signal-service   | —    | P2 占位，不构建 |

每个服务都：
- 读 `PORT` 环境变量（默认值取自 `defaultPort` 常量）。
- `signal.NotifyContext(SIGINT, SIGTERM)` 优雅停机。
- `slog.NewJSONHandler` → JSON 日志（CLAUDE.md §4.3 要求）。

---

## 6. `pkg/` 公共库 API 速查（给业务 Agent）

### `pkg/errs`

| 符号 | 作用 |
|---|---|
| `CodeOK / CodeInvalidArgument / CodeUnauthenticated / CodePermissionDenied / CodeNotFound / CodeConflict / CodeRateLimited / CodeInternal / CodeUnavailable` | 码表，**不要**内联数字 |
| `*Error{Code, Message, Cause}` | 统一错误类型 |
| `New(code, msg) *Error` | 构建错误 |
| `Wrap(code, msg, cause) *Error` | 带 cause 的构建 |
| `IsCode(err, code) bool` | 跨 `errors.Is/As` 匹配 |
| `DefaultMessage(code) string` | 码 → 默认消息 |

### `pkg/idgen`

| 符号 | 作用 |
|---|---|
| `NewSnowflake(nodeID) (*Snowflake, error)` | 构建 Snowflake 生成器（nodeID ∈ [0,1023]） |
| `(*Snowflake).NewID() int64` | 输出 63-bit id |
| `SeqGen.NextSeq(ctx, convID) (int64, error)` | 会话级 seq（Redis INCR；M0 仅 Stub） |
| `NewStubSeqGen() SeqGen` | 占位实现，M1 前使用 |
| `ErrNotImplemented` | Stub 错误哨兵 |

### `pkg/lock`

| 符号 | 作用 |
|---|---|
| `Locker.Acquire(ctx, key, opts) (Handle, error)` | 取锁，阻塞直到成功/超时/ctx 取消 |
| `Locker.WithLock(ctx, key, opts, fn) error` | 自动释放的 scope 包装 |
| `Handle.Release() error` / `Handle.Key() string` | 幂等释放 / 键名 |
| `Options{TTL, WaitTimeout, Reentrant}` | 单次调用调参 |
| `BuildKey(biz, key) string` | **唯一**合法的 key 构造方式 |
| `DefaultTTL = 30s`、`ErrNotHeld`、`ErrAcquireTimeout` | 常量 / 哨兵 |

### `pkg/cache`（泛型）

| 符号 | 作用 |
|---|---|
| `MultiCache[T].GetOrLoad(ctx, key, loader, opts) (T, error)` | 读路径：L1→L2→loader，内置 singleflight |
| `MultiCache[T].Invalidate(ctx, key) error` | 删除 L1+L2 |
| `Options{TTL, NegativeTTL, SkipL1}` | 单次调用调参，TTL 自动 ±10% 抖动 |
| `Loader[T]` | 缓存未命中时回源 |
| `NewStub[T]() MultiCache[T]` | M0 占位 |

### `pkg/sharding`

| 符号 | 作用 |
|---|---|
| `MsgShardCount / InboxShardCount = 16` | 分表数（编译期常量） |
| `MsgTable(convID int64) string` | `message_00` ~ `message_15` |
| `InboxTable(ownerID int64) string` | `user_msg_inbox_00` ~ `user_msg_inbox_15` |

### `pkg/idempotent`

| 符号 | 作用 |
|---|---|
| `Idempotent.Once(ctx, key, ttl, fn) error` | 首次执行 fn；重复返回 `ErrDuplicate` |
| `ErrDuplicate` | 已执行过的 key |
| `NewStub() / NewRedis(client)` | M0 均为占位 |

### `pkg/mq`

| 符号 | 作用 |
|---|---|
| `Producer.Publish(ctx, topic, key, value) error` | 同步写 Kafka |
| `Consumer.Subscribe(ctx, topic, group, handler) error` | 消费者组订阅 |
| `Message{Topic, Partition, Offset, Key, Value, Headers}` | Handler 入参 |
| `ProducerConfig / ConsumerConfig` | 构造参数 |
| `NewKafkaProducer / NewKafkaConsumer` | 未来接入 segmentio/kafka-go（M0 返回 Stub） |

### `pkg/trace`

| 符号 | 作用 |
|---|---|
| `Init(service, endpoint) (shutdown, err)` | 启动时初始化 OTel，返回 `shutdown` 函数 |
| `NewUnaryServerInterceptor() UnaryServerInterceptor` | gRPC 服务端拦截器（M0 pass-through） |
| `NewUnaryClientInterceptor() UnaryClientInterceptor` | gRPC 客户端拦截器（M0 pass-through） |

---

## 7. 已知问题 / 下阶段 TODO（给下游业务 Agent）

### 7.1 `pkg/*` 真实实现

| 模块 | 现状 | 期望 |
|---|---|---|
| `pkg/idgen` | `SeqGen` 只有 `stubSeqGen` | M2：Redis INCR `conv:seq:{conv_id}` |
| `pkg/lock` | `redisLocker` 全部返回 `ErrNotImplemented` | M2：Lua SETNX + 看门狗 + 可重入 holder-id |
| `pkg/cache` | 只有 `Stub[T]` | M1：in-proc LRU + go-redis + singleflight + Bloom hook |
| `pkg/idempotent` | `NewRedis` 返回 `ErrNotImplemented` | M2：`SET NX PX`（fail-closed） |
| `pkg/mq` | `NewKafkaProducer/Consumer` 返回 Stub | M2：引入 `github.com/segmentio/kafka-go`；依赖在 `go.mod` 落地 |
| `pkg/trace` | `Init` 仅打横幅 | M1：OTLP exporter + slog bridge；配套改 interceptor |
| `pkg/errs` | 无 HTTP/gRPC 状态映射 | M1：在 gateway-api 引入拦截器时同步补 |

### 7.2 服务骨架

- 每个 `app/<svc>/main.go` **只起了 `slog` 启动横幅**，没有启动 gRPC server / HTTP server / Kafka consumer。
- `app/<svc>/wire.go` 已加 `//go:build wireinject` tag，尚未声明任何 provider set。各服务 Owner 补齐。
- `internal/<svc>/{biz,service,dao,cache,event}/doc.go` 都只有包注释；业务实现从 M1 开始。

### 7.3 其他

- `docs/decisions/` 下 ADR-001 / ADR-002 已存在，ADR-003 (cache) / ADR-004 (idempotent) / ADR-005 (msg ordering) / ADR-006 (consistency) **仍未写**；由首个实现者负责补。
- `deploy/docker/Dockerfile.service` 引用自 `Makefile` 的 `docker.%` 目标，**M0 未创建**；部署/SRE Agent 在 M5 补。
- `deploy/k8s/` 目录只是空骨架；Helm Chart 在 M5 补。
- Prometheus 只自采，业务服务 `/metrics` 接入待 M1。
- Canal 未进入 compose —— 与 `docs/arch.md §4.2` 一致，M4 再拉起。
- OpenAPI 产物未合并：11 个分散的 `*.swagger.json` 在 `docs/openapi/` 下，如需聚合可在 gateway-api 侧用 swagger-ui merge。

### 7.4 可能的改进

- 当前 `lint` 目标按模块串行执行，后续可改 `xargs -P` 并行以加速 CI（非阻塞）。
- `go.work.sum` 当前放在 `.gitignore`；如果团队规模变大需锁定工作区版本再反悔。
- `api/go.mod` 锁在 grpc v1.66.0 + protobuf v1.34.2，后续升 Go 版本时可以一起上新版。

---

## 8. 如何验证（交给下一个 Agent 或人类复核）

```bash
# 0. 环境
export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin
export GOPATH=$HOME/go

# 1. 拉起依赖（可选，脚手架本身不依赖）
echo '1' | sudo -S docker compose -f deploy/compose/docker-compose.yml config

# 2. 生成 + 构建 + 测试 + lint
make proto
make vet
make lint
make build
make test

# 3. 冒烟
./bin/msg-service &   # 应看到 JSON 启动日志
kill %1
```

所有命令在当前仓库状态下零失败 / 零告警。

---

## 9. 本次未提交的内容

- `deploy/compose/data/` 已加入 `.gitignore`（本地 docker 数据卷）。
- `bin/` 一贯不入库（`.gitignore` 已有）。
- `docs/openapi/` **已入库**：由 `make proto` 产出，但对外部 API 审阅有价值，不进入 `.gitignore`。
- `.claude/settings.local.json` 保持忽略（`.gitignore` 既有规则）。

---

## 10. 结语

M0 脚手架完成。23 个模块编译 / 测试 / vet / lint 全绿；proto 管道闭环；docker-compose 语法通过；MySQL migration 按 `docs/arch.md §3` 全部落地（含 16+16 分表）。业务 Agent 可基于 `feat/{service}-{topic}` 分支并行开工，首要入口是实现 `pkg/cache`、`pkg/lock` 真正的逻辑，然后 `user-service` / `auth-service` 率先打通 HTTP → gRPC → MySQL → Redis 端到端链路。

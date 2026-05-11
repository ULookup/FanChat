# FanChat 对外 API 约定

> 本文仅约定对外暴露的 REST / WebSocket 协议。服务间 gRPC 接口以 `api/*/v1/*.proto` 为准。

---

## 1. 通用规范

### 1.1 基础 URL

| 环境 | Base URL |
|---|---|
| 本地 | `http://localhost:8000` (REST) / `ws://localhost:8001/ws` (WS) |
| 生产 | `https://api.fanchat.example.com` / `wss://ws.fanchat.example.com/ws` |

### 1.2 统一响应格式

```json
{
  "code": 0,
  "message": "ok",
  "trace_id": "xxx",
  "data": { ... }
}
```

- `code = 0` 表示成功；其他错误码见 `pkg/errs/codes.go`。
- `trace_id` 每个请求唯一，用于追踪。

### 1.3 鉴权

- 除登录/注册外，所有接口需要在 Header 携带 `Authorization: Bearer <token>`。
- WebSocket 连接在握手时带 `?token=<token>` 或 Header。

### 1.4 幂等

- 所有写接口可携带 `X-Idempotent-Key` 请求头，服务端会基于此做幂等。
- 消息发送接口必须携带 `client_msg_id`。

---

## 2. REST API

### 2.1 认证

| 方法 | 路径 | 说明 |
|---|---|---|
| POST | `/api/v1/auth/register` | 注册 |
| POST | `/api/v1/auth/login` | 登录 |
| POST | `/api/v1/auth/refresh` | 刷新 Token |
| POST | `/api/v1/auth/logout` | 登出 |

### 2.2 用户

| 方法 | 路径 | 说明 |
|---|---|---|
| GET | `/api/v1/users/me` | 获取自己资料 |
| PUT | `/api/v1/users/me` | 更新资料 |
| GET | `/api/v1/users/{uid}` | 获取他人资料 |

### 2.3 好友

| 方法 | 路径 | 说明 |
|---|---|---|
| GET | `/api/v1/friends` | 好友列表 |
| POST | `/api/v1/friends/requests` | 发送好友申请 |
| POST | `/api/v1/friends/requests/{id}/accept` | 同意 |
| DELETE | `/api/v1/friends/{uid}` | 删除好友 |

### 2.4 群组

| 方法 | 路径 | 说明 |
|---|---|---|
| POST | `/api/v1/groups` | 创建群 |
| GET | `/api/v1/groups/{gid}` | 群信息 |
| GET | `/api/v1/groups/{gid}/members` | 群成员 |
| POST | `/api/v1/groups/{gid}/members` | 邀请 / 加入 |
| DELETE | `/api/v1/groups/{gid}/members/{uid}` | 移除成员 |

### 2.5 消息（HTTP 仅用于拉取，发送走 WS）

| 方法 | 路径 | 说明 |
|---|---|---|
| GET | `/api/v1/conversations` | 会话列表 |
| GET | `/api/v1/conversations/{cid}/messages` | 拉历史（游标分页） |
| POST | `/api/v1/messages/{id}/recall` | 撤回 |
| POST | `/api/v1/conversations/{cid}/read` | 标记已读（更新指针） |

### 2.6 富媒体

| 方法 | 路径 | 说明 |
|---|---|---|
| POST | `/api/v1/media/presign` | 获取 MinIO 预签名 URL |
| GET | `/api/v1/media/{key}` | 下载 |

### 2.7 搜索

| 方法 | 路径 | 说明 |
|---|---|---|
| GET | `/api/v1/search/messages?q=&cid=` | 消息搜索 |
| GET | `/api/v1/search/users?q=` | 用户搜索 |
| GET | `/api/v1/search/groups?q=` | 群搜索 |

---

## 3. WebSocket 协议

### 3.1 连接

```
GET /ws?token=<jwt>
Upgrade: websocket
```

鉴权失败 → 返回 4401 关闭帧。

### 3.2 帧格式

使用 Protobuf 二进制帧，定义见 `api/ws/v1/frame.proto`：

```proto
message Frame {
  FrameType type = 1;     // PING/PONG/SEND/ACK/PUSH/NOTIFY
  string seq = 2;         // 客户端帧序列号（非消息 seq）
  bytes payload = 3;      // 业务 payload，按 type 解析
}
```

### 3.3 帧类型

| Type | 方向 | 说明 |
|---|---|---|
| `PING` | C→S | 心跳（默认 30s 一次） |
| `PONG` | S→C | 心跳回应 |
| `SEND` | C→S | 发送消息 |
| `ACK` | S→C | 消息入库确认（带 server_msg_id / seq） |
| `PUSH` | S→C | 服务端主动推送新消息 |
| `NOTIFY` | S→C | 系统通知（好友请求、群事件） |
| `SYNC` | C→S | 请求拉取缺失消息（带 last_seq） |

### 3.4 典型交互

```
C → S : SEND   { client_msg_id, conv_id, type, content }
S → C : ACK    { client_msg_id, server_msg_id, seq, timestamp }
S → C : PUSH   { server_msg_id, conv_id, seq, sender, content }
C → S : SYNC   { conv_id, from_seq }
S → C : PUSH*  （补发缺失消息）
```

### 3.5 重连

- 客户端断开后按指数退避重连（1s / 2s / 4s / 8s，封顶 30s）。
- 重连成功后主动发 `SYNC` 请求拉取断连期间的消息。

---

## 4. 错误码

| code | 含义 |
|---|---|
| 0 | 成功 |
| 40001 | 参数错误 |
| 40101 | 未登录 / Token 无效 |
| 40301 | 无权限 |
| 40401 | 资源不存在 |
| 40901 | 冲突（例：重复申请好友） |
| 42901 | 频率限制 |
| 50001 | 服务内部错误 |
| 50301 | 下游服务不可用 |

完整定义见 `pkg/errs/codes.go`。

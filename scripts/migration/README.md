# MySQL Migration

由 scaffold-engineer / msg-engineer 等 Agent 按以下约定提交 DDL。

## 约定

- 文件命名：`{时间戳}_{描述}.{up|down}.sql`，如 `20260511000000_init_user.up.sql`。
- 每次变更必须成对提供 `up` / `down`。
- 分表：`message_{00..15}` 与 `user_msg_inbox_{00..15}`，必须在同一份 DDL 里一次性建出 16 张。

## 工具

建议使用 [`golang-migrate/migrate`](https://github.com/golang-migrate/migrate)：

```bash
migrate -path ./scripts/migration \
  -database "mysql://fanchat:fanchat@tcp(localhost:3306)/fanchat" \
  up
```

## 待补齐

- [ ] `init_user.up.sql`
- [ ] `init_friend.up.sql`
- [ ] `init_group.up.sql`
- [ ] `init_conversation.up.sql`
- [ ] `init_message_shards.up.sql`（16 张分表）
- [ ] `init_inbox_shards.up.sql`（16 张分表）
- [ ] `init_read_pointer.up.sql`

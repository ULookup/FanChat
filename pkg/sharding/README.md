# pkg/sharding

Deterministic table routing for FanChat's pre-sharded tables.

## Responsibilities

- Resolve `conv_id` → `message_{00..15}` table name.
- Resolve `owner_id` → `user_msg_inbox_{00..15}` table name.
- Enforce **16 shards** as a compile-time constant (`MsgShardCount`,
  `InboxShardCount`).

## Rules

- All access to `message_*` / `user_msg_inbox_*` tables MUST route through
  this package. **No raw SQL with hard-coded shard suffixes** anywhere.
- Re-sharding (changing `MsgShardCount`) is a project-wide ADR-level event.
- Function set is intentionally small — if you need a new lookup (e.g. by
  group id), add it here, not in business code.

## Public API

| Symbol | Purpose |
|---|---|
| `MsgShardCount`, `InboxShardCount` | Fixed shard counts. |
| `MsgTable(convID) string`          | Returns `message_%02d`. |
| `InboxTable(ownerID) string`       | Returns `user_msg_inbox_%02d`. |

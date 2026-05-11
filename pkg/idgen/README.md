# pkg/idgen

Centralised id generation for FanChat.

## Responsibilities

- **Snowflake**: 63-bit globally unique ids for `server_msg_id`, `notice_id`,
  `group_id`, etc. Node id is injected at startup.
- **SeqGen**: monotone per-conversation `seq` used by msg-router to enforce
  intra-conversation ordering (CLAUDE.md §3.4).

## Rules

- Every service that mints a durable id MUST use `Snowflake.NewID()`; no
  service should call `time.Now().UnixNano()` as an id source.
- `SeqGen` is injected into msg-router only. Other services MUST NOT issue
  seq themselves — reading stored seq is fine.
- The real `SeqGen` implementation (Redis INCR on `conv:seq:{conv_id}`) lands
  in M2 together with msg-router.

## Public API

| Symbol | Purpose |
|---|---|
| `NewSnowflake(nodeID) (*Snowflake, error)` | Construct generator. |
| `(*Snowflake).NewID() int64`               | Emit next id. |
| `SeqGen.NextSeq(ctx, convID) (int64, error)` | Per-conv monotone seq. |
| `NewStubSeqGen() SeqGen`                   | Placeholder; returns `ErrNotImplemented`. |
| `ErrNotImplemented`                        | Sentinel for scaffold paths. |

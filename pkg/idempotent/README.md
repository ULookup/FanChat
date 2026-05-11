# pkg/idempotent

Single-execution guard for write-type RPCs. See CLAUDE.md §3.3.

## Contract

```go
err := idem.Once(ctx, key, ttl, func() error {
    return bizLayer.Send(...)
})
```

- First caller: `SET key "1" NX PX ttl` succeeds → fn runs → returns fn err.
- Concurrent / replay: key exists → returns `ErrDuplicate`. fn does NOT run.
- Redis unreachable: fail-closed — returns wrapped error, fn NOT run.

## Rules

- Every write gRPC that is retryable MUST be wrapped with `Once`. Compose
  with DB unique indexes for three-layer idempotency (Redis + DB + app).
- Key format is business-defined but should be namespaced:
  `msg:send:{client_msg_id}`, `friend:add:{uid}:{target}` etc.
- TTL is aligned with retry window; 24h is the default for msg send.

## M0 status

Interface only. Both `NewStub` and `NewRedis` return `ErrNotImplemented`.

## Public API

| Symbol | Purpose |
|---|---|
| `Idempotent.Once(ctx, key, ttl, fn) error` | Guarded execution. |
| `ErrDuplicate`                              | Key already seen. |
| `NewStub()` / `NewRedis(client)`            | Constructors. |

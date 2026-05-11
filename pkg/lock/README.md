# pkg/lock

FanChat distributed lock. See `docs/decisions/ADR-002-no-redlock.md`.

## Responsibilities

- Provide `Acquire / Release / WithLock` over Redis Cluster.
- Key format `lock:{biz}:{key}` — use `BuildKey(biz, key)` helper, do not
  concatenate strings in business code.
- TTL default 30s; watchdog renews at TTL/3.
- Reentrancy via holder-id stored in the lock value.

## Rules

- **No raw SETNX / `SetNX` anywhere else in the repo.** That is the whole
  point of this package.
- The watchdog goroutine MUST exit when the caller's `context.Context` is
  cancelled — no orphan goroutines.
- `Release` is idempotent; a double-release returns nil.

## M0 status

Interface definitions only. `NewRedisLocker` returns `ErrNotImplemented` on
every call. Real Lua-script implementation lands in M2 alongside msg-router
(the first production caller).

## Public API

| Symbol | Purpose |
|---|---|
| `Locker.Acquire(ctx, key, opts) (Handle, error)` | Take the lock. |
| `Locker.WithLock(ctx, key, opts, fn) error`      | Scope-block helper. |
| `Handle.Release() error` / `Handle.Key() string` | Drop or introspect. |
| `Options{TTL, WaitTimeout, Reentrant}`            | Per-call tuning. |
| `BuildKey(biz, key) string`                       | Canonical key format. |
| `DefaultTTL`, `ErrNotHeld`, `ErrAcquireTimeout`   | Constants & sentinels. |

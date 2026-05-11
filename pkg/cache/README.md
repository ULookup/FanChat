# pkg/cache

FanChat multi-level cache. See CLAUDE.md §3.1, §3.5.

## Layout

```
caller → L1 (in-proc LRU + singleflight) → L2 (Redis) → loader (MySQL/RPC)
```

Features the implementation MUST provide:

- TTL **jitter ±10%** on every write (prevents avalanche).
- **Singleflight** dedup on concurrent misses for the same key.
- **Negative caching** with a shorter `NegativeTTL` (stops penetration).
- **Bloom-filter pre-check** hook (shields hot misses on `u:{uid}` etc).
- Cache keys must match `docs/arch.md §3.2` registry (no ad-hoc prefixes).

## Rules

- Read paths MUST go through `GetOrLoad`. Direct `redis.Get` is forbidden
  except for "Redis-is-SoT" data (unread count, seq).
- Writes: update DB → `Invalidate` → (optional) schedule a delayed-double-
  delete via sync-worker (Cache-Aside semantics).
- Never cache without a TTL.

## M0 status

Interface + generic `Stub[T]` only. Real implementation arrives in M1
alongside user-service (first non-trivial cache user).

## Public API

| Symbol | Purpose |
|---|---|
| `MultiCache[T].GetOrLoad(ctx, key, loader, opts) (T, error)` | Main read. |
| `MultiCache[T].Invalidate(ctx, key) error`                    | Evict. |
| `Options{TTL, NegativeTTL, SkipL1}`                            | Per-call tuning. |
| `Loader[T]`                                                    | Miss callback. |
| `NewStub[T]()`                                                 | Scaffold placeholder. |

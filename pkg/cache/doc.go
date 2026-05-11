// Package cache is FanChat's multi-level cache primitive.
//
// The canonical data path is:
//
//	L1 (in-process LRU) → L2 (Redis Cluster) → loader (MySQL / RPC)
//
// with:
//   - TTL jitter (±10%) to prevent avalanche;
//   - singleflight deduplication of concurrent misses;
//   - negative-result caching (short TTL on sentinel "not found");
//   - optional Bloom-filter pre-check to shield L2 from the long tail.
//
// See CLAUDE.md §3.1 for cache rules: read paths MUST go through
// GetOrLoad; writes go through Invalidate after DB commit (Cache Aside +
// delayed double-delete). Anything violating this order will fight the
// binlog.sync pipeline.
package cache

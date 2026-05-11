package cache

import (
	"context"
	"errors"
	"time"
)

// Common errors exposed by cache implementations.
var (
	// ErrNotImplemented is returned by scaffold methods in M0.
	ErrNotImplemented = errors.New("cache: not implemented")

	// ErrCacheMiss is returned only by low-level stores that surface
	// miss vs. error distinctly. The high-level GetOrLoad path hides it.
	ErrCacheMiss = errors.New("cache: miss")
)

// Options tunes a single GetOrLoad call.
type Options struct {
	// TTL is the base expiration. The implementation MUST add ±10% jitter.
	// Zero uses the implementation's default (typically 30min).
	TTL time.Duration

	// NegativeTTL is the TTL for "not found" sentinel entries to stop
	// cache penetration (e.g. `u:{uid}` where uid does not exist).
	// Zero disables negative caching.
	NegativeTTL time.Duration

	// SkipL1 forces a read to bypass the in-process LRU and go straight
	// to Redis. Use sparingly — mostly for tests.
	SkipL1 bool
}

// Loader fetches the source-of-truth value on a cache miss. It receives the
// same context as the GetOrLoad call.
type Loader[T any] func(ctx context.Context) (T, error)

// MultiCache is the high-level cache surface used by business services.
//
// Implementations compose an L1 (in-proc LRU) + L2 (Redis) + singleflight.
type MultiCache[T any] interface {
	// GetOrLoad returns the cached value or calls loader on miss, caches
	// the result (with jitter), and returns it. Concurrent misses for the
	// same key share one loader execution.
	GetOrLoad(ctx context.Context, key string, loader Loader[T], opts Options) (T, error)

	// Invalidate evicts both L1 and L2 immediately. For strict consistency
	// callers should use delayed-double-delete (see CLAUDE.md §3.5).
	Invalidate(ctx context.Context, key string) error
}

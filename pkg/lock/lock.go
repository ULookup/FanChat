package lock

import (
	"context"
	"errors"
	"time"
)

// Common errors returned by Locker.
var (
	// ErrNotHeld is returned by Handle.Release when the caller is not the
	// current holder (e.g. the lock already expired and another goroutine
	// grabbed it). Reentrant releases of an inner scope are NOT errors.
	ErrNotHeld = errors.New("lock: not held by caller")

	// ErrAcquireTimeout is returned by Acquire when WaitTimeout elapsed
	// without the lock becoming available.
	ErrAcquireTimeout = errors.New("lock: acquire timeout")

	// ErrNotImplemented is returned by scaffold methods prior to the real
	// Redis-backed implementation landing.
	ErrNotImplemented = errors.New("lock: not implemented")
)

// Options tunes a single Acquire call.
type Options struct {
	// TTL is the maximum lifetime of the lock before auto-expiry.
	// Defaults to DefaultTTL if zero. The watchdog renews at TTL/3.
	TTL time.Duration

	// WaitTimeout bounds how long Acquire blocks waiting for the lock.
	// Zero means "try once and fail fast".
	WaitTimeout time.Duration

	// Reentrant enables the lock-value holder-id counting that lets the
	// same holder take the lock multiple times without blocking itself.
	Reentrant bool
}

// DefaultTTL is the lock TTL used when Options.TTL is zero.
const DefaultTTL = 30 * time.Second

// Handle is returned by Acquire; callers MUST call Release on it in all
// paths. The canonical pattern is `defer h.Release()` or WithLock.
type Handle interface {
	// Release drops (or decrements) the lock. It is idempotent: a second
	// Release after success is a no-op that returns nil.
	Release() error

	// Key returns the fully-qualified lock key, e.g. "lock:group:create:42".
	Key() string
}

// Locker is the public distributed-lock surface.
type Locker interface {
	// Acquire blocks until the lock is held, WaitTimeout elapses, or ctx
	// is cancelled. On success the returned Handle is bound to the
	// goroutine's holder id; the watchdog runs until Release or ctx end.
	Acquire(ctx context.Context, key string, opts Options) (Handle, error)

	// WithLock is a convenience wrapper:
	//   h, err := l.Acquire(ctx, key, opts); if err == nil { defer h.Release(); fn() }
	WithLock(ctx context.Context, key string, opts Options, fn func(ctx context.Context) error) error
}

// BuildKey is the single source of truth for lock-key formatting.
//
// Format: lock:{biz}:{key}  — matches docs/arch.md §3.2 Redis-Key registry.
// Both `biz` and `key` should be short, lowercase, hyphen-separated tokens.
func BuildKey(biz, key string) string {
	return "lock:" + biz + ":" + key
}

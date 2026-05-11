package lock

import (
	"context"
)

// redisLocker is the production Locker, backed by a single Redis Cluster.
//
// M0 scaffold: fields / wiring declared but all operations return
// ErrNotImplemented. The real implementation (Lua SETNX, watchdog goroutine,
// reentrancy counter, safe release) lands together with msg-router in M2.
type redisLocker struct {
	// client placeholder: real wiring uses redis.UniversalClient.
	// Left as any to avoid a hard dependency in the scaffold.
	client any
}

// NewRedisLocker constructs a placeholder locker. The `client` is kept
// opaque in M0; the real constructor in M2 will accept a go-redis client.
func NewRedisLocker(client any) Locker {
	return &redisLocker{client: client}
}

// Acquire is a stub in M0.
func (l *redisLocker) Acquire(_ context.Context, _ string, _ Options) (Handle, error) {
	return nil, ErrNotImplemented
}

// WithLock is a stub in M0.
func (l *redisLocker) WithLock(_ context.Context, _ string, _ Options, _ func(ctx context.Context) error) error {
	return ErrNotImplemented
}

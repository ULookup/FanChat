package idempotent

import (
	"context"
	"errors"
	"time"
)

// Sentinel errors surfaced by Once.
var (
	// ErrDuplicate indicates the key already existed — fn was NOT executed.
	// The caller should fetch and return the prior result.
	ErrDuplicate = errors.New("idempotent: duplicate call")

	// ErrNotImplemented is returned by scaffold methods in M0.
	ErrNotImplemented = errors.New("idempotent: not implemented")
)

// Idempotent guards fn so it runs at most once per (key, ttl) window.
type Idempotent interface {
	// Once sets key with NX + PX=ttl; if the set succeeded, runs fn and
	// returns its error. If the key already existed, returns ErrDuplicate
	// WITHOUT running fn.
	//
	// Implementations MUST treat Redis errors as fail-closed: any Redis
	// error short-circuits with a wrapped error and fn is NOT executed,
	// preserving the "at most once" invariant.
	Once(ctx context.Context, key string, ttl time.Duration, fn func() error) error
}

// stubIdempotent refuses all calls; used for wire-graph scaffolding.
type stubIdempotent struct{}

// NewStub returns an Idempotent that returns ErrNotImplemented on every call.
func NewStub() Idempotent { return stubIdempotent{} }

func (stubIdempotent) Once(_ context.Context, _ string, _ time.Duration, _ func() error) error {
	return ErrNotImplemented
}

// redisIdempotent is the production implementation; left as a scaffold in M0.
type redisIdempotent struct {
	client any // real wiring: redis.UniversalClient
}

// NewRedis constructs a placeholder Redis-backed Idempotent. The real
// SET NX PX implementation lands with msg-service in M2.
func NewRedis(client any) Idempotent {
	return &redisIdempotent{client: client}
}

func (r *redisIdempotent) Once(_ context.Context, _ string, _ time.Duration, _ func() error) error {
	return ErrNotImplemented
}

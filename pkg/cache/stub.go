package cache

import "context"

// Stub is a zero-value MultiCache that returns ErrNotImplemented for every
// operation. Useful in wire-graphs that have not yet been pointed at a real
// Redis client, so missing wiring fails loud in tests instead of silently
// bypassing the cache layer.
type Stub[T any] struct{}

// NewStub returns a MultiCache that always fails with ErrNotImplemented.
func NewStub[T any]() MultiCache[T] { return Stub[T]{} }

// GetOrLoad always returns ErrNotImplemented.
func (Stub[T]) GetOrLoad(_ context.Context, _ string, _ Loader[T], _ Options) (T, error) {
	var zero T
	return zero, ErrNotImplemented
}

// Invalidate always returns ErrNotImplemented.
func (Stub[T]) Invalidate(_ context.Context, _ string) error {
	return ErrNotImplemented
}

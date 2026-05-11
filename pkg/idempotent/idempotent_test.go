package idempotent

import (
	"context"
	"errors"
	"testing"
	"time"
)

func TestStubIdempotent(t *testing.T) {
	i := NewStub()
	err := i.Once(context.Background(), "k", time.Second, func() error { return nil })
	if !errors.Is(err, ErrNotImplemented) {
		t.Fatalf("want ErrNotImplemented, got %v", err)
	}
}

func TestRedisIdempotentStub(t *testing.T) {
	i := NewRedis(nil)
	err := i.Once(context.Background(), "k", time.Second, func() error { return nil })
	if !errors.Is(err, ErrNotImplemented) {
		t.Fatalf("want ErrNotImplemented, got %v", err)
	}
}

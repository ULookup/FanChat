package lock

import (
	"context"
	"errors"
	"testing"
)

func TestBuildKey(t *testing.T) {
	got := BuildKey("group", "create:42")
	if got != "lock:group:create:42" {
		t.Fatalf("BuildKey: want lock:group:create:42, got %s", got)
	}
}

func TestRedisLockerStub(t *testing.T) {
	l := NewRedisLocker(nil)
	if _, err := l.Acquire(context.Background(), "lock:test:1", Options{}); !errors.Is(err, ErrNotImplemented) {
		t.Fatalf("want ErrNotImplemented, got %v", err)
	}
	if err := l.WithLock(context.Background(), "lock:test:1", Options{}, func(context.Context) error { return nil }); !errors.Is(err, ErrNotImplemented) {
		t.Fatalf("want ErrNotImplemented, got %v", err)
	}
}

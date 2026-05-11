package cache

import (
	"context"
	"errors"
	"testing"
)

func TestStubMultiCache(t *testing.T) {
	c := NewStub[string]()
	_, err := c.GetOrLoad(context.Background(), "u:1", func(context.Context) (string, error) { return "alice", nil }, Options{})
	if !errors.Is(err, ErrNotImplemented) {
		t.Fatalf("want ErrNotImplemented, got %v", err)
	}
	if err := c.Invalidate(context.Background(), "u:1"); !errors.Is(err, ErrNotImplemented) {
		t.Fatalf("want ErrNotImplemented, got %v", err)
	}
}

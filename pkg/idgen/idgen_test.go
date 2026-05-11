package idgen

import (
	"context"
	"errors"
	"testing"
)

func TestSnowflakeMonotone(t *testing.T) {
	sf, err := NewSnowflake(1)
	if err != nil {
		t.Fatalf("NewSnowflake: %v", err)
	}
	a := sf.NewID()
	b := sf.NewID()
	if b <= a {
		t.Fatalf("snowflake not monotone: %d <= %d", b, a)
	}
}

func TestNewSnowflakeInvalidNode(t *testing.T) {
	if _, err := NewSnowflake(-1); err == nil {
		t.Fatal("expected error for negative node id")
	}
	if _, err := NewSnowflake(1024); err == nil {
		t.Fatal("expected error for out-of-range node id")
	}
}

func TestStubSeqGen(t *testing.T) {
	g := NewStubSeqGen()
	if _, err := g.NextSeq(context.Background(), 1); !errors.Is(err, ErrNotImplemented) {
		t.Fatalf("want ErrNotImplemented, got %v", err)
	}
}

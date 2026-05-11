package mq

import (
	"context"
	"errors"
	"testing"
)

func TestStubProducer(t *testing.T) {
	p := NewStubProducer()
	defer p.Close()
	if err := p.Publish(context.Background(), "t", []byte("k"), []byte("v")); !errors.Is(err, ErrNotImplemented) {
		t.Fatalf("want ErrNotImplemented, got %v", err)
	}
}

func TestStubConsumer(t *testing.T) {
	c := NewStubConsumer()
	defer c.Close()
	err := c.Subscribe(context.Background(), "t", "g", func(context.Context, Message) error { return nil })
	if !errors.Is(err, ErrNotImplemented) {
		t.Fatalf("want ErrNotImplemented, got %v", err)
	}
}

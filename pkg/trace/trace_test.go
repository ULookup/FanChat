package trace

import (
	"context"
	"testing"
)

func TestInitStub(t *testing.T) {
	shutdown, err := Init("test", "localhost:4317")
	if err != nil {
		t.Fatalf("Init: %v", err)
	}
	if shutdown == nil {
		t.Fatal("shutdown is nil")
	}
	if err := shutdown(context.Background()); err != nil {
		t.Fatalf("shutdown: %v", err)
	}
}

func TestNoopInterceptors(t *testing.T) {
	srv := NewUnaryServerInterceptor()
	_, err := srv(context.Background(), "req", nil, func(context.Context, any) (any, error) {
		return "ok", nil
	})
	if err != nil {
		t.Fatalf("server interceptor: %v", err)
	}

	cli := NewUnaryClientInterceptor()
	err = cli(context.Background(), "m", "req", "reply", nil, func(context.Context, string, any, any, any) error {
		return nil
	})
	if err != nil {
		t.Fatalf("client interceptor: %v", err)
	}
}

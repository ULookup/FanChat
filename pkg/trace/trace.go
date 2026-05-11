package trace

import (
	"context"
	"errors"
	"log/slog"
)

// ErrNotImplemented is returned by scaffold methods in M0.
var ErrNotImplemented = errors.New("trace: not implemented")

// Init wires the OpenTelemetry SDK + OTLP exporter and returns a shutdown
// func that callers MUST invoke on process exit.
//
// In M0 this is a no-op stub: the returned shutdown simply logs that trace
// was never initialised. Real wiring lands with gateway-api in M1 so the
// first end-to-end traces line up with the first real HTTP request.
func Init(serviceName, endpoint string) (shutdown func(ctx context.Context) error, err error) {
	_ = serviceName
	_ = endpoint
	slog.Info("trace.Init: M0 stub (no OTLP exporter wired)",
		slog.String("service", serviceName),
		slog.String("endpoint", endpoint),
	)
	return func(context.Context) error { return nil }, nil
}

// --- gRPC interceptor placeholders ------------------------------------
//
// The real implementations will use otelgrpc from
// go.opentelemetry.io/contrib/instrumentation/google.golang.org/grpc/otelgrpc.
// We keep the shapes here so services can import from this package today
// and swap the behaviour in M1 without touching callers.

// UnaryServerInterceptor is a placeholder that will wrap server RPCs with
// tracing once wired. Signature left untyped on purpose to avoid pulling
// grpc-go into this module's go.mod before M1.
type UnaryServerInterceptor func(ctx context.Context, req any, info any, handler func(ctx context.Context, req any) (any, error)) (any, error)

// UnaryClientInterceptor mirrors the server-side placeholder.
type UnaryClientInterceptor func(ctx context.Context, method string, req any, reply any, cc any, invoker func(ctx context.Context, method string, req, reply any, cc any) error) error

// NewUnaryServerInterceptor returns a no-op interceptor in M0.
func NewUnaryServerInterceptor() UnaryServerInterceptor {
	return func(ctx context.Context, req any, _ any, handler func(ctx context.Context, req any) (any, error)) (any, error) {
		return handler(ctx, req)
	}
}

// NewUnaryClientInterceptor returns a no-op interceptor in M0.
func NewUnaryClientInterceptor() UnaryClientInterceptor {
	return func(ctx context.Context, method string, req, reply any, cc any, invoker func(ctx context.Context, method string, req, reply any, cc any) error) error {
		return invoker(ctx, method, req, reply, cc)
	}
}

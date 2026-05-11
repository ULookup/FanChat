# pkg/trace

Centralised OpenTelemetry initialisation + gRPC interceptors.

## Responsibilities

- `Init(serviceName, endpoint)`: wire OTLP exporter, resource attrs, and
  slog bridge. Returns a `shutdown` function that each service MUST call on
  graceful stop.
- `NewUnaryServerInterceptor / NewUnaryClientInterceptor`: attach to the
  gRPC stack so every hop carries `traceparent`.

## Rules

- Every service MUST call `trace.Init` in `main.go` and `defer shutdown(ctx)`.
- `ERROR` logs MUST carry `trace_id` — that's automatic once the slog
  bridge is wired; just don't drop the default logger.
- Do NOT initialise the OTel SDK directly in business code.

## M0 status

All functions are no-op stubs. `Init` logs a banner and returns a nil
shutdown. Interceptors pass-through. Real wiring arrives with gateway-api
in M1 so the first real request shows up end-to-end in Jaeger.

## Public API

| Symbol | Purpose |
|---|---|
| `Init(service, endpoint) (shutdown, err)`             | Bootstrap. |
| `NewUnaryServerInterceptor() UnaryServerInterceptor`  | Server trace. |
| `NewUnaryClientInterceptor() UnaryClientInterceptor`  | Client trace. |

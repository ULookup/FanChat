// Package trace centralises OpenTelemetry initialisation for FanChat.
//
// Each service calls trace.Init at process start, wires the returned
// shutdown into its graceful-stop flow, and then attaches the provided gRPC
// interceptors to its server / client stack. Log records (slog) pick up
// trace_id / span_id via the slog handler wired in main.go.
//
// OTLP endpoint defaults to the Jaeger all-in-one container brought up by
// `make up` (deploy/compose/docker-compose.yml → 4317/tcp).
package trace

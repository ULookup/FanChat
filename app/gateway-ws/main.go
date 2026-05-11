// gateway-ws is the WebSocket long-connection gateway.
//
// M0: prints a startup banner, traps SIGINT/SIGTERM for graceful shutdown,
// emits structured JSON logs. Real WS handling lands in M2 (see
// docs/arch.md §4.1).
package main

import (
	"context"
	"log/slog"
	"os"
	"os/signal"
	"syscall"
)

const (
	serviceName = "gateway-ws"
	defaultPort = "8001"
)

func main() {
	port := os.Getenv("PORT")
	if port == "" {
		port = defaultPort
	}

	logger := slog.New(slog.NewJSONHandler(os.Stdout, nil))
	logger.Info(serviceName+" starting on :"+port,
		slog.String("service", serviceName),
		slog.String("port", port),
	)

	ctx, stop := signal.NotifyContext(context.Background(), syscall.SIGINT, syscall.SIGTERM)
	defer stop()

	<-ctx.Done()
	logger.Info(serviceName + " shutting down")
}

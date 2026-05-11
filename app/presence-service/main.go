// presence-service entry point.
//
// M0: prints a startup banner, traps SIGINT/SIGTERM for graceful shutdown,
// emits structured JSON logs. Business logic arrives in later milestones.
package main

import (
	"context"
	"log/slog"
	"os"
	"os/signal"
	"syscall"
)

const (
	serviceName = "presence-service"
	defaultPort = "9007"
)

func main() {
	logger := slog.New(slog.NewJSONHandler(os.Stdout, nil))

	port := os.Getenv("PORT")
	if port == "" {
		port = defaultPort
	}

	if port == "0" || port == "" {
		logger.Info(serviceName+" starting (no listen port)",
			slog.String("service", serviceName),
		)
	} else {
		logger.Info(serviceName+" starting on :"+port,
			slog.String("service", serviceName),
			slog.String("port", port),
		)
	}

	ctx, stop := signal.NotifyContext(context.Background(), syscall.SIGINT, syscall.SIGTERM)
	defer stop()

	<-ctx.Done()
	logger.Info(serviceName + " shutting down")
}

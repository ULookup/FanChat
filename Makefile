# ============================================================
# FanChat Makefile
# ============================================================
# Conventions: see CLAUDE.md §6.1.
# Multi-module repo driven by go.work. Targets iterate across
# every module using `go -C <dir>`.
# ============================================================

SHELL := /bin/bash
GO    ?= go

# Services with a build entrypoint (main.go). signal-service is P2.
SERVICES := \
  gateway-ws gateway-api \
  user-service auth-service \
  friend-service group-service \
  msg-service msg-router \
  presence-service push-service \
  media-service search-service \
  notice-service sync-worker

# Every Go module in the workspace (folders that contain go.mod).
MODULES := api internal \
  pkg/cache pkg/errs pkg/idempotent pkg/idgen \
  pkg/lock pkg/mq pkg/sharding pkg/trace \
  $(addprefix app/,$(SERVICES))

BIN_DIR := bin

.PHONY: help
help: ## Show available targets
	@grep -E '^[a-zA-Z_.%-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
	  awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-24s\033[0m %s\n", $$1, $$2}'

# ------------------------------------------------------------
# Local dependencies (docker-compose)
# ------------------------------------------------------------

.PHONY: up
up: ## Start local deps (MySQL/Redis/Kafka/ES/MinIO/etcd/Jaeger)
	@docker compose -f deploy/compose/docker-compose.yml up -d

.PHONY: down
down: ## Stop local deps
	@docker compose -f deploy/compose/docker-compose.yml down

.PHONY: logs
logs: ## Tail local deps logs
	@docker compose -f deploy/compose/docker-compose.yml logs -f

.PHONY: compose-config
compose-config: ## Validate docker-compose syntax
	@docker compose -f deploy/compose/docker-compose.yml config >/dev/null && echo "docker-compose syntax OK"

# ------------------------------------------------------------
# Code generation
# ------------------------------------------------------------

.PHONY: proto
proto: ## Generate Go stubs from api/**/*.proto
	@bash scripts/proto/gen.sh

# ------------------------------------------------------------
# MySQL migrations (golang-migrate)
# ------------------------------------------------------------

MYSQL_DSN ?= mysql://fanchat:fanchat@tcp(127.0.0.1:3306)/fanchat?multiStatements=true

.PHONY: migrate
migrate: ## Apply MySQL migrations up to latest
	@migrate -source "file://scripts/migration" -database "$(MYSQL_DSN)" up

.PHONY: migrate.down
migrate.down: ## Roll back a single migration step
	@migrate -source "file://scripts/migration" -database "$(MYSQL_DSN)" down 1

.PHONY: migrate.version
migrate.version: ## Show current migration version
	@migrate -source "file://scripts/migration" -database "$(MYSQL_DSN)" version

# ------------------------------------------------------------
# Quality gates
# ------------------------------------------------------------

.PHONY: lint
lint: ## Run golangci-lint across every module
	@set -e; for m in $(MODULES); do \
	  echo "[lint] $$m"; \
	  (cd $$m && golangci-lint run --config $(CURDIR)/.golangci.yml ./...); \
	done

.PHONY: test
test: ## Run unit tests across every module (race + coverage)
	@set -e; for m in $(MODULES); do \
	  echo "[test] $$m"; \
	  (cd $$m && $(GO) test -race -cover ./...); \
	done

.PHONY: test-integration
test-integration: ## Integration tests (testcontainers) — tagged
	@set -e; for m in $(MODULES); do \
	  (cd $$m && $(GO) test -race -tags=integration ./...); \
	done

.PHONY: vet
vet: ## go vet across every module
	@set -e; for m in $(MODULES); do \
	  echo "[vet] $$m"; \
	  (cd $$m && $(GO) vet ./...); \
	done

.PHONY: fmt
fmt: ## gofmt -w across every module
	@for m in $(MODULES); do (cd $$m && gofmt -w .); done

# ------------------------------------------------------------
# Build
# ------------------------------------------------------------

.PHONY: build
build: $(addprefix build.,$(SERVICES)) ## Build every service into bin/

build.%: ## Build a single service, e.g. `make build.msg-service`
	@mkdir -p $(BIN_DIR)
	@echo "[build] $*"
	@(cd app/$* && $(GO) build -o $(CURDIR)/$(BIN_DIR)/$* .)

# ------------------------------------------------------------
# Run services locally (no containerisation)
# ------------------------------------------------------------

run.%: ## Run a service in-process, e.g. `make run.msg-service`
	@(cd app/$* && $(GO) run .)

# ------------------------------------------------------------
# Docker images
# ------------------------------------------------------------

docker.%: ## Build the Docker image for a service
	@docker build -f deploy/docker/Dockerfile.service \
	  --build-arg SERVICE=$* \
	  -t fanchat/$*:latest .

.PHONY: docker-all
docker-all: $(addprefix docker.,$(SERVICES)) ## Build images for every service

# ------------------------------------------------------------
# Clean
# ------------------------------------------------------------

.PHONY: clean
clean: ## Remove bin/ dist/ and coverage output
	@rm -rf $(BIN_DIR) dist/ coverage.* *.out

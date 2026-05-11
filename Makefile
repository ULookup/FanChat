# ============================================================
# FanChat Makefile
# ============================================================
# 说明：这是初始化骨架，具体目标由 scaffold-engineer Agent 在 M0 补齐。
# 规范约定见 CLAUDE.md §6.1。
# ============================================================

SHELL := /bin/bash
GO    ?= go

# 服务列表（与 app/ 下目录保持一致）
SERVICES := \
  gateway-ws gateway-api \
  user-service auth-service \
  friend-service group-service \
  msg-service msg-router \
  presence-service media-service \
  search-service notice-service \
  signal-service sync-worker

.PHONY: help
help: ## 显示可用命令
	@grep -E '^[a-zA-Z_.-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
	  awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-24s\033[0m %s\n", $$1, $$2}'

# ------------------------------------------------------------
# 开发环境
# ------------------------------------------------------------

.PHONY: up
up: ## 启动本地依赖（MySQL/Redis/Kafka/ES/MinIO/etcd）
	@docker compose -f deploy/compose/docker-compose.yml up -d

.PHONY: down
down: ## 停止本地依赖
	@docker compose -f deploy/compose/docker-compose.yml down

.PHONY: logs
logs: ## 查看依赖日志
	@docker compose -f deploy/compose/docker-compose.yml logs -f

# ------------------------------------------------------------
# 代码生成
# ------------------------------------------------------------

.PHONY: proto
proto: ## 生成 proto -> Go 代码
	@bash scripts/proto/gen.sh

.PHONY: migrate
migrate: ## 执行 MySQL migration
	@echo "TODO: scaffold-engineer 补齐 migration 工具"

# ------------------------------------------------------------
# 质量门禁
# ------------------------------------------------------------

.PHONY: lint
lint: ## 运行 golangci-lint
	@golangci-lint run ./...

.PHONY: test
test: ## 单元测试
	@$(GO) test -race -cover ./...

.PHONY: test-integration
test-integration: ## 集成测试（testcontainers）
	@$(GO) test -race -tags=integration ./...

.PHONY: vet
vet: ## go vet
	@$(GO) vet ./...

# ------------------------------------------------------------
# 运行服务（run.<service>）
# ------------------------------------------------------------

run.%: ## 启动单个服务，如 make run.msg-service
	@$(GO) run ./app/$*

# ------------------------------------------------------------
# Docker 镜像
# ------------------------------------------------------------

docker.%: ## 构建服务镜像，如 make docker.msg-service
	@docker build -f deploy/docker/Dockerfile.service \
	  --build-arg SERVICE=$* \
	  -t fanchat/$*:latest .

.PHONY: docker-all
docker-all: $(addprefix docker.,$(SERVICES)) ## 构建所有服务镜像

# ------------------------------------------------------------
# 清理
# ------------------------------------------------------------

.PHONY: clean
clean: ## 清理构建产物
	@rm -rf bin/ dist/ coverage.* *.out

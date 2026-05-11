# Service Docker Images

在 M0 阶段，由 scaffold-engineer Agent 提交通用 `Dockerfile.service`，
支持通过 `--build-arg SERVICE=<name>` 构建任意 `app/<name>` 服务。

## 预期形态（仅示意，非最终内容）

```dockerfile
# Multi-stage build
FROM golang:1.22-alpine AS builder
ARG SERVICE
WORKDIR /src
COPY . .
RUN go build -o /out/app ./app/${SERVICE}

FROM gcr.io/distroless/static:nonroot
COPY --from=builder /out/app /app
USER nonroot
ENTRYPOINT ["/app"]
```

## 要求

- 镜像必须以非 root 用户运行（distroless 或 alpine + su-exec）。
- 必须静态编译（CGO_ENABLED=0）。
- 对外只暴露业务端口，不暴露 debug/pprof。
- 日志打 stdout，由 K8s 收集。

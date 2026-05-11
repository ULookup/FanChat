# Kubernetes Deployment

在 M5 阶段，由 sre-engineer Agent 完成 Helm Chart。

## 目录预期

```
deploy/k8s/
├── charts/
│   ├── gateway-ws/
│   ├── gateway-api/
│   ├── user-service/
│   └── ...
├── umbrella/              # 总 Chart
└── overlays/
    ├── dev/
    ├── staging/
    └── prod/
```

## 基线要求

- 每个服务独立 Deployment + Service。
- `gateway-ws` 建议 StatefulSet（便于连接保持） —— 由 sre-engineer 评估决定。
- 所有服务暴露 `/metrics` 和 `/healthz`。
- 启用 HPA（CPU 70%）。
- ConfigMap 来自 etcd 或独立 ConfigMap，不要把配置写死在镜像里。
- Secret 用 Sealed Secrets 或外部 KMS。
- 规范详见 `docs/arch.md §6`。

#!/usr/bin/env bash
# 生成 Go 代码的脚手架占位版
# 由 scaffold-engineer Agent 在 M0 阶段完善。
set -euo pipefail

cd "$(dirname "$0")/../.."

echo "[proto] scaffold placeholder — scaffold-engineer 请在 M0 补齐"
echo "[proto] 预期：遍历 api/**/*.proto，调用 protoc 生成 *.pb.go / *_grpc.pb.go / *.pb.gw.go"

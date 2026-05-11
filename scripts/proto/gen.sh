#!/usr/bin/env bash
# Generate Protobuf -> Go stubs using buf.
#
# Usage: scripts/proto/gen.sh
# Requires: buf, protoc-gen-go, protoc-gen-go-grpc, protoc-gen-grpc-gateway,
#           protoc-gen-openapiv2 (installed under $GOPATH/bin or PATH).
#
# Outputs:
#   api/<svc>/v1/*.pb.go            (google.golang.org/protobuf)
#   api/<svc>/v1/*_grpc.pb.go       (grpc-go)
#   api/<svc>/v1/*.pb.gw.go         (grpc-gateway, only where HTTP annotations exist)
#   docs/openapi/fanchat.swagger.json

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

# Ensure Go bins are on PATH (CI / non-interactive shells may miss them).
export PATH="${PATH}:/usr/local/go/bin:${HOME}/go/bin"

cd "${REPO_ROOT}"

echo "[proto] buf dep update"
buf dep update >/dev/null

echo "[proto] buf lint"
buf lint

echo "[proto] buf generate"
mkdir -p docs/openapi
buf generate

# Services without HTTP annotations must not carry an empty .pb.gw.go file.
# Remove gateway stubs for services that do not expose REST routes.
for svc in presence notice ws; do
  rm -f api/${svc}/v1/*.pb.gw.go
done

echo "[proto] done"

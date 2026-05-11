# signal-service (P2 placeholder)

Audio/video signalling service. **Intentionally empty in M0–M1**.

This directory exists so that ownership, CI globbing, and the service matrix
stay consistent, but no code lives here yet:

- No `go.mod` → not listed in `go.work`.
- No `main.go` → not built by `make build`.
- Port `9012` (see `docs/arch.md §2`) is reserved.

The corresponding `internal/signal/` sibling is also a placeholder; see
its `.gitkeep` + this README for scope.

## Scope (P2)

- WebRTC signalling (offer/answer/ICE candidates)
- Room management
- Integration with an SFU (selection TBD — likely Pion-SFU or Mediasoup)

Work begins only after M5 (K8s + observability) has shipped.

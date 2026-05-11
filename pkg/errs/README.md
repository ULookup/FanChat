# pkg/errs

Unified error type and global error-code registry.

## Responsibilities

- Define the numeric error-code space (see `codes.go` + `docs/api.md §4`).
- Provide a single `*Error` struct with `Code / Message / Cause`.
- Provide `IsCode(err, code)` helper that traverses `errors.Is / errors.As`.

## Rules

- **Never return a bare `errors.New`** from service code — wrap with `errs.New`
  or `errs.Wrap` so the API layer can translate it.
- **Never invent new numeric codes inline.** Add them to `codes.go` first, then
  update `docs/api.md §4`.
- Gateway/interceptors (to be added in M1) translate `*Error` → HTTP status
  and gRPC status.

## Public API

| Symbol | Purpose |
|---|---|
| `Error{Code, Message, Cause}` | Canonical error struct. |
| `New(code, message) *Error`   | Build without cause. |
| `Wrap(code, message, cause)`  | Build with wrapped cause. |
| `IsCode(err, code) bool`      | Match by code across wraps. |
| `DefaultMessage(code) string` | Fallback human message. |
| `CodeXxx` constants            | Canonical code values. |

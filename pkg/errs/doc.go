// Package errs defines FanChat's unified error type and global error codes.
//
// Every service MUST return errors built with this package so the API
// gateway can translate them to a consistent REST payload and so the gRPC
// interceptor can emit matching status codes.
//
// The code space is registered in docs/api.md §4 — do NOT invent new magic
// numbers ad-hoc; add them here first.
package errs

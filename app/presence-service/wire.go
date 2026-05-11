//go:build wireinject
// +build wireinject

// Package main — presence-service wire graph.
//
// M0 placeholder: wire is declared but not yet wired. Each service will
// grow providers for its dao / cache / event / service layers as those
// arrive in M1+. Run 'wire' only when this file contains real provider
// sets — the build tag above excludes it from normal 'go build'.
package main

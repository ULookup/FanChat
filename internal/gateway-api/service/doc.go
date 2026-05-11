// Package service is the service layer of the gateway-api service.
//
// Responsibilities (M0 placeholder):
//   - biz:     pure business rules, no framework deps.
//   - service: gRPC handler thin layer (PB <-> domain).
//   - dao:     MySQL / durable storage access.
//   - cache:   Redis access and cache invalidation policy.
//   - event:   Kafka producer / consumer bindings.
//
// This file is a scaffold placeholder. Business code arrives in M1+.
package service

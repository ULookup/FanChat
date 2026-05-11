// Package mq is FanChat's thin wrapper around github.com/segmentio/kafka-go.
//
// Kafka is the only queue/stream system in FanChat (CLAUDE.md §1). This
// package centralises:
//   - Producer / Consumer constructors tuned for IM workloads.
//   - Tracing / logging interceptors.
//   - Standard retry + DLQ policy.
//
// Topic / partition / key rules are listed in docs/arch.md §3.3. New topics
// require an ADR — never create a topic inline.
package mq

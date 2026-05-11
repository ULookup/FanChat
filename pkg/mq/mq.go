package mq

import (
	"context"
	"errors"
)

// ErrNotImplemented is returned by scaffold methods in M0.
var ErrNotImplemented = errors.New("mq: not implemented")

// Message is the minimal envelope passed to consumer handlers.
// Fields intentionally mirror kafka-go's Message.
type Message struct {
	Topic     string
	Partition int
	Offset    int64
	Key       []byte
	Value     []byte
	Headers   map[string]string
}

// Producer publishes messages into Kafka topics.
//
// Partition-key semantics are enforced by callers: supply `key` = conv_id
// / owner_id / uid per docs/arch.md §3.3.
type Producer interface {
	// Publish writes a single record synchronously. Returns only after
	// the broker acknowledges per the writer's RequiredAcks setting.
	Publish(ctx context.Context, topic string, key, value []byte) error

	// Close flushes and releases the underlying writer.
	Close() error
}

// Consumer subscribes to a topic under a consumer group and dispatches
// records to handler. Single-partition / single-goroutine serial processing
// is the default — use a keyed worker pool if ordering permits parallelism.
type Consumer interface {
	// Subscribe blocks until ctx is cancelled or an unrecoverable error.
	// handler returns error → record is NOT committed, kafka-go will
	// redeliver on the next fetch.
	Subscribe(ctx context.Context, topic, group string, handler Handler) error

	// Close stops the reader and releases resources.
	Close() error
}

// Handler is the consumer callback type.
type Handler func(ctx context.Context, msg Message) error

// --- stub constructors for M0 -----------------------------------------

type stubProducer struct{}

// NewStubProducer returns a Producer that fails loud; use in wire graphs.
func NewStubProducer() Producer { return stubProducer{} }

func (stubProducer) Publish(_ context.Context, _ string, _, _ []byte) error {
	return ErrNotImplemented
}
func (stubProducer) Close() error { return nil }

type stubConsumer struct{}

// NewStubConsumer returns a Consumer that fails loud; use in wire graphs.
func NewStubConsumer() Consumer { return stubConsumer{} }

func (stubConsumer) Subscribe(_ context.Context, _, _ string, _ Handler) error {
	return ErrNotImplemented
}
func (stubConsumer) Close() error { return nil }

// --- real kafka-go constructors are in kafka.go ------------------------

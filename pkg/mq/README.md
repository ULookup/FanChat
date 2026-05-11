# pkg/mq

Thin wrapper over `github.com/segmentio/kafka-go`. Only MQ client in the repo.

## Why a wrapper

- Central place for tracing / logging interceptors.
- Enforces the topic / partition-key registry from `docs/arch.md §3.3`.
- Lets us swap broker clients in the future without mass-edit.

## Rules

- **Never import `github.com/segmentio/kafka-go` directly from business
  code.** Go through `mq.Producer / mq.Consumer`.
- **Never introduce a second Kafka client** (Sarama, confluent-kafka-go are
  banned — CLAUDE.md §1).
- Partition key MUST match the topic's convention:
  `msg.send` → `conv_id`, `msg.inbox` → `owner_id`, `msg.fanout` → `receiver_uid`.
- Consumers default to single-partition-single-goroutine serial processing.
  Parallelism inside a partition requires a key-hash worker pool.

## M0 status

Interface + Stub constructors only. Real kafka-go wiring lands in M2.

## Public API

| Symbol | Purpose |
|---|---|
| `Producer.Publish(ctx, topic, key, value) error` | Synchronous write. |
| `Consumer.Subscribe(ctx, topic, group, handler) error` | Group consumer. |
| `Message{Topic,Partition,Offset,Key,Value,Headers}` | Handler input. |
| `ProducerConfig / ConsumerConfig`                  | Construction args. |
| `NewStubProducer() / NewStubConsumer()`            | Scaffold placeholders. |
| `NewKafkaProducer / NewKafkaConsumer`              | Production ctors (stubbed). |

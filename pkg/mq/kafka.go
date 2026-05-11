package mq

// This file will host the real github.com/segmentio/kafka-go wiring.
//
// The constructors stay tiny (BrokerAddrs / topic / consumer-group) so that
// caller code can be rewritten to use the library's native primitives
// directly if a service ever needs something this wrapper doesn't expose.
//
// M0 keeps the kafka-go dependency out of the module graph until msg-router
// pulls it in — `go.mod` will grow a single require line at that point.

// ProducerConfig describes the minimum knobs to build a Kafka writer.
type ProducerConfig struct {
	Brokers      []string
	ClientID     string
	RequiredAcks int  // -1 = all, 0 = none, 1 = leader
	Async        bool // true → kafka-go `Async: true`
}

// ConsumerConfig describes the minimum knobs to build a Kafka reader.
type ConsumerConfig struct {
	Brokers  []string
	ClientID string
	GroupID  string
	// MinBytes / MaxBytes / MaxWait bindings land with the real ctor.
}

// NewKafkaProducer is a placeholder — it returns the stub until M2.
func NewKafkaProducer(_ ProducerConfig) Producer { return NewStubProducer() }

// NewKafkaConsumer is a placeholder — it returns the stub until M2.
func NewKafkaConsumer(_ ConsumerConfig) Consumer { return NewStubConsumer() }

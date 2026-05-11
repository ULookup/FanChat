package idgen

import (
	"context"
	"errors"
)

// SeqGen issues monotone per-conversation sequence numbers.
//
// The canonical implementation is Redis INCR on `conv:seq:{conv_id}`. The
// interface is abstracted so tests can use an in-memory fake, and so we can
// swap in a sharded or sequence-file-backed implementation later without
// touching callers.
type SeqGen interface {
	// NextSeq returns the next seq for convID. Implementations MUST guarantee:
	//   1. Strict monotonicity per convID.
	//   2. Atomicity across concurrent callers.
	//   3. Idempotent failure semantics — a partial call must not skip ids
	//      in a way that breaks consumers' gap-detection.
	NextSeq(ctx context.Context, convID int64) (int64, error)
}

// ErrNotImplemented signals a skeleton method awaiting real implementation.
// Returned by the placeholder seq generator in this scaffold; production
// code paths MUST inject a real SeqGen.
var ErrNotImplemented = errors.New("idgen: not implemented")

// stubSeqGen is a placeholder that always returns ErrNotImplemented. It is
// exported only via NewStubSeqGen so business code fails loudly in unit
// tests if the real implementation was not wired up.
type stubSeqGen struct{}

// NewStubSeqGen returns a SeqGen that refuses every call. Use in wire-graph
// scaffolding before the Redis-backed implementation lands.
func NewStubSeqGen() SeqGen { return stubSeqGen{} }

func (stubSeqGen) NextSeq(_ context.Context, _ int64) (int64, error) {
	return 0, ErrNotImplemented
}

// Package idempotent provides a single-execution guard for write-type
// operations.
//
// FanChat requires every write gRPC to be idempotent under retries
// (CLAUDE.md §3.3). The canonical pattern is:
//
//	err := idem.Once(ctx, "msg:send:"+clientMsgID, 24*time.Hour, func() error {
//	    return bizLayer.Send(...)
//	})
//
// The implementation uses Redis `SET NX PX`: the first caller wins and runs
// fn; concurrent retries see the key and return ErrDuplicate, which the
// service layer converts to a "same response as the original call" — either
// by looking up the prior result or by re-running a deterministic read.
package idempotent

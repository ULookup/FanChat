// Package lock provides the FanChat distributed lock primitive.
//
// The design is documented in docs/decisions/ADR-002-no-redlock.md. In
// short: single Redis Cluster + Lua-atomic SETNX + watchdog auto-renew +
// reentrancy via a holder-id stored in the lock value.
//
// All distributed locks in FanChat MUST use this package. Raw SETNX,
// go-redis `SetNX`, or ad-hoc retry loops are forbidden (see CLAUDE.md §3.2).
package lock

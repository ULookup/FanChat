// Package sharding provides deterministic table routing for FanChat's
// pre-sharded tables.
//
// Two families of tables are sharded:
//
//   - message_{00..15}       routed by conv_id  % 16
//   - user_msg_inbox_{00..15} routed by owner_id % 16
//
// All access to these tables MUST go through this package — it is the only
// place in the codebase that knows the concrete physical table names.
package sharding

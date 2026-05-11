package sharding

import "fmt"

// MsgShardCount is the number of physical message_* tables. Changing this
// value requires a full re-shard — it is effectively a compile-time constant.
const MsgShardCount = 16

// InboxShardCount mirrors MsgShardCount for user_msg_inbox_* tables.
const InboxShardCount = 16

// MsgTable returns the physical message_* table name for a conversation id.
// Negative ids are normalised so both positive and negative snowflake ids
// hash to the same bucket.
func MsgTable(convID int64) string {
	return fmt.Sprintf("message_%02d", shard(convID, MsgShardCount))
}

// InboxTable returns the physical user_msg_inbox_* table name for an owner.
func InboxTable(ownerID int64) string {
	return fmt.Sprintf("user_msg_inbox_%02d", shard(ownerID, InboxShardCount))
}

// shard folds a signed id into [0, n).
func shard(id int64, n int) int {
	if n <= 0 {
		return 0
	}
	m := int(id % int64(n))
	if m < 0 {
		m += n
	}
	return m
}

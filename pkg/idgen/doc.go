// Package idgen centralises id generation for FanChat.
//
// Two kinds of identifiers live here:
//
//   - Snowflake ids: 64-bit globally unique ids, used for server_msg_id,
//     notice_id and any other cross-service primary key.
//   - Per-conversation sequence numbers (`seq`): monotone 64-bit counters
//     generated via Redis INCR, used to guarantee intra-conversation
//     ordering — see CLAUDE.md §3.4.
package idgen

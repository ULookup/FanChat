package sharding

import "testing"

func TestMsgTable(t *testing.T) {
	cases := []struct {
		conv int64
		want string
	}{
		{0, "message_00"},
		{15, "message_15"},
		{16, "message_00"},
		{-1, "message_15"}, // negative folds back into [0,16)
		{1_000_000_000, "message_00"},
	}
	for _, c := range cases {
		if got := MsgTable(c.conv); got != c.want {
			t.Errorf("MsgTable(%d) = %s, want %s", c.conv, got, c.want)
		}
	}
}

func TestInboxTable(t *testing.T) {
	if got := InboxTable(42); got != "user_msg_inbox_10" {
		t.Errorf("InboxTable(42) = %s, want user_msg_inbox_10", got)
	}
	if got := InboxTable(0); got != "user_msg_inbox_00" {
		t.Errorf("InboxTable(0) = %s, want user_msg_inbox_00", got)
	}
}

func TestShardCounts(t *testing.T) {
	if MsgShardCount != 16 || InboxShardCount != 16 {
		t.Fatalf("shard counts locked at 16 (schema dependency)")
	}
}

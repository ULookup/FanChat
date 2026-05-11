package idgen

import (
	"fmt"

	"github.com/bwmarrin/snowflake"
)

// Snowflake wraps github.com/bwmarrin/snowflake and produces monotone 63-bit ids.
// It is safe for concurrent use.
type Snowflake struct {
	node *snowflake.Node
}

// NewSnowflake creates a Snowflake generator bound to a given node id.
// Valid range is [0, 1023]; production deployments typically derive node id
// from the pod ordinal / host hash.
func NewSnowflake(nodeID int64) (*Snowflake, error) {
	if nodeID < 0 || nodeID > 1023 {
		return nil, fmt.Errorf("idgen: nodeID %d out of range [0,1023]", nodeID)
	}
	n, err := snowflake.NewNode(nodeID)
	if err != nil {
		return nil, fmt.Errorf("idgen: new snowflake node: %w", err)
	}
	return &Snowflake{node: n}, nil
}

// NewID returns the next snowflake id.
func (s *Snowflake) NewID() int64 {
	return s.node.Generate().Int64()
}

-- conversation: one row per 1:1 or group conversation; conv_id is snowflake.
CREATE TABLE IF NOT EXISTS `conversation` (
  `conv_id`       BIGINT       NOT NULL,
  `type`          TINYINT      NOT NULL COMMENT '1=single 2=group',
  `peer_a`        BIGINT       NOT NULL DEFAULT 0 COMMENT 'uid (type=1) or 0',
  `peer_b`        BIGINT       NOT NULL DEFAULT 0 COMMENT 'uid (type=1) or 0',
  `gid`           BIGINT       NOT NULL DEFAULT 0 COMMENT 'gid (type=2) or 0',
  `last_msg_id`   BIGINT       NOT NULL DEFAULT 0,
  `last_msg_seq`  BIGINT       NOT NULL DEFAULT 0,
  `last_msg_at`   BIGINT       NOT NULL DEFAULT 0,
  `created_at`    BIGINT       NOT NULL,
  `updated_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`conv_id`),
  UNIQUE KEY `uk_single` (`type`, `peer_a`, `peer_b`),
  UNIQUE KEY `uk_group`  (`type`, `gid`),
  KEY `idx_last_msg_at` (`last_msg_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

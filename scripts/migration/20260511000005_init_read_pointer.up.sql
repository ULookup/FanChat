-- read_pointer: per-(uid, conv_id) last-read seq. Redis is SoT for unread;
-- this table is the durable dump-target (see docs/arch.md §4.3).
CREATE TABLE IF NOT EXISTS `read_pointer` (
  `uid`           BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `last_read_seq` BIGINT       NOT NULL DEFAULT 0,
  `updated_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`uid`, `conv_id`),
  KEY `idx_conv` (`conv_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

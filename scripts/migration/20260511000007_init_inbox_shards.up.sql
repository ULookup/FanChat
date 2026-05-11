-- user_msg_inbox_{00..15}: write-fanout recipient index, sharded by owner_id % 16.
-- One row per (owner_uid, server_msg_id). Consumed by pull-history + unread-sync.
CREATE TABLE IF NOT EXISTS `user_msg_inbox_00` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `owner_id`      BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `server_msg_id` BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_owner_msg`    (`owner_id`, `server_msg_id`),
  KEY          `idx_owner_seq`  (`owner_id`, `conv_id`, `seq`),
  KEY          `idx_owner_time` (`owner_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `user_msg_inbox_01` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `owner_id`      BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `server_msg_id` BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_owner_msg`    (`owner_id`, `server_msg_id`),
  KEY          `idx_owner_seq`  (`owner_id`, `conv_id`, `seq`),
  KEY          `idx_owner_time` (`owner_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `user_msg_inbox_02` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `owner_id`      BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `server_msg_id` BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_owner_msg`    (`owner_id`, `server_msg_id`),
  KEY          `idx_owner_seq`  (`owner_id`, `conv_id`, `seq`),
  KEY          `idx_owner_time` (`owner_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `user_msg_inbox_03` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `owner_id`      BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `server_msg_id` BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_owner_msg`    (`owner_id`, `server_msg_id`),
  KEY          `idx_owner_seq`  (`owner_id`, `conv_id`, `seq`),
  KEY          `idx_owner_time` (`owner_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `user_msg_inbox_04` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `owner_id`      BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `server_msg_id` BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_owner_msg`    (`owner_id`, `server_msg_id`),
  KEY          `idx_owner_seq`  (`owner_id`, `conv_id`, `seq`),
  KEY          `idx_owner_time` (`owner_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `user_msg_inbox_05` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `owner_id`      BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `server_msg_id` BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_owner_msg`    (`owner_id`, `server_msg_id`),
  KEY          `idx_owner_seq`  (`owner_id`, `conv_id`, `seq`),
  KEY          `idx_owner_time` (`owner_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `user_msg_inbox_06` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `owner_id`      BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `server_msg_id` BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_owner_msg`    (`owner_id`, `server_msg_id`),
  KEY          `idx_owner_seq`  (`owner_id`, `conv_id`, `seq`),
  KEY          `idx_owner_time` (`owner_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `user_msg_inbox_07` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `owner_id`      BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `server_msg_id` BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_owner_msg`    (`owner_id`, `server_msg_id`),
  KEY          `idx_owner_seq`  (`owner_id`, `conv_id`, `seq`),
  KEY          `idx_owner_time` (`owner_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `user_msg_inbox_08` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `owner_id`      BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `server_msg_id` BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_owner_msg`    (`owner_id`, `server_msg_id`),
  KEY          `idx_owner_seq`  (`owner_id`, `conv_id`, `seq`),
  KEY          `idx_owner_time` (`owner_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `user_msg_inbox_09` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `owner_id`      BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `server_msg_id` BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_owner_msg`    (`owner_id`, `server_msg_id`),
  KEY          `idx_owner_seq`  (`owner_id`, `conv_id`, `seq`),
  KEY          `idx_owner_time` (`owner_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `user_msg_inbox_10` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `owner_id`      BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `server_msg_id` BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_owner_msg`    (`owner_id`, `server_msg_id`),
  KEY          `idx_owner_seq`  (`owner_id`, `conv_id`, `seq`),
  KEY          `idx_owner_time` (`owner_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `user_msg_inbox_11` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `owner_id`      BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `server_msg_id` BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_owner_msg`    (`owner_id`, `server_msg_id`),
  KEY          `idx_owner_seq`  (`owner_id`, `conv_id`, `seq`),
  KEY          `idx_owner_time` (`owner_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `user_msg_inbox_12` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `owner_id`      BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `server_msg_id` BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_owner_msg`    (`owner_id`, `server_msg_id`),
  KEY          `idx_owner_seq`  (`owner_id`, `conv_id`, `seq`),
  KEY          `idx_owner_time` (`owner_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `user_msg_inbox_13` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `owner_id`      BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `server_msg_id` BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_owner_msg`    (`owner_id`, `server_msg_id`),
  KEY          `idx_owner_seq`  (`owner_id`, `conv_id`, `seq`),
  KEY          `idx_owner_time` (`owner_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `user_msg_inbox_14` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `owner_id`      BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `server_msg_id` BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_owner_msg`    (`owner_id`, `server_msg_id`),
  KEY          `idx_owner_seq`  (`owner_id`, `conv_id`, `seq`),
  KEY          `idx_owner_time` (`owner_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `user_msg_inbox_15` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `owner_id`      BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `server_msg_id` BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_owner_msg`    (`owner_id`, `server_msg_id`),
  KEY          `idx_owner_seq`  (`owner_id`, `conv_id`, `seq`),
  KEY          `idx_owner_time` (`owner_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

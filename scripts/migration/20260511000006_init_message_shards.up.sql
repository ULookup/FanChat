-- message_{00..15}: sharded by conv_id % 16. Routed via pkg/sharding.
-- Schema must remain IDENTICAL across shards (index, types, defaults).
CREATE TABLE IF NOT EXISTS `message_00` (
  `server_msg_id` BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `sender_id`     BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `client_msg_id` VARCHAR(64)  NOT NULL,
  `type`          TINYINT      NOT NULL,
  `content`       BLOB,
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0=normal 1=recalled',
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`server_msg_id`),
  UNIQUE KEY `uk_client`   (`sender_id`, `client_msg_id`),
  UNIQUE KEY `uk_conv_seq` (`conv_id`, `seq`),
  KEY `idx_conv_created`   (`conv_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `message_01` (
  `server_msg_id` BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `sender_id`     BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `client_msg_id` VARCHAR(64)  NOT NULL,
  `type`          TINYINT      NOT NULL,
  `content`       BLOB,
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0=normal 1=recalled',
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`server_msg_id`),
  UNIQUE KEY `uk_client`   (`sender_id`, `client_msg_id`),
  UNIQUE KEY `uk_conv_seq` (`conv_id`, `seq`),
  KEY `idx_conv_created`   (`conv_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `message_02` (
  `server_msg_id` BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `sender_id`     BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `client_msg_id` VARCHAR(64)  NOT NULL,
  `type`          TINYINT      NOT NULL,
  `content`       BLOB,
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0=normal 1=recalled',
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`server_msg_id`),
  UNIQUE KEY `uk_client`   (`sender_id`, `client_msg_id`),
  UNIQUE KEY `uk_conv_seq` (`conv_id`, `seq`),
  KEY `idx_conv_created`   (`conv_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `message_03` (
  `server_msg_id` BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `sender_id`     BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `client_msg_id` VARCHAR(64)  NOT NULL,
  `type`          TINYINT      NOT NULL,
  `content`       BLOB,
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0=normal 1=recalled',
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`server_msg_id`),
  UNIQUE KEY `uk_client`   (`sender_id`, `client_msg_id`),
  UNIQUE KEY `uk_conv_seq` (`conv_id`, `seq`),
  KEY `idx_conv_created`   (`conv_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `message_04` (
  `server_msg_id` BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `sender_id`     BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `client_msg_id` VARCHAR(64)  NOT NULL,
  `type`          TINYINT      NOT NULL,
  `content`       BLOB,
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0=normal 1=recalled',
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`server_msg_id`),
  UNIQUE KEY `uk_client`   (`sender_id`, `client_msg_id`),
  UNIQUE KEY `uk_conv_seq` (`conv_id`, `seq`),
  KEY `idx_conv_created`   (`conv_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `message_05` (
  `server_msg_id` BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `sender_id`     BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `client_msg_id` VARCHAR(64)  NOT NULL,
  `type`          TINYINT      NOT NULL,
  `content`       BLOB,
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0=normal 1=recalled',
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`server_msg_id`),
  UNIQUE KEY `uk_client`   (`sender_id`, `client_msg_id`),
  UNIQUE KEY `uk_conv_seq` (`conv_id`, `seq`),
  KEY `idx_conv_created`   (`conv_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `message_06` (
  `server_msg_id` BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `sender_id`     BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `client_msg_id` VARCHAR(64)  NOT NULL,
  `type`          TINYINT      NOT NULL,
  `content`       BLOB,
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0=normal 1=recalled',
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`server_msg_id`),
  UNIQUE KEY `uk_client`   (`sender_id`, `client_msg_id`),
  UNIQUE KEY `uk_conv_seq` (`conv_id`, `seq`),
  KEY `idx_conv_created`   (`conv_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `message_07` (
  `server_msg_id` BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `sender_id`     BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `client_msg_id` VARCHAR(64)  NOT NULL,
  `type`          TINYINT      NOT NULL,
  `content`       BLOB,
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0=normal 1=recalled',
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`server_msg_id`),
  UNIQUE KEY `uk_client`   (`sender_id`, `client_msg_id`),
  UNIQUE KEY `uk_conv_seq` (`conv_id`, `seq`),
  KEY `idx_conv_created`   (`conv_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `message_08` (
  `server_msg_id` BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `sender_id`     BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `client_msg_id` VARCHAR(64)  NOT NULL,
  `type`          TINYINT      NOT NULL,
  `content`       BLOB,
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0=normal 1=recalled',
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`server_msg_id`),
  UNIQUE KEY `uk_client`   (`sender_id`, `client_msg_id`),
  UNIQUE KEY `uk_conv_seq` (`conv_id`, `seq`),
  KEY `idx_conv_created`   (`conv_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `message_09` (
  `server_msg_id` BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `sender_id`     BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `client_msg_id` VARCHAR(64)  NOT NULL,
  `type`          TINYINT      NOT NULL,
  `content`       BLOB,
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0=normal 1=recalled',
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`server_msg_id`),
  UNIQUE KEY `uk_client`   (`sender_id`, `client_msg_id`),
  UNIQUE KEY `uk_conv_seq` (`conv_id`, `seq`),
  KEY `idx_conv_created`   (`conv_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `message_10` (
  `server_msg_id` BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `sender_id`     BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `client_msg_id` VARCHAR(64)  NOT NULL,
  `type`          TINYINT      NOT NULL,
  `content`       BLOB,
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0=normal 1=recalled',
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`server_msg_id`),
  UNIQUE KEY `uk_client`   (`sender_id`, `client_msg_id`),
  UNIQUE KEY `uk_conv_seq` (`conv_id`, `seq`),
  KEY `idx_conv_created`   (`conv_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `message_11` (
  `server_msg_id` BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `sender_id`     BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `client_msg_id` VARCHAR(64)  NOT NULL,
  `type`          TINYINT      NOT NULL,
  `content`       BLOB,
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0=normal 1=recalled',
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`server_msg_id`),
  UNIQUE KEY `uk_client`   (`sender_id`, `client_msg_id`),
  UNIQUE KEY `uk_conv_seq` (`conv_id`, `seq`),
  KEY `idx_conv_created`   (`conv_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `message_12` (
  `server_msg_id` BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `sender_id`     BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `client_msg_id` VARCHAR(64)  NOT NULL,
  `type`          TINYINT      NOT NULL,
  `content`       BLOB,
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0=normal 1=recalled',
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`server_msg_id`),
  UNIQUE KEY `uk_client`   (`sender_id`, `client_msg_id`),
  UNIQUE KEY `uk_conv_seq` (`conv_id`, `seq`),
  KEY `idx_conv_created`   (`conv_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `message_13` (
  `server_msg_id` BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `sender_id`     BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `client_msg_id` VARCHAR(64)  NOT NULL,
  `type`          TINYINT      NOT NULL,
  `content`       BLOB,
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0=normal 1=recalled',
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`server_msg_id`),
  UNIQUE KEY `uk_client`   (`sender_id`, `client_msg_id`),
  UNIQUE KEY `uk_conv_seq` (`conv_id`, `seq`),
  KEY `idx_conv_created`   (`conv_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `message_14` (
  `server_msg_id` BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `sender_id`     BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `client_msg_id` VARCHAR(64)  NOT NULL,
  `type`          TINYINT      NOT NULL,
  `content`       BLOB,
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0=normal 1=recalled',
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`server_msg_id`),
  UNIQUE KEY `uk_client`   (`sender_id`, `client_msg_id`),
  UNIQUE KEY `uk_conv_seq` (`conv_id`, `seq`),
  KEY `idx_conv_created`   (`conv_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `message_15` (
  `server_msg_id` BIGINT       NOT NULL,
  `conv_id`       BIGINT       NOT NULL,
  `sender_id`     BIGINT       NOT NULL,
  `seq`           BIGINT       NOT NULL,
  `client_msg_id` VARCHAR(64)  NOT NULL,
  `type`          TINYINT      NOT NULL,
  `content`       BLOB,
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0=normal 1=recalled',
  `created_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`server_msg_id`),
  UNIQUE KEY `uk_client`   (`sender_id`, `client_msg_id`),
  UNIQUE KEY `uk_conv_seq` (`conv_id`, `seq`),
  KEY `idx_conv_created`   (`conv_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

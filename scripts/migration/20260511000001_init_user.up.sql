-- user: accounts and profile.
CREATE TABLE IF NOT EXISTS `user` (
  `uid`         BIGINT       NOT NULL,
  `username`    VARCHAR(64)  NOT NULL,
  `password`    VARCHAR(128) NOT NULL,
  `nickname`    VARCHAR(64)  NOT NULL DEFAULT '',
  `avatar`      VARCHAR(255) NOT NULL DEFAULT '',
  `email`       VARCHAR(128) NOT NULL DEFAULT '',
  `phone`       VARCHAR(32)  NOT NULL DEFAULT '',
  `status`      TINYINT      NOT NULL DEFAULT 0 COMMENT '0=normal 1=disabled',
  `created_at`  BIGINT       NOT NULL,
  `updated_at`  BIGINT       NOT NULL,
  PRIMARY KEY (`uid`),
  UNIQUE KEY `uk_username` (`username`),
  KEY `idx_phone` (`phone`),
  KEY `idx_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

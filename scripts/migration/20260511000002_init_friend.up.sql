-- friend: directed relationship (uid -> friend_uid).
CREATE TABLE IF NOT EXISTS `friend` (
  `id`          BIGINT       NOT NULL AUTO_INCREMENT,
  `uid`         BIGINT       NOT NULL,
  `friend_uid`  BIGINT       NOT NULL,
  `remark`      VARCHAR(64)  NOT NULL DEFAULT '',
  `status`      TINYINT      NOT NULL DEFAULT 0 COMMENT '0=pending 1=accepted 2=blocked',
  `created_at`  BIGINT       NOT NULL,
  `updated_at`  BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_uid_friend` (`uid`, `friend_uid`),
  KEY `idx_friend_uid` (`friend_uid`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

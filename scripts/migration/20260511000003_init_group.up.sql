-- group_info: group metadata.
CREATE TABLE IF NOT EXISTS `group_info` (
  `gid`           BIGINT       NOT NULL,
  `name`          VARCHAR(128) NOT NULL,
  `avatar`        VARCHAR(255) NOT NULL DEFAULT '',
  `owner_uid`     BIGINT       NOT NULL,
  `announcement`  VARCHAR(1024) NOT NULL DEFAULT '',
  `member_count`  INT          NOT NULL DEFAULT 0,
  `created_at`    BIGINT       NOT NULL,
  `updated_at`    BIGINT       NOT NULL,
  PRIMARY KEY (`gid`),
  KEY `idx_owner` (`owner_uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- group_member: membership + role per group.
CREATE TABLE IF NOT EXISTS `group_member` (
  `id`                 BIGINT       NOT NULL AUTO_INCREMENT,
  `gid`                BIGINT       NOT NULL,
  `uid`                BIGINT       NOT NULL,
  `nickname_in_group`  VARCHAR(64)  NOT NULL DEFAULT '',
  `role`               TINYINT      NOT NULL DEFAULT 0 COMMENT '0=member 1=admin 2=owner',
  `joined_at`          BIGINT       NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_gid_uid` (`gid`, `uid`),
  KEY `idx_uid` (`uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- LavaAnimeLib 数据库初始化
-- 此脚本由 Docker MySQL 自动执行（/docker-entrypoint-initdb.d/）

-- 确保字符集
ALTER DATABASE lavaanime CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE lavaanime;

-- 番剧主表
CREATE TABLE IF NOT EXISTS `anime` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `year` TEXT NOT NULL COMMENT '年份索引',
  `type` TEXT NOT NULL COMMENT '类型索引（TV/剧场版/OVA等）',
  `name` TEXT NOT NULL COMMENT '目录名',
  `views` INT DEFAULT 0,
  `bgmid` TEXT COMMENT 'Bangumi 番组计划 ID',
  `nsfw` BOOLEAN DEFAULT FALSE,
  `title` TEXT COMMENT '显示标题',
  `deleted` BOOLEAN DEFAULT FALSE,
  `poster` TEXT COMMENT '封面图 URL（非 Bangumi 番剧用）'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bangumi 元数据缓存
CREATE TABLE IF NOT EXISTS `bangumi_data` (
  `bgmid` INT PRIMARY KEY,
  `relations_anime` LONGTEXT COMMENT '关联番剧 JSON',
  `subjects` LONGTEXT COMMENT 'Bangumi subject JSON',
  `characters` LONGTEXT COMMENT '角色信息 JSON',
  `update_time` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 追番
CREATE TABLE IF NOT EXISTS `follow` (
  `user_id` INT NOT NULL,
  `anime_id` INT NOT NULL,
  `status` INT NOT NULL DEFAULT 1 COMMENT '1=想看 2=在看 3=看过',
  `edit_time` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY `follow_un` (`user_id`, `anime_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 邀请码
CREATE TABLE IF NOT EXISTS `invite_code` (
  `code` VARCHAR(100) NOT NULL PRIMARY KEY,
  `code_user` INT COMMENT '使用者 ID',
  `code_creator` INT COMMENT '创建者 ID',
  `create_time` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `use_time` TIMESTAMP NULL,
  `expiration_time` TIMESTAMP NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 站点设置
CREATE TABLE IF NOT EXISTS `settings` (
  `key` VARCHAR(100) NOT NULL PRIMARY KEY,
  `value` TEXT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 用户 Token
CREATE TABLE IF NOT EXISTS `token` (
  `token` VARCHAR(256) NOT NULL PRIMARY KEY,
  `user` INT NOT NULL,
  `create_time` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `expiration_time` TIMESTAMP NOT NULL,
  `status` BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 用户
CREATE TABLE IF NOT EXISTS `user` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `email` VARCHAR(100) NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `password` VARCHAR(255) NOT NULL,
  `create_time` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `data` VARCHAR(2048),
  `settings` VARCHAR(2048)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 观看历史
CREATE TABLE IF NOT EXISTS `view_history` (
  `userID` INT NOT NULL,
  `animeID` INT NOT NULL,
  `fileName` VARCHAR(255),
  `episode` VARCHAR(16),
  `currentTime` INT,
  `totalTime` INT,
  `userIP` VARCHAR(64),
  `watchMethod` VARCHAR(32),
  `lastReportTime` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `useDrive` VARCHAR(64),
  UNIQUE KEY `view_history_un` (`userID`, `animeID`, `fileName`, `watchMethod`),
  INDEX `view_history_userID_IDX` (`userID`, `animeID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 上传消息（下载机上报）
CREATE TABLE IF NOT EXISTS `upload_message` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `index` TEXT NOT NULL,
  `animeID` INT,
  `bangumiID` INT,
  `fileName` TEXT,
  `messageSentStatus` BOOLEAN DEFAULT FALSE,
  `messageSkiped` BOOLEAN DEFAULT FALSE,
  `uploadTime` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`animeID`) REFERENCES `anime`(`id`) ON DELETE SET NULL,
  FOREIGN KEY (`bangumiID`) REFERENCES `bangumi_data`(`bgmid`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 浏览量统计
CREATE TABLE IF NOT EXISTS `views` (
  `id` INT NOT NULL,
  `ep` TEXT,
  `file` TEXT,
  `ip` TEXT,
  `user` INT,
  `time` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `type` TEXT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 插入默认邀请码（注册时使用）
INSERT IGNORE INTO `invite_code` (`code`, `code_creator`, `expiration_time`)
VALUES ('LAVA2026', NULL, DATE_ADD(NOW(), INTERVAL 365 DAY));

-- 插入默认站点设置
INSERT IGNORE INTO `settings` (`key`, `value`) VALUES
  ('siteName', '熔岩番剧库'),
  ('siteDescription', '自部署番剧媒体库'),
  ('enableRegister', 'true'),
  ('enableInviteCode', 'false');

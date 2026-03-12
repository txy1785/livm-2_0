-- 习惯打卡模块表结构（第十一阶段）
-- 说明：覆盖系统内置早睡/早起 + 用户自建时长/次数打卡 + 文字/图片备注
-- 适配：MySQL 8.x

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- 1) 系统内置模板（早睡 / 早起）
CREATE TABLE IF NOT EXISTS habit_template (
  id          BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
  code        VARCHAR(32) NOT NULL UNIQUE COMMENT '模板编码（early_sleep/early_wake）',
  name        VARCHAR(64) NOT NULL COMMENT '模板名称',
  description VARCHAR(255) COMMENT '模板描述',
  is_enabled  TINYINT NOT NULL DEFAULT 1 COMMENT '全局开关：1启用 0禁用',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  del_flag    TINYINT NOT NULL DEFAULT 0 COMMENT '删除标志：0未删除 1已删除'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='习惯系统模板表';

-- 2) 用户习惯（自建或启用模板）
CREATE TABLE IF NOT EXISTS habit (
  id           BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
  user_id      BIGINT NOT NULL COMMENT '用户ID',
  template_id  BIGINT NULL COMMENT '模板ID（系统内置早睡/早起）',
  name         VARCHAR(64) NOT NULL COMMENT '习惯名称',
  habit_type   TINYINT NOT NULL COMMENT '打卡类型：1时长打卡 2次数打卡',
  is_enabled   TINYINT NOT NULL DEFAULT 1 COMMENT '是否启用：1启用 0停用',
  target_value DECIMAL(10,2) NULL COMMENT '目标时长/次数（默认分钟）',
  unit         VARCHAR(16) NULL COMMENT '单位（分钟/小时/次）',
  total_count  INT NOT NULL DEFAULT 0 COMMENT '累计完成次数',
  create_time  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  del_flag     TINYINT NOT NULL DEFAULT 0 COMMENT '删除标志：0未删除 1已删除',
  INDEX idx_habit_user (user_id),
  INDEX idx_habit_template (template_id),
  CONSTRAINT fk_habit_template FOREIGN KEY (template_id)
    REFERENCES habit_template (id)
    ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户习惯表';

-- 3) 打卡记录（次数/时长）
CREATE TABLE IF NOT EXISTS habit_checkin (
  id           BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
  habit_id     BIGINT NOT NULL COMMENT '习惯ID',
  user_id      BIGINT NOT NULL COMMENT '用户ID',
  checkin_date DATE NOT NULL COMMENT '打卡日期',
  duration     INT NULL COMMENT '时长打卡完成分钟数',
  create_time  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  del_flag     TINYINT NOT NULL DEFAULT 0 COMMENT '删除标志：0未删除 1已删除',
  INDEX idx_checkin_habit_date (habit_id, checkin_date),
  INDEX idx_checkin_user_date (user_id, checkin_date),
  CONSTRAINT fk_checkin_habit FOREIGN KEY (habit_id)
    REFERENCES habit (id)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='习惯打卡记录表';

-- 4) 打卡备注（文字/图片）
CREATE TABLE IF NOT EXISTS habit_checkin_note (
  id          BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
  checkin_id  BIGINT NOT NULL COMMENT '打卡记录ID',
  note_type   TINYINT NOT NULL COMMENT '备注类型：1文字 2图片',
  content     VARCHAR(500) NULL COMMENT '文字备注内容',
  image_url   VARCHAR(512) NULL COMMENT '图片备注URL',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  del_flag    TINYINT NOT NULL DEFAULT 0 COMMENT '删除标志：0未删除 1已删除',
  INDEX idx_checkin_note (checkin_id),
  CONSTRAINT fk_note_checkin FOREIGN KEY (checkin_id)
    REFERENCES habit_checkin (id)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='习惯打卡备注表';

-- 5) 初始化系统模板
INSERT INTO habit_template (code, name, description, is_enabled)
VALUES
  ('early_sleep', '早睡', '建议 23:00 前入睡', 1),
  ('early_wake',  '早起', '建议 06:30 前起床', 1)
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  description = VALUES(description),
  is_enabled = VALUES(is_enabled);

SET FOREIGN_KEY_CHECKS = 1;

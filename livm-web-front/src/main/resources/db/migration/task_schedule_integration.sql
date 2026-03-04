-- ============================================
-- 任务与日程功能整合 - 数据库变更脚本
-- 执行日期: 2026-02-09
-- ============================================

-- 1. 待办表（task）新增字段
-- 1.1 添加关联日程ID字段（单个）
ALTER TABLE task 
ADD COLUMN schedule_id BIGINT COMMENT '关联的日程ID（单个）' AFTER status;

-- 1.2 添加关联日程ID列表（支持多个日程）
ALTER TABLE task 
ADD COLUMN schedule_ids VARCHAR(500) COMMENT '关联的日程ID列表（JSON数组）' AFTER schedule_id;

-- 1.3 添加deadline字段（截止时间，替代end_time）
ALTER TABLE task ADD COLUMN deadline DATETIME COMMENT '截止时间' AFTER task_desc;

-- 1.4 迁移数据：将end_time迁移到deadline
UPDATE task SET deadline = end_time WHERE end_time IS NOT NULL;

-- 1.5 添加索引
ALTER TABLE task ADD INDEX idx_schedule_id (schedule_id);

-- 2. 日程表（schedule）新增字段
-- 2.1 添加关联待办ID字段
ALTER TABLE schedule 
ADD COLUMN task_id BIGINT COMMENT '关联的待办ID' AFTER reminder;

-- 2.2 添加事件类型字段
ALTER TABLE schedule 
ADD COLUMN event_type TINYINT DEFAULT 1 COMMENT '事件类型：1-独立事件，2-待办执行' AFTER task_id;

-- 2.3 添加索引
ALTER TABLE schedule ADD INDEX idx_task_id (task_id);
ALTER TABLE schedule ADD INDEX idx_event_type (event_type);

-- 注意：
-- 1. 旧字段 start_time 和 end_time 暂时保留，后续可根据需要删除
-- 2. 如需删除旧字段，请先确认数据迁移完成后再执行：
--    ALTER TABLE task DROP COLUMN start_time;
--    ALTER TABLE task DROP COLUMN end_time;

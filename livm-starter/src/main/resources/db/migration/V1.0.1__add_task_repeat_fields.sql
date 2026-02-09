-- 为task表添加周期性任务相关字段
-- 执行时间：2026-02-08

-- 添加重复类型字段
ALTER TABLE `task` 
ADD COLUMN `repeat_type` INT NULL COMMENT '重复类型：1-每日，2-每周，3-每月，null或0-不重复' AFTER `user_id`;

-- 添加重复结束类型字段
ALTER TABLE `task` 
ADD COLUMN `repeat_end_type` INT NULL COMMENT '重复结束类型：1-永不结束，2-指定日期，3-重复次数' AFTER `repeat_type`;

-- 添加重复结束日期字段
ALTER TABLE `task` 
ADD COLUMN `repeat_end_date` DATETIME NULL COMMENT '重复结束日期' AFTER `repeat_end_type`;

-- 添加重复次数字段
ALTER TABLE `task` 
ADD COLUMN `repeat_count` INT NULL COMMENT '重复次数' AFTER `repeat_end_date`;

-- 添加父任务ID字段
ALTER TABLE `task` 
ADD COLUMN `parent_task_id` BIGINT NULL COMMENT '父任务ID（如果是周期性任务生成的实例，指向父任务）' AFTER `repeat_count`;

-- 添加索引（可选，提高查询性能）
CREATE INDEX `idx_parent_task_id` ON `task` (`parent_task_id`);
CREATE INDEX `idx_repeat_type` ON `task` (`repeat_type`);

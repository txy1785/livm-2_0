-- 创建操作日志表
-- 执行时间：2026-02-08

CREATE TABLE IF NOT EXISTS `operation_log` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` BIGINT NOT NULL COMMENT '用户ID',
    `username` VARCHAR(50) COMMENT '用户名',
    `operation_type` INT NOT NULL COMMENT '操作类型：1-登录，2-登出，3-新增，4-修改，5-删除，6-查询',
    `operation_module` VARCHAR(50) COMMENT '操作模块：如任务管理、财务管理等',
    `operation_content` VARCHAR(500) COMMENT '操作内容',
    `request_method` VARCHAR(10) COMMENT '请求方法：GET、POST、PUT、DELETE等',
    `request_url` VARCHAR(500) COMMENT '请求URL',
    `request_params` TEXT COMMENT '请求参数',
    `client_ip` VARCHAR(50) COMMENT '客户端IP',
    `operation_result` INT NOT NULL DEFAULT 1 COMMENT '操作结果：1-成功，0-失败',
    `error_message` TEXT COMMENT '错误信息（操作失败时）',
    `duration` BIGINT COMMENT '操作耗时（毫秒）',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `del_flag` INT NOT NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
    PRIMARY KEY (`id`),
    INDEX `idx_user_id` (`user_id`),
    INDEX `idx_operation_type` (`operation_type`),
    INDEX `idx_operation_module` (`operation_module`),
    INDEX `idx_create_time` (`create_time`),
    INDEX `idx_operation_result` (`operation_result`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作日志表';

/*
 Navicat Premium Data Transfer

 Source Server         : 本地
 Source Server Type    : MySQL
 Source Server Version : 80026 (8.0.26)
 Source Host           : localhost:3306
 Source Schema         : life_manager

 Target Server Type    : MySQL
 Target Server Version : 80026 (8.0.26)
 File Encoding         : 65001

 Date: 05/02/2026 10:49:31
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for finance_account
-- ----------------------------
DROP TABLE IF EXISTS `finance_account`;
CREATE TABLE `finance_account`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '账户ID',
  `user_id` bigint NOT NULL COMMENT '用户ID（数据隔离）',
  `account_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账户名称（如：招商银行储蓄卡、支付宝余额、支付宝花呗）',
  `account_type` tinyint(1) NOT NULL COMMENT '账户类型：1-银行卡，2-支付宝，3-微信，4-现金，5-其他',
  `balance` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '账户余额',
  `remark` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `sort` int NOT NULL DEFAULT 0 COMMENT '排序',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint(1) NOT NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '财务账户表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of finance_account
-- ----------------------------
INSERT INTO `finance_account` VALUES (1, 1, '招商银行储蓄卡', 1, 0.00, '工资卡', 0, '2026-01-26 16:31:57', NULL, 0);
INSERT INTO `finance_account` VALUES (2, 1, '微信', 3, 0.00, '微信钱包', 0, '2026-01-26 16:33:21', NULL, 0);
INSERT INTO `finance_account` VALUES (3, 1, '花呗', 2, 0.00, '支付宝花呗', 0, '2026-01-26 16:36:15', NULL, 0);
INSERT INTO `finance_account` VALUES (4, 1, '花呗', 2, 0.00, '支付宝花呗', 0, '2026-01-26 16:43:37', '2026-01-26 16:58:49', 1);
INSERT INTO `finance_account` VALUES (5, 1, '零钱通', 3, 0.00, '支付宝花呗', 0, '2026-01-26 16:44:17', '2026-01-26 16:49:26', 1);
INSERT INTO `finance_account` VALUES (6, 1, '花呗', 2, 0.00, '支付宝花呗', 0, '2026-01-26 18:01:32', NULL, 0);
INSERT INTO `finance_account` VALUES (7, 1, '京东白条', 4, 100.00, '', 0, '2026-01-27 09:49:53', '2026-01-27 10:01:53', 1);
INSERT INTO `finance_account` VALUES (8, 1, '花呗', 2, 0.00, '支付宝花呗', 0, '2026-02-03 15:44:44', NULL, 0);

-- ----------------------------
-- Table structure for finance_budget
-- ----------------------------
DROP TABLE IF EXISTS `finance_budget`;
CREATE TABLE `finance_budget`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '预算ID',
  `user_id` bigint NOT NULL COMMENT '用户ID（数据隔离）',
  `category_id` bigint NULL DEFAULT NULL COMMENT '分类ID（NULL表示总预算）',
  `budget_type` tinyint(1) NOT NULL COMMENT '预算类型：1-月度，2-年度',
  `budget_amount` decimal(10, 2) NOT NULL COMMENT '预算金额',
  `budget_year` int NOT NULL COMMENT '预算年份',
  `budget_month` int NULL DEFAULT NULL COMMENT '预算月份（年度预算时为NULL）',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint(1) NOT NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_user_year_month`(`user_id` ASC, `budget_year` ASC, `budget_month` ASC) USING BTREE,
  INDEX `idx_category_id`(`category_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '财务预算表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of finance_budget
-- ----------------------------
INSERT INTO `finance_budget` VALUES (1, 1, NULL, 2, 20000.00, 2026, NULL, '2026-01-27 13:46:16', NULL, 0);
INSERT INTO `finance_budget` VALUES (2, 1, NULL, 1, 20000.00, 2026, 12, '2026-01-27 13:46:48', '2026-01-27 14:13:37', 0);
INSERT INTO `finance_budget` VALUES (3, 1, NULL, 1, 20000.00, 2026, 3, '2026-01-27 13:46:59', '2026-01-27 13:51:54', 0);

-- ----------------------------
-- Table structure for finance_category
-- ----------------------------
DROP TABLE IF EXISTS `finance_category`;
CREATE TABLE `finance_category`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '分类ID',
  `user_id` bigint NOT NULL COMMENT '用户ID（数据隔离）',
  `category_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '分类名称',
  `category_type` tinyint(1) NOT NULL COMMENT '分类类型：1-收入，2-支出',
  `icon` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '图标（可选，用于前端展示）',
  `color` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '颜色（可选，用于前端展示）',
  `sort` int NOT NULL DEFAULT 0 COMMENT '排序',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint(1) NOT NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_user_type`(`user_id` ASC, `category_type` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '财务分类表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of finance_category
-- ----------------------------
INSERT INTO `finance_category` VALUES (1, 1, '吃饭', 2, NULL, NULL, 0, '2026-01-27 10:16:52', '2026-01-27 11:25:47', 1);
INSERT INTO `finance_category` VALUES (2, 1, '工资', 1, NULL, NULL, 0, '2026-01-27 10:21:19', NULL, 0);

-- ----------------------------
-- Table structure for finance_record
-- ----------------------------
DROP TABLE IF EXISTS `finance_record`;
CREATE TABLE `finance_record`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '记录ID',
  `user_id` bigint NOT NULL COMMENT '用户ID（数据隔离）',
  `account_id` bigint NOT NULL COMMENT '账户ID',
  `category_id` bigint NOT NULL COMMENT '分类ID',
  `record_type` tinyint(1) NOT NULL COMMENT '记录类型：1-收入，2-支出',
  `amount` decimal(10, 2) NOT NULL COMMENT '金额（正数）',
  `record_date` date NOT NULL COMMENT '记录日期（用于按日期查询和统计）',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint(1) NOT NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_user_date`(`user_id` ASC, `record_date` ASC) USING BTREE,
  INDEX `idx_user_type`(`user_id` ASC, `record_type` ASC) USING BTREE,
  INDEX `idx_account_id`(`account_id` ASC) USING BTREE,
  INDEX `idx_category_id`(`category_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '财务记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of finance_record
-- ----------------------------
INSERT INTO `finance_record` VALUES (1, 1, 1, 1, 1, 2800.00, '2026-07-22', '工资', '2026-01-27 11:46:34', '2026-01-27 11:53:47', 0);
INSERT INTO `finance_record` VALUES (2, 1, 1, 1, 2, 280.00, '2026-07-22', '生活琐碎', '2026-01-27 11:47:16', NULL, 0);
INSERT INTO `finance_record` VALUES (3, 1, 1, 1, 2, 411.00, '2026-07-22', '伙食费', '2026-01-27 11:55:17', NULL, 0);

-- ----------------------------
-- Table structure for health_exercise
-- ----------------------------
DROP TABLE IF EXISTS `health_exercise`;
CREATE TABLE `health_exercise`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '运动记录ID',
  `user_id` bigint NOT NULL COMMENT '用户ID（数据隔离）',
  `exercise_type_id` bigint NOT NULL COMMENT '运动类型ID',
  `exercise_date` date NOT NULL COMMENT '运动日期',
  `start_time` datetime NULL DEFAULT NULL COMMENT '开始时间（可选）',
  `end_time` datetime NULL DEFAULT NULL COMMENT '结束时间（可选）',
  `duration` int NULL DEFAULT NULL COMMENT '运动时长（分钟）',
  `distance` decimal(10, 2) NULL DEFAULT NULL COMMENT '运动距离（公里，可选）',
  `calories` int NULL DEFAULT NULL COMMENT '消耗卡路里（可选）',
  `heart_rate_avg` int NULL DEFAULT NULL COMMENT '平均心率（可选）',
  `heart_rate_max` int NULL DEFAULT NULL COMMENT '最大心率（可选）',
  `route_data` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '运动轨迹（JSON格式，可选）',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint(1) NOT NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_user_date`(`user_id` ASC, `exercise_date` ASC) USING BTREE,
  INDEX `idx_exercise_type`(`exercise_type_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '运动记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of health_exercise
-- ----------------------------
INSERT INTO `health_exercise` VALUES (1, 1, 1, '2026-02-04', '2026-02-04 18:30:00', '2026-02-04 19:30:00', 60, 6.20, 420, 135, 158, '[{\"lng\":116.403874,\"lat\":39.914885},{\"lng\":116.405215,\"lat\":39.915678},{\"lng\":116.406892,\"lat\":39.914236}]', '傍晚户外慢跑，配速约9分45秒，途中有轻微上坡，整体节奏平稳，无不适', '2026-02-04 16:20:32', NULL, 0);
INSERT INTO `health_exercise` VALUES (2, 1, 2, '2026-02-04', '2026-02-04 20:00:00', '2026-02-04 20:30:00', 30, 0.00, 310, 128, 152, '[]', '室内无绳跳绳，间歇跳模式（跳1分钟休30秒），出汗较多，腿部轻微酸胀，好难受啊啊啊啊啊', '2026-02-04 16:25:40', '2026-02-04 17:31:02', 1);
INSERT INTO `health_exercise` VALUES (3, 1, 3, '2026-02-03', '2026-02-03 09:00:00', '2026-02-03 09:45:00', 45, 0.80, 380, 115, 138, '[{\"poolLap\":1,\"start\":0,\"end\":50},{\"poolLap\":2,\"start\":50,\"end\":0},{\"poolLap\":3,\"start\":0,\"end\":50}]', '游泳馆自由泳，共游16个50米来回，中途休息2次，呼吸节奏保持较好', '2026-02-04 16:26:01', NULL, 0);
INSERT INTO `health_exercise` VALUES (4, 1, 4, '2026-02-03', '2026-02-03 14:00:00', '2026-02-03 16:30:00', 150, 32.50, 650, 122, 145, '[{\"lng\":116.392761,\"lat\":39.921563},{\"lng\":116.418925,\"lat\":39.908742},{\"lng\":116.432158,\"lat\":39.916897}]', '近郊公路骑行，全程平路为主，逆风路段约5公里，平均时速13公里，全程无休息', '2026-02-04 16:26:10', NULL, 0);
INSERT INTO `health_exercise` VALUES (5, 1, 5, '2026-02-02', '2026-02-02 19:00:00', '2026-02-02 21:00:00', 120, 0.00, 580, 130, 155, '[]', '室内羽毛球双打，打三局休一局，跑动较多，手臂和肩部有轻微疲劳感', '2026-02-04 16:26:20', NULL, 0);
INSERT INTO `health_exercise` VALUES (6, 1, 6, '2026-02-02', NULL, NULL, 40, 3.00, 150, 95, 110, '[{\"lng\":116.401235,\"lat\":39.918762},{\"lng\":116.407891,\"lat\":39.919874}]', '饭后公园健走，步速约4.5公里/小时，慢走为主，主要为了消食，身体无负担', '2026-02-04 16:26:28', NULL, 0);
INSERT INTO `health_exercise` VALUES (7, 1, 7, '2026-02-01', '2026-02-01 20:30:00', '2026-02-01 21:15:00', 45, 0.00, 400, 132, 150, '[]', '健身房动感单车，跟课训练，阻力中等，全程无划水，结束后心率恢复较快', '2026-02-04 16:26:35', NULL, 0);
INSERT INTO `health_exercise` VALUES (8, 1, 8, '2026-02-01', '2026-02-01 16:00:00', '2026-02-01 17:30:00', 90, 0.00, 620, 140, 165, '[]', '室外半场篮球，三对三，攻防节奏快，抢篮板较多，赛后喝了运动饮料补充电解质', '2026-02-04 16:26:43', NULL, 0);
INSERT INTO `health_exercise` VALUES (9, 1, 9, '2026-02-05', NULL, NULL, 60, 0.00, 180, 85, 98, '[]', '居家阴瑜伽练习，主要拉伸腰腹和腿部，配合腹式呼吸，练完身体舒展，缓解久坐腰酸', '2026-02-04 16:26:50', NULL, 0);
INSERT INTO `health_exercise` VALUES (10, 1, 10, '2026-02-05', '2026-02-05 15:00:00', '2026-02-05 16:20:00', 80, 0.00, 320, 105, 125, '[]', '室内乒乓球单打，和球友对打，多台内挑打和拉球，手腕稍有酸痛，整体趣味性较强', '2026-02-04 16:26:58', NULL, 0);

-- ----------------------------
-- Table structure for health_exercise_type
-- ----------------------------
DROP TABLE IF EXISTS `health_exercise_type`;
CREATE TABLE `health_exercise_type`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '运动类型ID',
  `type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '运动类型名称（如：跑步、游泳）',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '单位（如：公里、米、分钟）',
  `icon` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '图标（用于前端展示）',
  `sort` int NOT NULL DEFAULT 0 COMMENT '排序',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint(1) NOT NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_sort`(`sort` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '运动类型表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of health_exercise_type
-- ----------------------------

-- ----------------------------
-- Table structure for health_sleep
-- ----------------------------
DROP TABLE IF EXISTS `health_sleep`;
CREATE TABLE `health_sleep`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '睡眠记录ID',
  `user_id` bigint NOT NULL COMMENT '用户ID（数据隔离）',
  `sleep_date` date NOT NULL COMMENT '睡眠日期（记录的是哪一天的睡眠）',
  `bedtime` datetime NOT NULL COMMENT '入睡时间',
  `wake_time` datetime NOT NULL COMMENT '起床时间',
  `sleep_duration` int NOT NULL COMMENT '睡眠时长（分钟）',
  `quality_score` tinyint NULL DEFAULT NULL COMMENT '睡眠质量评分：1-5分（可选）',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint(1) NOT NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_user_date`(`user_id` ASC, `sleep_date` ASC) USING BTREE,
  INDEX `idx_bedtime`(`bedtime` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '睡眠记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of health_sleep
-- ----------------------------
INSERT INTO `health_sleep` VALUES (1, 1, '2026-02-01', '2026-02-03 22:50:00', '2026-02-04 06:30:00', 460, 1, '除了窗外有短暂噪音被吵醒1分钟，其余时间睡眠都很安稳', '2026-02-04 15:38:16', '2026-02-04 15:46:51', 1);
INSERT INTO `health_sleep` VALUES (2, 1, '2026-02-01', '2026-02-01 22:45:00', '2026-02-02 06:15:00', 450, 3, '半夜两点醒了一次，翻身后半小时再次入睡，整体睡眠一般', '2026-02-04 15:38:41', NULL, 0);
INSERT INTO `health_sleep` VALUES (3, 1, '2026-02-02', '2026-02-02 00:10:00', '2026-02-02 07:00:00', 410, 2, '熬夜了，入睡困难，躺了近一小时才睡着，睡眠较浅', '2026-02-04 15:38:53', NULL, 0);
INSERT INTO `health_sleep` VALUES (4, 1, '2026-02-02', '2026-02-02 21:50:00', '2026-02-03 08:20:00', 630, 5, '早睡且深度睡眠，无梦，起床后无疲惫感，睡眠质量极佳', '2026-02-04 15:39:08', NULL, 0);
INSERT INTO `health_sleep` VALUES (5, 1, '2026-02-03', '2026-02-03 23:20:00', '2026-02-04 06:40:00', 440, 3, '有点鼻塞，呼吸略不顺畅，中途醒了两次，晨起有点头晕', '2026-02-04 15:39:57', NULL, 0);
INSERT INTO `health_sleep` VALUES (6, 1, '2026-02-03', '2026-02-03 22:10:00', '2026-02-04 07:10:00', 540, 4, '睡前喝了温牛奶，入睡快，仅醒了一次看时间，其余时间睡眠安稳', '2026-02-04 15:40:12', NULL, 0);
INSERT INTO `health_sleep` VALUES (7, 1, '2026-02-04', '2026-02-04 23:50:00', '2026-02-05 07:00:00', 430, 1, '加班后精神亢奋，凌晨两点才勉强入睡，四点又醒了，几乎没睡好', '2026-02-04 15:40:26', NULL, 0);
INSERT INTO `health_sleep` VALUES (8, 1, '2026-02-04', '2026-02-04 21:30:00', '2026-02-05 08:00:00', 630, 5, '周末早睡，睡眠时长充足，深度睡眠占比高，状态拉满', '2026-02-04 15:40:42', NULL, 0);
INSERT INTO `health_sleep` VALUES (9, 1, '2026-02-01', '2026-02-01 23:40:00', '2026-02-02 05:50:00', 370, 2, '睡眠时长不足6小时，且多次翻身，浅睡眠为主，上午容易犯困', '2026-02-04 15:40:55', NULL, 0);
INSERT INTO `health_sleep` VALUES (10, 1, '2026-02-03', '2026-02-03 22:50:00', '2026-02-04 06:30:00', 460, 4, '除了窗外有短暂噪音被吵醒1分钟，其余时间睡眠都很安稳，整体不错', '2026-02-04 15:41:02', NULL, 0);

-- ----------------------------
-- Table structure for schedule
-- ----------------------------
DROP TABLE IF EXISTS `schedule`;
CREATE TABLE `schedule`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '日程ID',
  `title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '日程标题',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '日程内容',
  `location` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '地点',
  `reminder` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否提醒：0-否，1-是',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint(1) NOT NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  `start_time` datetime NOT NULL COMMENT '开始时间',
  `end_time` datetime NOT NULL COMMENT '结束时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_start_time`(`start_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '日程表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of schedule
-- ----------------------------
INSERT INTO `schedule` VALUES (4, '日程和任务的区别是什么', '我也不知道', '', 0, 1, '2026-01-26 11:04:19', NULL, 0, '2026-01-26 03:04:16', '2026-01-28 16:00:00');

-- ----------------------------
-- Table structure for sys_file
-- ----------------------------
DROP TABLE IF EXISTS `sys_file`;
CREATE TABLE `sys_file`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `original_filename` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '原始文件名',
  `storage_path` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '存储路径（相对路径）',
  `file_size` bigint NOT NULL COMMENT '文件大小（字节）',
  `mime_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'MIME类型',
  `file_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '文件类型：IMAGE, DOCUMENT, OTHER',
  `thumbnail_path` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '缩略图路径（仅图片）',
  `url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '访问URL',
  `thumbnail_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '缩略图URL（仅图片）',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint NOT NULL DEFAULT 0 COMMENT '逻辑删除：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_file_type`(`file_type` ASC) USING BTREE,
  INDEX `idx_create_time`(`create_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 28 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '文件表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_file
-- ----------------------------
INSERT INTO `sys_file` VALUES (20, 1, 'dd866207-bd72-43c7-8d1e-d4612337e9bc.jpg', '2026/02/03/351895cb5061466ca276352925141e65.jpg', 107260, 'image/jpeg', 'IMAGE', '2026/02/03/351895cb5061466ca276352925141e65_thumb.jpg', '/api/files/2026/02/03/351895cb5061466ca276352925141e65.jpg', '/api/files/thumbnail/2026/02/03/351895cb5061466ca276352925141e65_thumb.jpg', '2026-02-03 17:08:35', NULL, 0);
INSERT INTO `sys_file` VALUES (21, 1, 'dd866207-bd72-43c7-8d1e-d4612337e9bc.jpg', '2026/02/03/c7b4689147f94fecaeb5ba5f48b2eb53.jpg', 107260, 'image/jpeg', 'IMAGE', '2026/02/03/c7b4689147f94fecaeb5ba5f48b2eb53_thumb.jpg', '/api/files/2026/02/03/c7b4689147f94fecaeb5ba5f48b2eb53.jpg', '/api/files/thumbnail/2026/02/03/c7b4689147f94fecaeb5ba5f48b2eb53_thumb.jpg', '2026-02-03 17:13:14', NULL, 0);
INSERT INTO `sys_file` VALUES (22, 1, 'dd866207-bd72-43c7-8d1e-d4612337e9bc.jpg', '2026/02/03/de80391f0b614a69a9499c2e96b42413.jpg', 107260, 'image/jpeg', 'IMAGE', '2026/02/03/de80391f0b614a69a9499c2e96b42413_thumb.jpg', '/api/files/2026/02/03/de80391f0b614a69a9499c2e96b42413.jpg', '/api/files/thumbnail/2026/02/03/de80391f0b614a69a9499c2e96b42413_thumb.jpg', '2026-02-03 17:13:22', NULL, 0);
INSERT INTO `sys_file` VALUES (23, 1, '测试B.doc', '2026/02/03/a8fa71c543a14f9eb7d34695b4ac0c09.doc', 10240, 'application/msword', 'DOCUMENT', NULL, '/api/files/2026/02/03/a8fa71c543a14f9eb7d34695b4ac0c09.doc', NULL, '2026-02-03 17:14:18', NULL, 0);
INSERT INTO `sys_file` VALUES (24, 1, 'image_2 (1).png', '2026/02/04/6791fee991a64296b22f5255e090f5f6.png', 1363170, 'image/jpeg', 'IMAGE', '2026/02/04/6791fee991a64296b22f5255e090f5f6_thumb.png', '/api/files/2026/02/04/6791fee991a64296b22f5255e090f5f6.png', '/api/files/thumbnail/2026/02/04/6791fee991a64296b22f5255e090f5f6_thumb.png', '2026-02-04 11:02:38', NULL, 0);
INSERT INTO `sys_file` VALUES (25, 1, '【哲风壁纸】奶牛-树木-牛.png', '2026/02/04/366e8d3bd4364347886f88e26b626146.png', 1382095, 'image/jpeg', 'IMAGE', '2026/02/04/366e8d3bd4364347886f88e26b626146_thumb.png', '/api/files/2026/02/04/366e8d3bd4364347886f88e26b626146.png', '/api/files/thumbnail/2026/02/04/366e8d3bd4364347886f88e26b626146_thumb.png', '2026-02-04 11:16:52', NULL, 0);
INSERT INTO `sys_file` VALUES (26, 1, '【哲风壁纸】奶牛-树木-牛.png', '2026/02/04/de6e6f529f2549b998d8034c94a8dc6c.png', 1382095, 'image/jpeg', 'IMAGE', '2026/02/04/de6e6f529f2549b998d8034c94a8dc6c_thumb.png', '/api/files/2026/02/04/de6e6f529f2549b998d8034c94a8dc6c.png', '/api/files/thumbnail/2026/02/04/de6e6f529f2549b998d8034c94a8dc6c_thumb.png', '2026-02-04 11:20:01', NULL, 0);
INSERT INTO `sys_file` VALUES (27, 1, '【哲风壁纸】奶牛-树木-牛.png', '2026/02/04/3c86d459bc584e41a290ae73f3703794.png', 1382095, 'image/jpeg', 'IMAGE', '2026/02/04/3c86d459bc584e41a290ae73f3703794_thumb.png', '/api/files/2026/02/04/3c86d459bc584e41a290ae73f3703794.png', '/api/files/thumbnail/2026/02/04/3c86d459bc584e41a290ae73f3703794_thumb.png', '2026-02-04 11:22:25', NULL, 0);

-- ----------------------------
-- Table structure for sys_folder
-- ----------------------------
DROP TABLE IF EXISTS `sys_folder`;
CREATE TABLE `sys_folder`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '文件夹ID',
  `user_id` bigint NOT NULL COMMENT '用户ID（数据隔离）',
  `parent_id` bigint NOT NULL DEFAULT 0 COMMENT '父文件夹ID（0表示根）',
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '文件夹名称',
  `sort` int NOT NULL DEFAULT 0 COMMENT '排序（同级）',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint(1) NOT NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_user_parent`(`user_id` ASC, `parent_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '知识库文件夹表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_folder
-- ----------------------------
INSERT INTO `sys_folder` VALUES (1, 1, 0, '一级目录', 0, '2026-01-22 14:39:59', '2026-02-03 12:28:33', 1);
INSERT INTO `sys_folder` VALUES (2, 1, 0, '一级目录222', 0, '2026-01-22 14:41:33', '2026-02-03 12:28:20', 1);
INSERT INTO `sys_folder` VALUES (3, 1, 1, '二级目录111', 0, '2026-01-22 14:41:46', '2026-02-03 12:28:30', 1);
INSERT INTO `sys_folder` VALUES (4, 1, 2, '你好', 0, '2026-01-22 17:33:44', '2026-02-03 12:28:05', 1);
INSERT INTO `sys_folder` VALUES (5, 1, 2, '学习', 0, '2026-01-29 18:19:53', '2026-02-03 12:28:10', 1);
INSERT INTO `sys_folder` VALUES (6, 1, 0, '开发异常积累', 0, '2026-02-02 14:44:42', NULL, 0);
INSERT INTO `sys_folder` VALUES (7, 1, 0, '学习积累', 0, '2026-02-03 12:29:51', NULL, 0);
INSERT INTO `sys_folder` VALUES (8, 1, 0, '测试', 0, '2026-02-04 10:59:52', NULL, 0);

-- ----------------------------
-- Table structure for sys_menu
-- ----------------------------
DROP TABLE IF EXISTS `sys_menu`;
CREATE TABLE `sys_menu`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '菜单ID',
  `parent_id` bigint NULL DEFAULT 0 COMMENT '父菜单ID',
  `menu_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '菜单名称',
  `menu_type` tinyint(1) NOT NULL COMMENT '菜单类型：0-目录，1-菜单，2-按钮',
  `menu_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '菜单编码',
  `path` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '路由路径',
  `component` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '组件路径',
  `icon` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '菜单图标',
  `sort` int NULL DEFAULT 0 COMMENT '排序',
  `visible` tinyint(1) NULL DEFAULT 1 COMMENT '是否显示：0-隐藏，1-显示',
  `status` tinyint(1) NULL DEFAULT 1 COMMENT '状态：0-禁用，1-启用',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint(1) NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_parent_id`(`parent_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '菜单表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_menu
-- ----------------------------
INSERT INTO `sys_menu` VALUES (1, 0, '老菜单', 0, '菜单', '/user/add', '/this/is', NULL, 0, 1, 0, '2026-01-16 11:04:16', '2026-01-16 12:40:47', 0);
INSERT INTO `sys_menu` VALUES (2, 0, '父菜单', 0, '菜单', '/user/add', '/this/is', NULL, 0, 1, 1, '2026-01-16 11:22:28', '2026-01-16 12:34:00', 1);
INSERT INTO `sys_menu` VALUES (3, 1, '子菜单', 0, '菜单', '/user/add', '/this/is', NULL, 0, 1, 1, '2026-01-16 11:22:59', NULL, 0);
INSERT INTO `sys_menu` VALUES (4, 3, '三级菜单', 0, '菜单', '/user/add', '/this/is', NULL, 0, 1, 1, '2026-01-16 11:27:19', '2026-01-16 12:34:09', 1);

-- ----------------------------
-- Table structure for sys_note
-- ----------------------------
DROP TABLE IF EXISTS `sys_note`;
CREATE TABLE `sys_note`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '笔记ID',
  `user_id` bigint NOT NULL COMMENT '用户ID（数据隔离）',
  `folder_id` bigint NOT NULL COMMENT '所属文件夹ID',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '标题',
  `content` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT 'Markdown内容',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint(1) NOT NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_user_folder`(`user_id` ASC, `folder_id` ASC) USING BTREE,
  INDEX `idx_user_update`(`user_id` ASC, `update_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '知识库笔记表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_note
-- ----------------------------
INSERT INTO `sys_note` VALUES (1, 1, 2, '更新后的标题', '新的内容', '2026-01-22 15:45:04', '2026-01-22 16:12:51', 1);
INSERT INTO `sys_note` VALUES (2, 1, 1, '第一次会议纪要', '## 讨论要点\n- ...', '2026-01-22 16:07:46', '2026-01-22 17:47:57', 1);
INSERT INTO `sys_note` VALUES (3, 1, 2, '测试笔记', '你好\n---\n我是谁\n好问题', '2026-01-22 17:47:30', '2026-02-03 12:28:16', 1);
INSERT INTO `sys_note` VALUES (4, 1, 3, '仪表盘汇总', '获取仪表盘汇总数据', '2026-01-23 17:54:54', '2026-02-03 12:28:25', 1);
INSERT INTO `sys_note` VALUES (5, 1, 6, '运行异常', '## 运行异常\n意义\n\n## 不知道\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n## 一盒', '2026-02-02 14:45:11', '2026-02-04 12:01:16', 0);
INSERT INTO `sys_note` VALUES (6, 1, 7, 'day1', '# Array\n---\n## 是否存在元素\n\n### 1.1 .asList(List list)\n ```\n@SafeVarargs\n@SuppressWarnings(\"varargs\")\npublic static <T> List<T> asList(T... a) {\n    return new ArrayList<>(a);\n}\n```\n', '2026-02-03 13:26:11', '2026-02-03 13:26:21', 0);
INSERT INTO `sys_note` VALUES (7, 1, 8, '新建笔记', '![【哲风壁纸】奶牛-树木-牛.png](/api/files/2026/02/04/3c86d459bc584e41a290ae73f3703794.png)\n---\n大奶牛\n', '2026-02-04 11:22:49', '2026-02-04 11:31:29', 0);
INSERT INTO `sys_note` VALUES (8, 1, 7, '与git仓库同步代码Update', '', '2026-02-05 10:02:46', NULL, 0);

-- ----------------------------
-- Table structure for sys_role
-- ----------------------------
DROP TABLE IF EXISTS `sys_role`;
CREATE TABLE `sys_role`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '角色ID',
  `role_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '角色名称',
  `role_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '角色编码',
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '描述',
  `status` tinyint(1) NULL DEFAULT 1 COMMENT '状态：0-禁用，1-启用',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint(1) NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_role_code`(`role_code` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '角色表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_role
-- ----------------------------
INSERT INTO `sys_role` VALUES (1, '校董事', 'DONG_SHI', NULL, 1, '2026-01-15 15:40:12', '2026-01-15 16:45:26', 1);
INSERT INTO `sys_role` VALUES (2, '经理', 'JING_LI', '董事的下属', 0, '2026-01-15 15:41:02', '2026-01-15 17:11:37', 0);

-- ----------------------------
-- Table structure for sys_role_menu
-- ----------------------------
DROP TABLE IF EXISTS `sys_role_menu`;
CREATE TABLE `sys_role_menu`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `menu_id` bigint NOT NULL COMMENT '菜单ID',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_role_menu`(`role_id` ASC, `menu_id` ASC) USING BTREE,
  INDEX `idx_role_id`(`role_id` ASC) USING BTREE,
  INDEX `idx_menu_id`(`menu_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '角色菜单关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_role_menu
-- ----------------------------

-- ----------------------------
-- Table structure for sys_user
-- ----------------------------
DROP TABLE IF EXISTS `sys_user`;
CREATE TABLE `sys_user`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '用户名',
  `password` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '密码',
  `real_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '真实姓名',
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '邮箱',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '手机号',
  `avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '头像',
  `status` tinyint(1) NULL DEFAULT 1 COMMENT '状态：0-禁用，1-启用',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint(1) NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_username`(`username` ASC) USING BTREE,
  INDEX `idx_email`(`email` ASC) USING BTREE,
  INDEX `idx_phone`(`phone` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_user
-- ----------------------------
INSERT INTO `sys_user` VALUES (1, 'testuser', '$2a$10$TF1O/O1rWWt2/aTiYh7t.u.nFnPqRDHN/WOq8bGU8txV4I1lYct5q', '再次更新后的名字', 'newemail@example.com', '13412514545', NULL, 1, '2026-01-15 10:26:22', '2026-01-21 09:53:36', 0);

-- ----------------------------
-- Table structure for sys_user_role
-- ----------------------------
DROP TABLE IF EXISTS `sys_user_role`;
CREATE TABLE `sys_user_role`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_user_role`(`user_id` ASC, `role_id` ASC) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_role_id`(`role_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户角色关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_user_role
-- ----------------------------

-- ----------------------------
-- Table structure for task
-- ----------------------------
DROP TABLE IF EXISTS `task`;
CREATE TABLE `task`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '任务ID',
  `task_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '任务名称',
  `task_desc` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '任务描述',
  `task_type` tinyint(1) NULL DEFAULT 1 COMMENT '任务类型：1-日常，2-工作，3-学习',
  `priority` tinyint(1) NULL DEFAULT 2 COMMENT '优先级：1-高，2-中，3-低',
  `status` tinyint(1) NULL DEFAULT 0 COMMENT '状态：0-待办，1-进行中，2-已完成',
  `start_time` datetime NULL DEFAULT NULL COMMENT '开始时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT '结束时间',
  `deadline` datetime NULL DEFAULT NULL COMMENT '截止时间（GTD概念）',
  `user_id` bigint NOT NULL COMMENT '创建用户ID',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint(1) NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_create_time`(`create_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '任务表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of task
-- ----------------------------
INSERT INTO `task` VALUES (1, '做作业', '安静的做作业', 0, 0, 0, '2026-01-28 14:35:48', '2026-01-30 14:35:52', NULL, 0, '2026-01-13 18:29:21', '2026-01-19 14:35:55', 0);
INSERT INTO `task` VALUES (2, '毕设', '自己走的路', 1, 2, 2, NULL, NULL, NULL, 1, '2026-01-16 14:48:03', '2026-01-19 14:53:56', 1);
INSERT INTO `task` VALUES (3, '今天睡觉前打怪兽', '快跑啊，怪兽来了', 1, 2, 0, '2026-01-23 04:00:16', '2026-02-03 15:59:59', NULL, 1, '2026-01-23 18:01:20', '2026-02-04 13:49:34', 0);
INSERT INTO `task` VALUES (4, '今日初步完成ppt', '完成主体选取和框架搭建\n', 1, 2, 0, '2026-01-26 01:50:52', '2026-02-05 15:50:55', NULL, 1, '2026-01-26 09:51:06', '2026-02-04 13:49:43', 0);
INSERT INTO `task` VALUES (5, '下一步开发', '', 1, 2, 0, '2026-01-29 10:53:25', '2026-02-05 05:37:48', NULL, 1, '2026-01-29 18:53:44', '2026-02-04 13:39:35', 0);

SET FOREIGN_KEY_CHECKS = 1;

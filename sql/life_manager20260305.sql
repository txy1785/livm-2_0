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

 Date: 05/03/2026 18:37:59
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
  `is_default` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否系统默认账户：0-否，1-是',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint(1) NOT NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 10 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '财务账户表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of finance_account
-- ----------------------------
INSERT INTO `finance_account` VALUES (1, 1, '招商银行储蓄卡', 1, 0.00, '工资卡', 0, 1, '2026-01-26 16:31:57', '2026-03-05 11:41:00', 0);
INSERT INTO `finance_account` VALUES (2, 1, '微信', 3, 0.00, '微信钱包', 0, 0, '2026-01-26 16:33:21', NULL, 0);
INSERT INTO `finance_account` VALUES (3, 1, '花呗', 2, 2800.00, '支付宝花呗', 0, 0, '2026-01-26 16:36:15', '2026-02-08 19:28:32', 0);
INSERT INTO `finance_account` VALUES (9, 1, '22', 3, 0.00, '', 0, 0, '2026-03-05 10:50:54', '2026-03-05 10:54:03', 1);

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
  `category_id` bigint NULL DEFAULT NULL COMMENT '分类ID',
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
) ENGINE = InnoDB AUTO_INCREMENT = 8 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '财务记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of finance_record
-- ----------------------------
INSERT INTO `finance_record` VALUES (1, 1, 1, 1, 1, 2800.00, '2026-07-22', '工资', '2026-01-27 11:46:34', '2026-01-27 11:53:47', 0);
INSERT INTO `finance_record` VALUES (2, 1, 1, 1, 2, 280.00, '2026-07-22', '生活琐碎', '2026-01-27 11:47:16', NULL, 0);
INSERT INTO `finance_record` VALUES (3, 1, 1, 1, 2, 411.00, '2026-07-22', '伙食费', '2026-01-27 11:55:17', NULL, 0);
INSERT INTO `finance_record` VALUES (4, 1, 3, NULL, 2, 5.00, '2026-03-05', '早餐', '2026-03-05 10:35:56', '2026-03-05 10:35:56', 0);
INSERT INTO `finance_record` VALUES (5, 1, 3, NULL, 2, 19.80, '2026-03-05', '午饭', '2026-03-05 11:41:54', '2026-03-05 11:41:54', 0);
INSERT INTO `finance_record` VALUES (6, 1, 3, NULL, 2, 22.00, '2026-03-05', '午饭', '2026-03-05 14:22:25', '2026-03-05 14:22:25', 0);
INSERT INTO `finance_record` VALUES (7, 1, 1, NULL, 2, 22.00, '2026-03-05', '晚饭', '2026-03-05 17:46:04', '2026-03-05 17:46:04', 0);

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
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '运动类型表' ROW_FORMAT = DYNAMIC;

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
-- Table structure for notification
-- ----------------------------
DROP TABLE IF EXISTS `notification`;
CREATE TABLE `notification`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `notification_type` int NOT NULL COMMENT '通知类型：1-任务提醒，2-日程提醒，3-系统消息',
  `title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '通知标题',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '通知内容',
  `biz_id` bigint NULL DEFAULT NULL COMMENT '关联业务ID（如任务ID、日程ID等）',
  `is_read` int NOT NULL DEFAULT 0 COMMENT '是否已读：0-未读，1-已读',
  `read_time` datetime NULL DEFAULT NULL COMMENT '阅读时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` int NOT NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_is_read`(`is_read` ASC) USING BTREE,
  INDEX `idx_notification_type`(`notification_type` ASC) USING BTREE,
  INDEX `idx_create_time`(`create_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '通知表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of notification
-- ----------------------------
INSERT INTO `notification` VALUES (1, 0, 1, '任务逾期提醒', '任务「做作业」已逾期，截止时间：2026-01-30T14:35:52', 1, 0, NULL, '2026-02-08 22:07:47', '2026-02-08 22:07:47', 0);
INSERT INTO `notification` VALUES (2, 1, 1, '任务逾期提醒', '任务「测试通知」已逾期，截止时间：2026-02-08T13:59:25', 7, 1, '2026-02-08 22:08:03', '2026-02-08 22:07:47', '2026-02-08 22:07:47', 0);
INSERT INTO `notification` VALUES (3, 0, 1, '任务逾期提醒', '任务「做作业」已逾期，截止时间：2026-01-30T14:35:52', 1, 0, NULL, '2026-02-09 12:27:53', '2026-02-09 12:27:53', 0);
INSERT INTO `notification` VALUES (4, 1, 1, '任务逾期提醒', '任务「测试通知」已逾期，截止时间：2026-02-08T13:59:25', 7, 1, '2026-03-03 02:18:24', '2026-02-09 12:27:53', '2026-02-09 12:27:53', 0);
INSERT INTO `notification` VALUES (5, 0, 1, '任务逾期提醒', '任务「做作业」已逾期，截止时间：2026-01-30T14:35:52', 1, 0, NULL, '2026-03-03 02:18:13', '2026-03-03 02:18:13', 0);
INSERT INTO `notification` VALUES (6, 1, 1, '任务逾期提醒', '任务「测试通知」已逾期，截止时间：2026-02-08T13:59:25', 7, 1, '2026-03-03 02:18:24', '2026-03-03 02:18:13', '2026-03-03 02:18:13', 0);
INSERT INTO `notification` VALUES (7, 0, 1, '任务逾期提醒', '任务「做作业」已逾期，截止时间：2026-01-30T14:35:52', 1, 0, NULL, '2026-03-04 01:00:00', '2026-03-04 01:00:00', 0);
INSERT INTO `notification` VALUES (8, 1, 1, '任务逾期提醒', '任务「测试通知」已逾期，截止时间：2026-02-08T13:59:25', 7, 1, '2026-03-05 09:22:25', '2026-03-04 01:00:00', '2026-03-04 01:00:00', 0);

-- ----------------------------
-- Table structure for operation_log
-- ----------------------------
DROP TABLE IF EXISTS `operation_log`;
CREATE TABLE `operation_log`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '用户名',
  `operation_type` int NOT NULL COMMENT '操作类型：1-登录，2-登出，3-新增，4-修改，5-删除，6-查询',
  `operation_module` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '操作模块：如任务管理、财务管理等',
  `operation_content` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '操作内容',
  `request_method` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '请求方法：GET、POST、PUT、DELETE等',
  `request_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '请求URL',
  `request_params` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '请求参数',
  `client_ip` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户端IP',
  `operation_result` int NOT NULL DEFAULT 1 COMMENT '操作结果：1-成功，0-失败',
  `error_message` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '错误信息（操作失败时）',
  `duration` bigint NULL DEFAULT NULL COMMENT '操作耗时（毫秒）',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` int NOT NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_operation_type`(`operation_type` ASC) USING BTREE,
  INDEX `idx_operation_module`(`operation_module` ASC) USING BTREE,
  INDEX `idx_create_time`(`create_time` ASC) USING BTREE,
  INDEX `idx_operation_result`(`operation_result` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2928 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '操作日志表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of operation_log
-- ----------------------------
INSERT INTO `operation_log` VALUES (1, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 10, '2026-02-08 21:42:39', '2026-02-08 21:42:39', 0);
INSERT INTO `operation_log` VALUES (2, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:42:39', '2026-02-08 21:42:39', 0);
INSERT INTO `operation_log` VALUES (3, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 89, '2026-02-08 21:42:39', '2026-02-08 21:42:39', 0);
INSERT INTO `operation_log` VALUES (4, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 89, '2026-02-08 21:42:39', '2026-02-08 21:42:39', 0);
INSERT INTO `operation_log` VALUES (5, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 37, '2026-02-08 21:42:43', '2026-02-08 21:42:43', 0);
INSERT INTO `operation_log` VALUES (6, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 28, '2026-02-08 21:42:43', '2026-02-08 21:42:43', 0);
INSERT INTO `operation_log` VALUES (7, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.2.11', 1, NULL, 92, '2026-02-08 21:42:43', '2026-02-08 21:42:43', 0);
INSERT INTO `operation_log` VALUES (8, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 2]', '192.168.2.11', 1, NULL, 7, '2026-02-08 21:42:43', '2026-02-08 21:42:43', 0);
INSERT INTO `operation_log` VALUES (9, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 157, '2026-02-08 21:42:52', '2026-02-08 21:42:52', 0);
INSERT INTO `operation_log` VALUES (10, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 21:43:09', '2026-02-08 21:43:09', 0);
INSERT INTO `operation_log` VALUES (11, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-02-08 21:43:39', '2026-02-08 21:43:39', 0);
INSERT INTO `operation_log` VALUES (12, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 21:44:09', '2026-02-08 21:44:09', 0);
INSERT INTO `operation_log` VALUES (13, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-02-08 21:44:23', '2026-02-08 21:44:23', 0);
INSERT INTO `operation_log` VALUES (14, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 13, '2026-02-08 21:44:23', '2026-02-08 21:44:23', 0);
INSERT INTO `operation_log` VALUES (15, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 2, '2026-02-08 21:44:24', '2026-02-08 21:44:24', 0);
INSERT INTO `operation_log` VALUES (16, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:44:26', '2026-02-08 21:44:26', 0);
INSERT INTO `operation_log` VALUES (17, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:44:26', '2026-02-08 21:44:26', 0);
INSERT INTO `operation_log` VALUES (18, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 21:44:28', '2026-02-08 21:44:28', 0);
INSERT INTO `operation_log` VALUES (19, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:44:28', '2026-02-08 21:44:28', 0);
INSERT INTO `operation_log` VALUES (20, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:44:28', '2026-02-08 21:44:28', 0);
INSERT INTO `operation_log` VALUES (21, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 1, '2026-02-08 21:44:29', '2026-02-08 21:44:29', 0);
INSERT INTO `operation_log` VALUES (22, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 6, '2026-02-08 21:44:29', '2026-02-08 21:44:29', 0);
INSERT INTO `operation_log` VALUES (23, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 6, '2026-02-08 21:44:29', '2026-02-08 21:44:29', 0);
INSERT INTO `operation_log` VALUES (24, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 21:44:30', '2026-02-08 21:44:30', 0);
INSERT INTO `operation_log` VALUES (25, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:44:30', '2026-02-08 21:44:30', 0);
INSERT INTO `operation_log` VALUES (26, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:44:30', '2026-02-08 21:44:30', 0);
INSERT INTO `operation_log` VALUES (27, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[9]', '192.168.2.11', 1, NULL, 4, '2026-02-08 21:44:30', '2026-02-08 21:44:30', 0);
INSERT INTO `operation_log` VALUES (28, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[9, 1, 100]', '192.168.2.11', 1, NULL, 27, '2026-02-08 21:44:30', '2026-02-08 21:44:30', 0);
INSERT INTO `operation_log` VALUES (29, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[9]', '192.168.2.11', 1, NULL, 6, '2026-02-08 21:44:30', '2026-02-08 21:44:30', 0);
INSERT INTO `operation_log` VALUES (30, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 21:45:00', '2026-02-08 21:45:00', 0);
INSERT INTO `operation_log` VALUES (31, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:45:30', '2026-02-08 21:45:30', 0);
INSERT INTO `operation_log` VALUES (32, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 7, '2026-02-08 21:45:41', '2026-02-08 21:45:41', 0);
INSERT INTO `operation_log` VALUES (33, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 6, '2026-02-08 21:45:41', '2026-02-08 21:45:41', 0);
INSERT INTO `operation_log` VALUES (34, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-02-08 21:46:00', '2026-02-08 21:46:00', 0);
INSERT INTO `operation_log` VALUES (35, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[8]', '192.168.2.11', 1, NULL, 3, '2026-02-08 21:46:03', '2026-02-08 21:46:03', 0);
INSERT INTO `operation_log` VALUES (36, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[8, 1, 100]', '192.168.2.11', 1, NULL, 8, '2026-02-08 21:46:03', '2026-02-08 21:46:03', 0);
INSERT INTO `operation_log` VALUES (37, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[8]', '192.168.2.11', 1, NULL, 1, '2026-02-08 21:46:03', '2026-02-08 21:46:03', 0);
INSERT INTO `operation_log` VALUES (38, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[7]', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:46:03', '2026-02-08 21:46:03', 0);
INSERT INTO `operation_log` VALUES (39, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[7, 1, 100]', '192.168.2.11', 1, NULL, 9, '2026-02-08 21:46:03', '2026-02-08 21:46:03', 0);
INSERT INTO `operation_log` VALUES (40, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[7]', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:46:03', '2026-02-08 21:46:03', 0);
INSERT INTO `operation_log` VALUES (41, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[6]', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:46:04', '2026-02-08 21:46:04', 0);
INSERT INTO `operation_log` VALUES (42, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[6, 1, 100]', '192.168.2.11', 1, NULL, 12, '2026-02-08 21:46:04', '2026-02-08 21:46:04', 0);
INSERT INTO `operation_log` VALUES (43, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[6]', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:46:04', '2026-02-08 21:46:04', 0);
INSERT INTO `operation_log` VALUES (44, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[7]', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:46:05', '2026-02-08 21:46:05', 0);
INSERT INTO `operation_log` VALUES (45, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[7, 1, 100]', '192.168.2.11', 1, NULL, 10, '2026-02-08 21:46:05', '2026-02-08 21:46:05', 0);
INSERT INTO `operation_log` VALUES (46, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[8]', '192.168.2.11', 1, NULL, 4, '2026-02-08 21:46:05', '2026-02-08 21:46:05', 0);
INSERT INTO `operation_log` VALUES (47, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[8, 1, 100]', '192.168.2.11', 1, NULL, 9, '2026-02-08 21:46:05', '2026-02-08 21:46:05', 0);
INSERT INTO `operation_log` VALUES (48, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[9]', '192.168.2.11', 1, NULL, 4, '2026-02-08 21:46:06', '2026-02-08 21:46:06', 0);
INSERT INTO `operation_log` VALUES (49, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[9, 1, 100]', '192.168.2.11', 1, NULL, 9, '2026-02-08 21:46:06', '2026-02-08 21:46:06', 0);
INSERT INTO `operation_log` VALUES (50, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[9]', '192.168.2.11', 1, NULL, 4, '2026-02-08 21:46:06', '2026-02-08 21:46:06', 0);
INSERT INTO `operation_log` VALUES (51, 1, NULL, 6, '知识库', '知识库操作', 'GET', '/api/front/notes/9', '[9]', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:46:07', '2026-02-08 21:46:07', 0);
INSERT INTO `operation_log` VALUES (52, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 10, '2026-02-08 21:46:13', '2026-02-08 21:46:13', 0);
INSERT INTO `operation_log` VALUES (53, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 21:46:14', '2026-02-08 21:46:14', 0);
INSERT INTO `operation_log` VALUES (54, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 21:46:30', '2026-02-08 21:46:30', 0);
INSERT INTO `operation_log` VALUES (55, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-02-08 21:47:00', '2026-02-08 21:47:00', 0);
INSERT INTO `operation_log` VALUES (56, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 17, '2026-02-08 21:47:25', '2026-02-08 21:47:25', 0);
INSERT INTO `operation_log` VALUES (57, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:47:25', '2026-02-08 21:47:25', 0);
INSERT INTO `operation_log` VALUES (58, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 9, '2026-02-08 21:47:27', '2026-02-08 21:47:27', 0);
INSERT INTO `operation_log` VALUES (59, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 21:47:27', '2026-02-08 21:47:27', 0);
INSERT INTO `operation_log` VALUES (60, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:47:27', '2026-02-08 21:47:27', 0);
INSERT INTO `operation_log` VALUES (61, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-02-08 21:47:27', '2026-02-08 21:47:27', 0);
INSERT INTO `operation_log` VALUES (62, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 6, '2026-02-08 21:47:28', '2026-02-08 21:47:28', 0);
INSERT INTO `operation_log` VALUES (63, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 21:47:28', '2026-02-08 21:47:28', 0);
INSERT INTO `operation_log` VALUES (64, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:47:30', '2026-02-08 21:47:30', 0);
INSERT INTO `operation_log` VALUES (65, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-02-08 21:48:00', '2026-02-08 21:48:00', 0);
INSERT INTO `operation_log` VALUES (66, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 21:48:30', '2026-02-08 21:48:30', 0);
INSERT INTO `operation_log` VALUES (67, 1, NULL, 3, '任务管理', '任务管理新增', 'POST', '/api/front/task', '[TaskDTO(id=null, taskName=测试通知, taskDesc=, taskType=1, priority=1, status=1, startTime=2026-02-08T13:50:15, endTime=2026-02-08T13:59:25, repeatType=null, repeatEndType=null, repeatEndDate=null, repeatCount=null)]', '192.168.2.11', 1, NULL, 22, '2026-02-08 21:48:32', '2026-02-08 21:48:32', 0);
INSERT INTO `operation_log` VALUES (68, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 16, '2026-02-08 21:48:32', '2026-02-08 21:48:32', 0);
INSERT INTO `operation_log` VALUES (69, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 11, '2026-02-08 21:48:35', '2026-02-08 21:48:35', 0);
INSERT INTO `operation_log` VALUES (70, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 14, '2026-02-08 21:48:35', '2026-02-08 21:48:35', 0);
INSERT INTO `operation_log` VALUES (71, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 9, '2026-02-08 21:48:37', '2026-02-08 21:48:37', 0);
INSERT INTO `operation_log` VALUES (72, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 21:48:37', '2026-02-08 21:48:37', 0);
INSERT INTO `operation_log` VALUES (73, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 7, '2026-02-08 21:48:37', '2026-02-08 21:48:37', 0);
INSERT INTO `operation_log` VALUES (74, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 21:48:37', '2026-02-08 21:48:37', 0);
INSERT INTO `operation_log` VALUES (75, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-08 21:49:00', '2026-02-08 21:49:00', 0);
INSERT INTO `operation_log` VALUES (76, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:49:30', '2026-02-08 21:49:30', 0);
INSERT INTO `operation_log` VALUES (77, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-02-08 21:50:00', '2026-02-08 21:50:00', 0);
INSERT INTO `operation_log` VALUES (78, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-02-08 21:50:30', '2026-02-08 21:50:30', 0);
INSERT INTO `operation_log` VALUES (79, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-08 21:51:00', '2026-02-08 21:51:00', 0);
INSERT INTO `operation_log` VALUES (80, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-02-08 21:51:30', '2026-02-08 21:51:30', 0);
INSERT INTO `operation_log` VALUES (81, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 21:52:00', '2026-02-08 21:52:00', 0);
INSERT INTO `operation_log` VALUES (82, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:52:30', '2026-02-08 21:52:30', 0);
INSERT INTO `operation_log` VALUES (83, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 21:53:00', '2026-02-08 21:53:00', 0);
INSERT INTO `operation_log` VALUES (84, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 21:53:30', '2026-02-08 21:53:30', 0);
INSERT INTO `operation_log` VALUES (85, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 42, '2026-02-08 22:01:54', '2026-02-08 22:01:54', 0);
INSERT INTO `operation_log` VALUES (86, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:01:55', '2026-02-08 22:01:55', 0);
INSERT INTO `operation_log` VALUES (87, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 19, '2026-02-08 22:01:55', '2026-02-08 22:01:55', 0);
INSERT INTO `operation_log` VALUES (88, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:01:58', '2026-02-08 22:01:58', 0);
INSERT INTO `operation_log` VALUES (89, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:01:58', '2026-02-08 22:01:58', 0);
INSERT INTO `operation_log` VALUES (90, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 8, '2026-02-08 22:02:00', '2026-02-08 22:02:00', 0);
INSERT INTO `operation_log` VALUES (91, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:02:00', '2026-02-08 22:02:00', 0);
INSERT INTO `operation_log` VALUES (92, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-08 22:02:03', '2026-02-08 22:02:03', 0);
INSERT INTO `operation_log` VALUES (93, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:02:03', '2026-02-08 22:02:03', 0);
INSERT INTO `operation_log` VALUES (94, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:02:03', '2026-02-08 22:02:03', 0);
INSERT INTO `operation_log` VALUES (95, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:02:33', '2026-02-08 22:02:33', 0);
INSERT INTO `operation_log` VALUES (96, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:03:03', '2026-02-08 22:03:03', 0);
INSERT INTO `operation_log` VALUES (97, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:03:33', '2026-02-08 22:03:33', 0);
INSERT INTO `operation_log` VALUES (98, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-08 22:04:03', '2026-02-08 22:04:03', 0);
INSERT INTO `operation_log` VALUES (99, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:04:33', '2026-02-08 22:04:33', 0);
INSERT INTO `operation_log` VALUES (100, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-02-08 22:05:03', '2026-02-08 22:05:03', 0);
INSERT INTO `operation_log` VALUES (101, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:05:33', '2026-02-08 22:05:33', 0);
INSERT INTO `operation_log` VALUES (102, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 9, '2026-02-08 22:05:33', '2026-02-08 22:05:33', 0);
INSERT INTO `operation_log` VALUES (103, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:05:33', '2026-02-08 22:05:33', 0);
INSERT INTO `operation_log` VALUES (104, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:05:34', '2026-02-08 22:05:34', 0);
INSERT INTO `operation_log` VALUES (105, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 6, '2026-02-08 22:05:34', '2026-02-08 22:05:34', 0);
INSERT INTO `operation_log` VALUES (106, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 1, '2026-02-08 22:05:34', '2026-02-08 22:05:34', 0);
INSERT INTO `operation_log` VALUES (107, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:05:35', '2026-02-08 22:05:35', 0);
INSERT INTO `operation_log` VALUES (108, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 6, '2026-02-08 22:05:35', '2026-02-08 22:05:35', 0);
INSERT INTO `operation_log` VALUES (109, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:05:35', '2026-02-08 22:05:35', 0);
INSERT INTO `operation_log` VALUES (110, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:05:38', '2026-02-08 22:05:38', 0);
INSERT INTO `operation_log` VALUES (111, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:05:38', '2026-02-08 22:05:38', 0);
INSERT INTO `operation_log` VALUES (112, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-08 22:05:38', '2026-02-08 22:05:38', 0);
INSERT INTO `operation_log` VALUES (113, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 6, '2026-02-08 22:05:38', '2026-02-08 22:05:38', 0);
INSERT INTO `operation_log` VALUES (114, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:05:38', '2026-02-08 22:05:38', 0);
INSERT INTO `operation_log` VALUES (115, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 7, '2026-02-08 22:05:38', '2026-02-08 22:05:38', 0);
INSERT INTO `operation_log` VALUES (116, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:05:38', '2026-02-08 22:05:38', 0);
INSERT INTO `operation_log` VALUES (117, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:06:08', '2026-02-08 22:06:08', 0);
INSERT INTO `operation_log` VALUES (118, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-08 22:06:17', '2026-02-08 22:06:17', 0);
INSERT INTO `operation_log` VALUES (119, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:06:17', '2026-02-08 22:06:17', 0);
INSERT INTO `operation_log` VALUES (120, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:06:17', '2026-02-08 22:06:17', 0);
INSERT INTO `operation_log` VALUES (121, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:06:17', '2026-02-08 22:06:17', 0);
INSERT INTO `operation_log` VALUES (122, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-08 22:06:17', '2026-02-08 22:06:17', 0);
INSERT INTO `operation_log` VALUES (123, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 8, '2026-02-08 22:06:23', '2026-02-08 22:06:23', 0);
INSERT INTO `operation_log` VALUES (124, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 1, '2026-02-08 22:06:23', '2026-02-08 22:06:23', 0);
INSERT INTO `operation_log` VALUES (125, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:06:26', '2026-02-08 22:06:26', 0);
INSERT INTO `operation_log` VALUES (126, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-08 22:06:26', '2026-02-08 22:06:26', 0);
INSERT INTO `operation_log` VALUES (127, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:06:35', '2026-02-08 22:06:35', 0);
INSERT INTO `operation_log` VALUES (128, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 8, '2026-02-08 22:06:35', '2026-02-08 22:06:35', 0);
INSERT INTO `operation_log` VALUES (129, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:06:35', '2026-02-08 22:06:35', 0);
INSERT INTO `operation_log` VALUES (130, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-08 22:06:35', '2026-02-08 22:06:35', 0);
INSERT INTO `operation_log` VALUES (131, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-08 22:06:35', '2026-02-08 22:06:35', 0);
INSERT INTO `operation_log` VALUES (132, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:07:05', '2026-02-08 22:07:05', 0);
INSERT INTO `operation_log` VALUES (133, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 14, '2026-02-08 22:07:36', '2026-02-08 22:07:36', 0);
INSERT INTO `operation_log` VALUES (134, 1, NULL, 3, '系统', '系统操作', 'POST', '/api/front/notifications/check-overdue-tasks', '', '192.168.2.11', 1, NULL, 79, '2026-02-08 22:07:47', '2026-02-08 22:07:47', 0);
INSERT INTO `operation_log` VALUES (135, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 108, '2026-02-08 22:07:47', '2026-02-08 22:07:47', 0);
INSERT INTO `operation_log` VALUES (136, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:07:47', '2026-02-08 22:07:47', 0);
INSERT INTO `operation_log` VALUES (137, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 13, '2026-02-08 22:07:55', '2026-02-08 22:07:55', 0);
INSERT INTO `operation_log` VALUES (138, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-02-08 22:07:55', '2026-02-08 22:07:55', 0);
INSERT INTO `operation_log` VALUES (139, 1, NULL, 3, '系统', '系统操作', 'POST', '/api/front/notifications/check-overdue-tasks', '', '192.168.2.11', 1, NULL, 11, '2026-02-08 22:07:59', '2026-02-08 22:07:59', 0);
INSERT INTO `operation_log` VALUES (140, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 13, '2026-02-08 22:07:59', '2026-02-08 22:07:59', 0);
INSERT INTO `operation_log` VALUES (141, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:07:59', '2026-02-08 22:07:59', 0);
INSERT INTO `operation_log` VALUES (142, 1, NULL, 4, '系统', '系统操作', 'PUT', '/api/front/notifications/2/read', '[2]', '192.168.2.11', 1, NULL, 42, '2026-02-08 22:08:03', '2026-02-08 22:08:03', 0);
INSERT INTO `operation_log` VALUES (143, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-02-08 22:08:03', '2026-02-08 22:08:03', 0);
INSERT INTO `operation_log` VALUES (144, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:08:05', '2026-02-08 22:08:05', 0);
INSERT INTO `operation_log` VALUES (145, 1, NULL, 3, '系统', '系统操作', 'POST', '/api/front/notifications/check-overdue-tasks', '', '192.168.2.11', 1, NULL, 14, '2026-02-08 22:08:07', '2026-02-08 22:08:07', 0);
INSERT INTO `operation_log` VALUES (146, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 16, '2026-02-08 22:08:07', '2026-02-08 22:08:07', 0);
INSERT INTO `operation_log` VALUES (147, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:08:07', '2026-02-08 22:08:07', 0);
INSERT INTO `operation_log` VALUES (148, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 25, '2026-02-08 22:08:15', '2026-02-08 22:08:15', 0);
INSERT INTO `operation_log` VALUES (149, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 31, '2026-02-08 22:08:15', '2026-02-08 22:08:15', 0);
INSERT INTO `operation_log` VALUES (150, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.2.11', 1, NULL, 62, '2026-02-08 22:08:15', '2026-02-08 22:08:15', 0);
INSERT INTO `operation_log` VALUES (151, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 2]', '192.168.2.11', 1, NULL, 14, '2026-02-08 22:08:15', '2026-02-08 22:08:15', 0);
INSERT INTO `operation_log` VALUES (152, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:08:35', '2026-02-08 22:08:35', 0);
INSERT INTO `operation_log` VALUES (153, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:09:05', '2026-02-08 22:09:05', 0);
INSERT INTO `operation_log` VALUES (154, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:09:35', '2026-02-08 22:09:35', 0);
INSERT INTO `operation_log` VALUES (155, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 21, '2026-02-08 22:09:44', '2026-02-08 22:09:44', 0);
INSERT INTO `operation_log` VALUES (156, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-02-08 22:10:05', '2026-02-08 22:10:05', 0);
INSERT INTO `operation_log` VALUES (157, 1, NULL, 6, '系统', '系统操作', 'GET', '/api/front/export/tasks/csv', '[org.springframework.security.web.header.HeaderWriterFilter$HeaderWriterResponse@6c337c67]', '192.168.2.11', 1, NULL, 10, '2026-02-08 22:10:12', '2026-02-08 22:10:12', 0);
INSERT INTO `operation_log` VALUES (158, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:10:35', '2026-02-08 22:10:35', 0);
INSERT INTO `operation_log` VALUES (159, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-02-08 22:11:05', '2026-02-08 22:11:05', 0);
INSERT INTO `operation_log` VALUES (160, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-08 22:11:35', '2026-02-08 22:11:35', 0);
INSERT INTO `operation_log` VALUES (161, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-08 22:12:05', '2026-02-08 22:12:05', 0);
INSERT INTO `operation_log` VALUES (162, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:12:35', '2026-02-08 22:12:35', 0);
INSERT INTO `operation_log` VALUES (163, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:13:05', '2026-02-08 22:13:05', 0);
INSERT INTO `operation_log` VALUES (164, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:13:35', '2026-02-08 22:13:35', 0);
INSERT INTO `operation_log` VALUES (165, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:14:05', '2026-02-08 22:14:05', 0);
INSERT INTO `operation_log` VALUES (166, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:14:35', '2026-02-08 22:14:35', 0);
INSERT INTO `operation_log` VALUES (167, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:15:05', '2026-02-08 22:15:05', 0);
INSERT INTO `operation_log` VALUES (168, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 27, '2026-02-08 22:24:21', '2026-02-08 22:24:21', 0);
INSERT INTO `operation_log` VALUES (169, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 30, '2026-02-08 22:24:21', '2026-02-08 22:24:21', 0);
INSERT INTO `operation_log` VALUES (170, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 148, '2026-02-08 22:24:21', '2026-02-08 22:24:21', 0);
INSERT INTO `operation_log` VALUES (171, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 8, '2026-02-08 22:24:28', '2026-02-08 22:24:28', 0);
INSERT INTO `operation_log` VALUES (172, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-08 22:24:28', '2026-02-08 22:24:28', 0);
INSERT INTO `operation_log` VALUES (173, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 6, '2026-02-08 22:24:37', '2026-02-08 22:24:37', 0);
INSERT INTO `operation_log` VALUES (174, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 69, '2026-02-08 22:24:38', '2026-02-08 22:24:38', 0);
INSERT INTO `operation_log` VALUES (175, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 73, '2026-02-08 22:24:38', '2026-02-08 22:24:38', 0);
INSERT INTO `operation_log` VALUES (176, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:24:38', '2026-02-08 22:24:38', 0);
INSERT INTO `operation_log` VALUES (177, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 12, '2026-02-08 22:24:38', '2026-02-08 22:24:38', 0);
INSERT INTO `operation_log` VALUES (178, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.2.11', 1, NULL, 24, '2026-02-08 22:24:38', '2026-02-08 22:24:38', 0);
INSERT INTO `operation_log` VALUES (179, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 2]', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:24:38', '2026-02-08 22:24:38', 0);
INSERT INTO `operation_log` VALUES (180, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:24:51', '2026-02-08 22:24:51', 0);
INSERT INTO `operation_log` VALUES (181, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-08 22:25:21', '2026-02-08 22:25:21', 0);
INSERT INTO `operation_log` VALUES (182, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-08 22:25:51', '2026-02-08 22:25:51', 0);
INSERT INTO `operation_log` VALUES (183, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:26:21', '2026-02-08 22:26:21', 0);
INSERT INTO `operation_log` VALUES (184, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:26:51', '2026-02-08 22:26:51', 0);
INSERT INTO `operation_log` VALUES (185, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:27:21', '2026-02-08 22:27:21', 0);
INSERT INTO `operation_log` VALUES (186, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-08 22:27:51', '2026-02-08 22:27:51', 0);
INSERT INTO `operation_log` VALUES (187, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-02-08 22:28:52', '2026-02-08 22:28:52', 0);
INSERT INTO `operation_log` VALUES (188, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-02-08 22:29:53', '2026-02-08 22:29:53', 0);
INSERT INTO `operation_log` VALUES (189, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:30:53', '2026-02-08 22:30:53', 0);
INSERT INTO `operation_log` VALUES (190, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:31:53', '2026-02-08 22:31:53', 0);
INSERT INTO `operation_log` VALUES (191, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:39:02', '2026-02-08 22:39:02', 0);
INSERT INTO `operation_log` VALUES (192, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 1, '2026-02-08 22:39:02', '2026-02-08 22:39:02', 0);
INSERT INTO `operation_log` VALUES (193, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:49:21', '2026-02-08 22:49:21', 0);
INSERT INTO `operation_log` VALUES (194, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-08 22:49:21', '2026-02-08 22:49:21', 0);
INSERT INTO `operation_log` VALUES (195, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:49:51', '2026-02-08 22:49:51', 0);
INSERT INTO `operation_log` VALUES (196, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:50:21', '2026-02-08 22:50:21', 0);
INSERT INTO `operation_log` VALUES (197, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:50:51', '2026-02-08 22:50:51', 0);
INSERT INTO `operation_log` VALUES (198, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:51:21', '2026-02-08 22:51:21', 0);
INSERT INTO `operation_log` VALUES (199, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:51:51', '2026-02-08 22:51:51', 0);
INSERT INTO `operation_log` VALUES (200, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:52:07', '2026-02-08 22:52:07', 0);
INSERT INTO `operation_log` VALUES (201, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:52:07', '2026-02-08 22:52:07', 0);
INSERT INTO `operation_log` VALUES (202, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.2.11', 1, NULL, 16, '2026-02-08 22:52:07', '2026-02-08 22:52:07', 0);
INSERT INTO `operation_log` VALUES (203, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 2]', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:52:07', '2026-02-08 22:52:07', 0);
INSERT INTO `operation_log` VALUES (204, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:52:07', '2026-02-08 22:52:07', 0);
INSERT INTO `operation_log` VALUES (205, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 8, '2026-02-08 22:52:07', '2026-02-08 22:52:07', 0);
INSERT INTO `operation_log` VALUES (206, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 10, '2026-02-08 22:52:08', '2026-02-08 22:52:08', 0);
INSERT INTO `operation_log` VALUES (207, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:52:21', '2026-02-08 22:52:21', 0);
INSERT INTO `operation_log` VALUES (208, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:52:51', '2026-02-08 22:52:51', 0);
INSERT INTO `operation_log` VALUES (209, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:53:21', '2026-02-08 22:53:21', 0);
INSERT INTO `operation_log` VALUES (210, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:53:53', '2026-02-08 22:53:53', 0);
INSERT INTO `operation_log` VALUES (211, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:54:21', '2026-02-08 22:54:21', 0);
INSERT INTO `operation_log` VALUES (212, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-02-08 22:54:51', '2026-02-08 22:54:51', 0);
INSERT INTO `operation_log` VALUES (213, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:55:52', '2026-02-08 22:55:52', 0);
INSERT INTO `operation_log` VALUES (214, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 22:56:53', '2026-02-08 22:56:53', 0);
INSERT INTO `operation_log` VALUES (215, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 22:57:53', '2026-02-08 22:57:53', 0);
INSERT INTO `operation_log` VALUES (216, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 22:58:53', '2026-02-08 22:58:53', 0);
INSERT INTO `operation_log` VALUES (217, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-02-08 22:59:53', '2026-02-08 22:59:53', 0);
INSERT INTO `operation_log` VALUES (218, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-02-08 23:00:53', '2026-02-08 23:00:53', 0);
INSERT INTO `operation_log` VALUES (219, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 23:01:53', '2026-02-08 23:01:53', 0);
INSERT INTO `operation_log` VALUES (220, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 23:27:26', '2026-02-08 23:27:26', 0);
INSERT INTO `operation_log` VALUES (221, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-08 23:27:27', '2026-02-08 23:27:27', 0);
INSERT INTO `operation_log` VALUES (222, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 23:27:58', '2026-02-08 23:27:58', 0);
INSERT INTO `operation_log` VALUES (223, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-08 23:28:28', '2026-02-08 23:28:28', 0);
INSERT INTO `operation_log` VALUES (224, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 23:28:58', '2026-02-08 23:28:58', 0);
INSERT INTO `operation_log` VALUES (225, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 23:29:28', '2026-02-08 23:29:28', 0);
INSERT INTO `operation_log` VALUES (226, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-08 23:29:58', '2026-02-08 23:29:58', 0);
INSERT INTO `operation_log` VALUES (227, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 23:30:28', '2026-02-08 23:30:28', 0);
INSERT INTO `operation_log` VALUES (228, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-08 23:31:53', '2026-02-08 23:31:53', 0);
INSERT INTO `operation_log` VALUES (229, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-08 23:32:53', '2026-02-08 23:32:53', 0);
INSERT INTO `operation_log` VALUES (230, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-08 23:33:33', '2026-02-08 23:33:33', 0);
INSERT INTO `operation_log` VALUES (231, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 14, '2026-02-09 12:07:28', '2026-02-09 12:07:28', 0);
INSERT INTO `operation_log` VALUES (232, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-02-09 12:07:57', '2026-02-09 12:07:57', 0);
INSERT INTO `operation_log` VALUES (233, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-02-09 12:08:27', '2026-02-09 12:08:27', 0);
INSERT INTO `operation_log` VALUES (234, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:08:57', '2026-02-09 12:08:57', 0);
INSERT INTO `operation_log` VALUES (235, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:09:27', '2026-02-09 12:09:27', 0);
INSERT INTO `operation_log` VALUES (236, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:09:57', '2026-02-09 12:09:57', 0);
INSERT INTO `operation_log` VALUES (237, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:10:27', '2026-02-09 12:10:27', 0);
INSERT INTO `operation_log` VALUES (238, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 11, '2026-02-09 12:10:57', '2026-02-09 12:10:57', 0);
INSERT INTO `operation_log` VALUES (239, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:11:58', '2026-02-09 12:11:58', 0);
INSERT INTO `operation_log` VALUES (240, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:12:24', '2026-02-09 12:12:24', 0);
INSERT INTO `operation_log` VALUES (241, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:12:24', '2026-02-09 12:12:24', 0);
INSERT INTO `operation_log` VALUES (242, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:12:29', '2026-02-09 12:12:29', 0);
INSERT INTO `operation_log` VALUES (243, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:12:31', '2026-02-09 12:12:31', 0);
INSERT INTO `operation_log` VALUES (244, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:13:01', '2026-02-09 12:13:01', 0);
INSERT INTO `operation_log` VALUES (245, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:13:31', '2026-02-09 12:13:31', 0);
INSERT INTO `operation_log` VALUES (246, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:14:01', '2026-02-09 12:14:01', 0);
INSERT INTO `operation_log` VALUES (247, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:14:31', '2026-02-09 12:14:31', 0);
INSERT INTO `operation_log` VALUES (248, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:14:44', '2026-02-09 12:14:44', 0);
INSERT INTO `operation_log` VALUES (249, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-02-09 12:14:45', '2026-02-09 12:14:45', 0);
INSERT INTO `operation_log` VALUES (250, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:15:15', '2026-02-09 12:15:15', 0);
INSERT INTO `operation_log` VALUES (251, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-02-09 12:15:45', '2026-02-09 12:15:45', 0);
INSERT INTO `operation_log` VALUES (252, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:16:15', '2026-02-09 12:16:15', 0);
INSERT INTO `operation_log` VALUES (253, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:16:45', '2026-02-09 12:16:45', 0);
INSERT INTO `operation_log` VALUES (254, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 12, '2026-02-09 12:17:15', '2026-02-09 12:17:15', 0);
INSERT INTO `operation_log` VALUES (255, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 11, '2026-02-09 12:17:45', '2026-02-09 12:17:45', 0);
INSERT INTO `operation_log` VALUES (256, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:18:18', '2026-02-09 12:18:18', 0);
INSERT INTO `operation_log` VALUES (257, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:19:18', '2026-02-09 12:19:18', 0);
INSERT INTO `operation_log` VALUES (258, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:19:33', '2026-02-09 12:19:33', 0);
INSERT INTO `operation_log` VALUES (259, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:19:34', '2026-02-09 12:19:34', 0);
INSERT INTO `operation_log` VALUES (260, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:19:36', '2026-02-09 12:19:36', 0);
INSERT INTO `operation_log` VALUES (261, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 25, '2026-02-09 12:19:50', '2026-02-09 12:19:50', 0);
INSERT INTO `operation_log` VALUES (262, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 41, '2026-02-09 12:19:50', '2026-02-09 12:19:50', 0);
INSERT INTO `operation_log` VALUES (263, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.2.11', 1, NULL, 65, '2026-02-09 12:19:50', '2026-02-09 12:19:50', 0);
INSERT INTO `operation_log` VALUES (264, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 2]', '192.168.2.11', 1, NULL, 21, '2026-02-09 12:19:50', '2026-02-09 12:19:50', 0);
INSERT INTO `operation_log` VALUES (265, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 23, '2026-02-09 12:19:51', '2026-02-09 12:19:51', 0);
INSERT INTO `operation_log` VALUES (266, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 23, '2026-02-09 12:19:51', '2026-02-09 12:19:51', 0);
INSERT INTO `operation_log` VALUES (267, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 185, '2026-02-09 12:19:52', '2026-02-09 12:19:52', 0);
INSERT INTO `operation_log` VALUES (268, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:20:06', '2026-02-09 12:20:06', 0);
INSERT INTO `operation_log` VALUES (269, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-02-09 12:20:36', '2026-02-09 12:20:36', 0);
INSERT INTO `operation_log` VALUES (270, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 13, '2026-02-09 12:21:06', '2026-02-09 12:21:06', 0);
INSERT INTO `operation_log` VALUES (271, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 10, '2026-02-09 12:21:36', '2026-02-09 12:21:36', 0);
INSERT INTO `operation_log` VALUES (272, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-02-09 12:22:06', '2026-02-09 12:22:06', 0);
INSERT INTO `operation_log` VALUES (273, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-02-09 12:22:36', '2026-02-09 12:22:36', 0);
INSERT INTO `operation_log` VALUES (274, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:23:06', '2026-02-09 12:23:06', 0);
INSERT INTO `operation_log` VALUES (275, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:23:36', '2026-02-09 12:23:36', 0);
INSERT INTO `operation_log` VALUES (276, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-02-09 12:24:06', '2026-02-09 12:24:06', 0);
INSERT INTO `operation_log` VALUES (277, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-02-09 12:24:36', '2026-02-09 12:24:36', 0);
INSERT INTO `operation_log` VALUES (278, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:25:07', '2026-02-09 12:25:07', 0);
INSERT INTO `operation_log` VALUES (279, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 44, '2026-02-09 12:27:44', '2026-02-09 12:27:44', 0);
INSERT INTO `operation_log` VALUES (280, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 29, '2026-02-09 12:27:44', '2026-02-09 12:27:44', 0);
INSERT INTO `operation_log` VALUES (281, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 40, '2026-02-09 12:27:44', '2026-02-09 12:27:44', 0);
INSERT INTO `operation_log` VALUES (282, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:27:47', '2026-02-09 12:27:47', 0);
INSERT INTO `operation_log` VALUES (283, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/7', '[7]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:27:48', '2026-02-09 12:27:48', 0);
INSERT INTO `operation_log` VALUES (284, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 17, '2026-02-09 12:27:52', '2026-02-09 12:27:52', 0);
INSERT INTO `operation_log` VALUES (285, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:27:52', '2026-02-09 12:27:52', 0);
INSERT INTO `operation_log` VALUES (286, 1, NULL, 3, '系统', '系统操作', 'POST', '/api/front/notifications/check-overdue-tasks', '', '192.168.2.11', 1, NULL, 76, '2026-02-09 12:27:53', '2026-02-09 12:27:53', 0);
INSERT INTO `operation_log` VALUES (287, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 17, '2026-02-09 12:27:53', '2026-02-09 12:27:53', 0);
INSERT INTO `operation_log` VALUES (288, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:27:53', '2026-02-09 12:27:53', 0);
INSERT INTO `operation_log` VALUES (289, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:28:14', '2026-02-09 12:28:14', 0);
INSERT INTO `operation_log` VALUES (290, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-02-09 12:28:44', '2026-02-09 12:28:44', 0);
INSERT INTO `operation_log` VALUES (291, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:29:14', '2026-02-09 12:29:14', 0);
INSERT INTO `operation_log` VALUES (292, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:29:17', '2026-02-09 12:29:17', 0);
INSERT INTO `operation_log` VALUES (293, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:29:17', '2026-02-09 12:29:17', 0);
INSERT INTO `operation_log` VALUES (294, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:29:17', '2026-02-09 12:29:17', 0);
INSERT INTO `operation_log` VALUES (295, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:29:17', '2026-02-09 12:29:17', 0);
INSERT INTO `operation_log` VALUES (296, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.2.11', 1, NULL, 29, '2026-02-09 12:29:17', '2026-02-09 12:29:17', 0);
INSERT INTO `operation_log` VALUES (297, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 2]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:29:17', '2026-02-09 12:29:17', 0);
INSERT INTO `operation_log` VALUES (298, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[9]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:29:24', '2026-02-09 12:29:24', 0);
INSERT INTO `operation_log` VALUES (299, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[9, 1, 100]', '192.168.2.11', 1, NULL, 62, '2026-02-09 12:29:24', '2026-02-09 12:29:24', 0);
INSERT INTO `operation_log` VALUES (300, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[9]', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:29:24', '2026-02-09 12:29:24', 0);
INSERT INTO `operation_log` VALUES (301, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:29:44', '2026-02-09 12:29:44', 0);
INSERT INTO `operation_log` VALUES (302, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:30:14', '2026-02-09 12:30:14', 0);
INSERT INTO `operation_log` VALUES (303, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 10, '2026-02-09 12:30:44', '2026-02-09 12:30:44', 0);
INSERT INTO `operation_log` VALUES (304, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:31:14', '2026-02-09 12:31:14', 0);
INSERT INTO `operation_log` VALUES (305, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:32:15', '2026-02-09 12:32:15', 0);
INSERT INTO `operation_log` VALUES (306, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:33:16', '2026-02-09 12:33:16', 0);
INSERT INTO `operation_log` VALUES (307, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:34:17', '2026-02-09 12:34:17', 0);
INSERT INTO `operation_log` VALUES (308, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:35:18', '2026-02-09 12:35:18', 0);
INSERT INTO `operation_log` VALUES (309, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:36:18', '2026-02-09 12:36:18', 0);
INSERT INTO `operation_log` VALUES (310, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-02-09 12:37:18', '2026-02-09 12:37:18', 0);
INSERT INTO `operation_log` VALUES (311, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:38:00', '2026-02-09 12:38:00', 0);
INSERT INTO `operation_log` VALUES (312, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:38:00', '2026-02-09 12:38:00', 0);
INSERT INTO `operation_log` VALUES (313, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:38:00', '2026-02-09 12:38:00', 0);
INSERT INTO `operation_log` VALUES (314, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:38:30', '2026-02-09 12:38:30', 0);
INSERT INTO `operation_log` VALUES (315, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:39:00', '2026-02-09 12:39:00', 0);
INSERT INTO `operation_log` VALUES (316, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:39:30', '2026-02-09 12:39:30', 0);
INSERT INTO `operation_log` VALUES (317, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:40:00', '2026-02-09 12:40:00', 0);
INSERT INTO `operation_log` VALUES (318, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:40:30', '2026-02-09 12:40:30', 0);
INSERT INTO `operation_log` VALUES (319, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:41:00', '2026-02-09 12:41:00', 0);
INSERT INTO `operation_log` VALUES (320, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:41:30', '2026-02-09 12:41:30', 0);
INSERT INTO `operation_log` VALUES (321, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:42:18', '2026-02-09 12:42:18', 0);
INSERT INTO `operation_log` VALUES (322, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:43:18', '2026-02-09 12:43:18', 0);
INSERT INTO `operation_log` VALUES (323, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:44:18', '2026-02-09 12:44:18', 0);
INSERT INTO `operation_log` VALUES (324, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:45:04', '2026-02-09 12:45:04', 0);
INSERT INTO `operation_log` VALUES (325, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:45:04', '2026-02-09 12:45:04', 0);
INSERT INTO `operation_log` VALUES (326, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:45:04', '2026-02-09 12:45:04', 0);
INSERT INTO `operation_log` VALUES (327, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:45:35', '2026-02-09 12:45:35', 0);
INSERT INTO `operation_log` VALUES (328, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:45:36', '2026-02-09 12:45:36', 0);
INSERT INTO `operation_log` VALUES (329, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:46:06', '2026-02-09 12:46:06', 0);
INSERT INTO `operation_log` VALUES (330, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:46:36', '2026-02-09 12:46:36', 0);
INSERT INTO `operation_log` VALUES (331, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:47:06', '2026-02-09 12:47:06', 0);
INSERT INTO `operation_log` VALUES (332, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:47:36', '2026-02-09 12:47:36', 0);
INSERT INTO `operation_log` VALUES (333, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:48:06', '2026-02-09 12:48:06', 0);
INSERT INTO `operation_log` VALUES (334, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-02-09 12:48:23', '2026-02-09 12:48:23', 0);
INSERT INTO `operation_log` VALUES (335, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:48:27', '2026-02-09 12:48:27', 0);
INSERT INTO `operation_log` VALUES (336, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:48:27', '2026-02-09 12:48:27', 0);
INSERT INTO `operation_log` VALUES (337, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.2.11', 1, NULL, 14, '2026-02-09 12:48:27', '2026-02-09 12:48:27', 0);
INSERT INTO `operation_log` VALUES (338, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 2]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:48:27', '2026-02-09 12:48:27', 0);
INSERT INTO `operation_log` VALUES (339, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 26, '2026-02-09 12:48:31', '2026-02-09 12:48:31', 0);
INSERT INTO `operation_log` VALUES (340, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:48:39', '2026-02-09 12:48:39', 0);
INSERT INTO `operation_log` VALUES (341, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:48:39', '2026-02-09 12:48:39', 0);
INSERT INTO `operation_log` VALUES (342, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 10, '2026-02-09 12:48:41', '2026-02-09 12:48:41', 0);
INSERT INTO `operation_log` VALUES (343, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 10, '2026-02-09 12:48:42', '2026-02-09 12:48:42', 0);
INSERT INTO `operation_log` VALUES (344, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:48:44', '2026-02-09 12:48:44', 0);
INSERT INTO `operation_log` VALUES (345, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 14, '2026-02-09 12:48:46', '2026-02-09 12:48:46', 0);
INSERT INTO `operation_log` VALUES (346, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 12, '2026-02-09 12:48:46', '2026-02-09 12:48:46', 0);
INSERT INTO `operation_log` VALUES (347, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.2.11', 1, NULL, 29, '2026-02-09 12:48:46', '2026-02-09 12:48:46', 0);
INSERT INTO `operation_log` VALUES (348, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 2]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:48:46', '2026-02-09 12:48:46', 0);
INSERT INTO `operation_log` VALUES (349, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:48:47', '2026-02-09 12:48:47', 0);
INSERT INTO `operation_log` VALUES (350, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:48:47', '2026-02-09 12:48:47', 0);
INSERT INTO `operation_log` VALUES (351, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 11, '2026-02-09 12:48:48', '2026-02-09 12:48:48', 0);
INSERT INTO `operation_log` VALUES (352, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 14, '2026-02-09 12:48:49', '2026-02-09 12:48:49', 0);
INSERT INTO `operation_log` VALUES (353, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-02-09 12:49:14', '2026-02-09 12:49:14', 0);
INSERT INTO `operation_log` VALUES (354, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:20', '2026-02-09 12:49:20', 0);
INSERT INTO `operation_log` VALUES (355, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:49:20', '2026-02-09 12:49:20', 0);
INSERT INTO `operation_log` VALUES (356, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:49:20', '2026-02-09 12:49:20', 0);
INSERT INTO `operation_log` VALUES (357, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[9]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:21', '2026-02-09 12:49:21', 0);
INSERT INTO `operation_log` VALUES (358, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[9, 1, 100]', '192.168.2.11', 1, NULL, 7, '2026-02-09 12:49:21', '2026-02-09 12:49:21', 0);
INSERT INTO `operation_log` VALUES (359, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[9]', '192.168.2.11', 1, NULL, 1, '2026-02-09 12:49:21', '2026-02-09 12:49:21', 0);
INSERT INTO `operation_log` VALUES (360, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[8]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:22', '2026-02-09 12:49:22', 0);
INSERT INTO `operation_log` VALUES (361, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[8, 1, 100]', '192.168.2.11', 1, NULL, 11, '2026-02-09 12:49:22', '2026-02-09 12:49:22', 0);
INSERT INTO `operation_log` VALUES (362, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[8]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:22', '2026-02-09 12:49:22', 0);
INSERT INTO `operation_log` VALUES (363, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[7]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:22', '2026-02-09 12:49:22', 0);
INSERT INTO `operation_log` VALUES (364, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[7, 1, 100]', '192.168.2.11', 1, NULL, 9, '2026-02-09 12:49:22', '2026-02-09 12:49:22', 0);
INSERT INTO `operation_log` VALUES (365, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[7]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:22', '2026-02-09 12:49:22', 0);
INSERT INTO `operation_log` VALUES (366, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[6]', '192.168.2.11', 1, NULL, 1, '2026-02-09 12:49:23', '2026-02-09 12:49:23', 0);
INSERT INTO `operation_log` VALUES (367, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[6, 1, 100]', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:49:23', '2026-02-09 12:49:23', 0);
INSERT INTO `operation_log` VALUES (368, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[6]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:49:23', '2026-02-09 12:49:23', 0);
INSERT INTO `operation_log` VALUES (369, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[7]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:23', '2026-02-09 12:49:23', 0);
INSERT INTO `operation_log` VALUES (370, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[7, 1, 100]', '192.168.2.11', 1, NULL, 9, '2026-02-09 12:49:23', '2026-02-09 12:49:23', 0);
INSERT INTO `operation_log` VALUES (371, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 16, '2026-02-09 12:49:25', '2026-02-09 12:49:25', 0);
INSERT INTO `operation_log` VALUES (372, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:26', '2026-02-09 12:49:26', 0);
INSERT INTO `operation_log` VALUES (373, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:49:50', '2026-02-09 12:49:50', 0);
INSERT INTO `operation_log` VALUES (374, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:49:52', '2026-02-09 12:49:52', 0);
INSERT INTO `operation_log` VALUES (375, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-02]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (376, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-03]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (377, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-01]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (378, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-05]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (379, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-04]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (380, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-06]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (381, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-12]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (382, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-11]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (383, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (384, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-10]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (385, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (386, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-07]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (387, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-13]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (388, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-14]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (389, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-18]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (390, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-16]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (391, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-17]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (392, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-15]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (393, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-19]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (394, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-20]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (395, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-21]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (396, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-23]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (397, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-22]', '192.168.2.11', 1, NULL, 1, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (398, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-24]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (399, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-25]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (400, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-26]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (401, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-27]', '192.168.2.11', 1, NULL, 1, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (402, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-28]', '192.168.2.11', 1, NULL, 1, '2026-02-09 12:49:54', '2026-02-09 12:49:54', 0);
INSERT INTO `operation_log` VALUES (403, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-03]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (404, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-04]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (405, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-01]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (406, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-05]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (407, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-06]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (408, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-02]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (409, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-07]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (410, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-09]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (411, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-10]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (412, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-08]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (413, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-12]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (414, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-11]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (415, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-13]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (416, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-14]', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (417, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-15]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (418, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-17]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (419, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-16]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (420, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-18]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (421, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-19]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (422, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-20]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (423, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-21]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (424, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-24]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (425, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-23]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (426, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-22]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (427, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-25]', '192.168.2.11', 1, NULL, 1, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (428, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-26]', '192.168.2.11', 1, NULL, 1, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (429, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-27]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (430, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-29]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (431, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-28]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (432, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-30]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (433, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-31]', '192.168.2.11', 1, NULL, 1, '2026-02-09 12:49:59', '2026-02-09 12:49:59', 0);
INSERT INTO `operation_log` VALUES (434, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-04]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:50:02', '2026-02-09 12:50:02', 0);
INSERT INTO `operation_log` VALUES (435, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-05]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:50:02', '2026-02-09 12:50:02', 0);
INSERT INTO `operation_log` VALUES (436, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-06]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:50:02', '2026-02-09 12:50:02', 0);
INSERT INTO `operation_log` VALUES (437, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-07]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:50:02', '2026-02-09 12:50:02', 0);
INSERT INTO `operation_log` VALUES (438, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-09]', '192.168.2.11', 1, NULL, 1, '2026-02-09 12:50:02', '2026-02-09 12:50:02', 0);
INSERT INTO `operation_log` VALUES (439, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-08]', '192.168.2.11', 1, NULL, 1, '2026-02-09 12:50:02', '2026-02-09 12:50:02', 0);
INSERT INTO `operation_log` VALUES (440, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-10]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:50:02', '2026-02-09 12:50:02', 0);
INSERT INTO `operation_log` VALUES (441, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-09]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:50:07', '2026-02-09 12:50:07', 0);
INSERT INTO `operation_log` VALUES (442, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 8, '2026-02-09 12:50:14', '2026-02-09 12:50:14', 0);
INSERT INTO `operation_log` VALUES (443, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:50:14', '2026-02-09 12:50:14', 0);
INSERT INTO `operation_log` VALUES (444, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercise-types', '', '192.168.2.11', 1, NULL, 31, '2026-02-09 12:50:18', '2026-02-09 12:50:18', 0);
INSERT INTO `operation_log` VALUES (445, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/sleep/duration-by-date', '[2026-02-01, 2026-02-28]', '192.168.2.11', 1, NULL, 38, '2026-02-09 12:50:18', '2026-02-09 12:50:18', 0);
INSERT INTO `operation_log` VALUES (446, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/duration-by-date', '[2026-02-01, 2026-02-28]', '192.168.2.11', 1, NULL, 54, '2026-02-09 12:50:18', '2026-02-09 12:50:18', 0);
INSERT INTO `operation_log` VALUES (447, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/count-by-type', '[2026-02-01, 2026-02-28]', '192.168.2.11', 1, NULL, 56, '2026-02-09 12:50:18', '2026-02-09 12:50:18', 0);
INSERT INTO `operation_log` VALUES (448, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/reports/summary', '[2026-02-01, 2026-02-28]', '192.168.2.11', 1, NULL, 65, '2026-02-09 12:50:18', '2026-02-09 12:50:18', 0);
INSERT INTO `operation_log` VALUES (449, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:50:20', '2026-02-09 12:50:20', 0);
INSERT INTO `operation_log` VALUES (450, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercise-types', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:50:21', '2026-02-09 12:50:21', 0);
INSERT INTO `operation_log` VALUES (451, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/total-calories', '[null, null]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:50:21', '2026-02-09 12:50:21', 0);
INSERT INTO `operation_log` VALUES (452, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/total-duration', '[null, null]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:50:21', '2026-02-09 12:50:21', 0);
INSERT INTO `operation_log` VALUES (453, 1, NULL, 3, '健康追踪', '健康追踪查询', 'POST', '/api/front/health/exercises/page', '[1, 10, null, null, null]', '192.168.2.11', 1, NULL, 11, '2026-02-09 12:50:21', '2026-02-09 12:50:21', 0);
INSERT INTO `operation_log` VALUES (454, 1, NULL, 6, '健康追踪', '健康追踪操作', 'GET', '/api/front/health/sleep/count', '[null, null]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:50:24', '2026-02-09 12:50:24', 0);
INSERT INTO `operation_log` VALUES (455, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/sleep/average-duration', '[null, null]', '192.168.2.11', 1, NULL, 1, '2026-02-09 12:50:24', '2026-02-09 12:50:24', 0);
INSERT INTO `operation_log` VALUES (456, 1, NULL, 3, '健康追踪', '健康追踪查询', 'POST', '/api/front/health/sleep/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 13, '2026-02-09 12:50:24', '2026-02-09 12:50:24', 0);
INSERT INTO `operation_log` VALUES (457, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories', '', '192.168.2.11', 1, NULL, 13, '2026-02-09 12:50:27', '2026-02-09 12:50:27', 0);
INSERT INTO `operation_log` VALUES (458, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[null, null]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:50:27', '2026-02-09 12:50:27', 0);
INSERT INTO `operation_log` VALUES (459, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-02-01, 2026-02-27]', '192.168.2.11', 1, NULL, 14, '2026-02-09 12:50:27', '2026-02-09 12:50:27', 0);
INSERT INTO `operation_log` VALUES (460, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:50:31', '2026-02-09 12:50:31', 0);
INSERT INTO `operation_log` VALUES (461, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:50:31', '2026-02-09 12:50:31', 0);
INSERT INTO `operation_log` VALUES (462, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '192.168.2.11', 1, NULL, 11, '2026-02-09 12:50:31', '2026-02-09 12:50:31', 0);
INSERT INTO `operation_log` VALUES (463, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 2]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:50:31', '2026-02-09 12:50:31', 0);
INSERT INTO `operation_log` VALUES (464, 1, NULL, 3, '财务管理', '财务管理查询', 'POST', '/api/front/finance/records/page', '[1, 10, FinanceRecordQueryDTO(accountId=null, categoryId=null, recordType=null, startDate=null, endDate=null)]', '192.168.2.11', 1, NULL, 16, '2026-02-09 12:50:31', '2026-02-09 12:50:31', 0);
INSERT INTO `operation_log` VALUES (465, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 2]', '192.168.2.11', 1, NULL, 7, '2026-02-09 12:50:31', '2026-02-09 12:50:31', 0);
INSERT INTO `operation_log` VALUES (466, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:50:45', '2026-02-09 12:50:45', 0);
INSERT INTO `operation_log` VALUES (467, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:50:50', '2026-02-09 12:50:50', 0);
INSERT INTO `operation_log` VALUES (468, 1, NULL, 6, '健康追踪', '健康追踪操作', 'GET', '/api/front/health/sleep/count', '[null, null]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:51:07', '2026-02-09 12:51:07', 0);
INSERT INTO `operation_log` VALUES (469, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/sleep/average-duration', '[null, null]', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:51:07', '2026-02-09 12:51:07', 0);
INSERT INTO `operation_log` VALUES (470, 1, NULL, 3, '健康追踪', '健康追踪查询', 'POST', '/api/front/health/sleep/page', '[1, 10, null, null]', '192.168.2.11', 1, NULL, 9, '2026-02-09 12:51:07', '2026-02-09 12:51:07', 0);
INSERT INTO `operation_log` VALUES (471, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercise-types', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:51:10', '2026-02-09 12:51:10', 0);
INSERT INTO `operation_log` VALUES (472, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/total-duration', '[null, null]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:51:10', '2026-02-09 12:51:10', 0);
INSERT INTO `operation_log` VALUES (473, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/total-calories', '[null, null]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:51:10', '2026-02-09 12:51:10', 0);
INSERT INTO `operation_log` VALUES (474, 1, NULL, 3, '健康追踪', '健康追踪查询', 'POST', '/api/front/health/exercises/page', '[1, 10, null, null, null]', '192.168.2.11', 1, NULL, 9, '2026-02-09 12:51:10', '2026-02-09 12:51:10', 0);
INSERT INTO `operation_log` VALUES (475, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercise-types', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:51:12', '2026-02-09 12:51:12', 0);
INSERT INTO `operation_log` VALUES (476, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/sleep/duration-by-date', '[2026-02-01, 2026-02-28]', '192.168.2.11', 1, NULL, 9, '2026-02-09 12:51:12', '2026-02-09 12:51:12', 0);
INSERT INTO `operation_log` VALUES (477, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/duration-by-date', '[2026-02-01, 2026-02-28]', '192.168.2.11', 1, NULL, 9, '2026-02-09 12:51:12', '2026-02-09 12:51:12', 0);
INSERT INTO `operation_log` VALUES (478, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/count-by-type', '[2026-02-01, 2026-02-28]', '192.168.2.11', 1, NULL, 11, '2026-02-09 12:51:12', '2026-02-09 12:51:12', 0);
INSERT INTO `operation_log` VALUES (479, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/reports/summary', '[2026-02-01, 2026-02-28]', '192.168.2.11', 1, NULL, 32, '2026-02-09 12:51:12', '2026-02-09 12:51:12', 0);
INSERT INTO `operation_log` VALUES (480, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:51:20', '2026-02-09 12:51:20', 0);
INSERT INTO `operation_log` VALUES (481, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:51:50', '2026-02-09 12:51:50', 0);
INSERT INTO `operation_log` VALUES (482, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:52:20', '2026-02-09 12:52:20', 0);
INSERT INTO `operation_log` VALUES (483, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:52:50', '2026-02-09 12:52:50', 0);
INSERT INTO `operation_log` VALUES (484, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:53:27', '2026-02-09 12:53:27', 0);
INSERT INTO `operation_log` VALUES (485, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:53:34', '2026-02-09 12:53:34', 0);
INSERT INTO `operation_log` VALUES (486, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 7, '2026-02-09 12:53:34', '2026-02-09 12:53:34', 0);
INSERT INTO `operation_log` VALUES (487, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.2.11', 1, NULL, 15, '2026-02-09 12:53:34', '2026-02-09 12:53:34', 0);
INSERT INTO `operation_log` VALUES (488, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 2]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:53:34', '2026-02-09 12:53:34', 0);
INSERT INTO `operation_log` VALUES (489, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:53:42', '2026-02-09 12:53:42', 0);
INSERT INTO `operation_log` VALUES (490, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:53:42', '2026-02-09 12:53:42', 0);
INSERT INTO `operation_log` VALUES (491, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:53:42', '2026-02-09 12:53:42', 0);
INSERT INTO `operation_log` VALUES (492, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 2]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:53:42', '2026-02-09 12:53:42', 0);
INSERT INTO `operation_log` VALUES (493, 1, NULL, 3, '财务管理', '财务管理查询', 'POST', '/api/front/finance/records/page', '[1, 10, FinanceRecordQueryDTO(accountId=null, categoryId=null, recordType=null, startDate=null, endDate=null)]', '192.168.2.11', 1, NULL, 9, '2026-02-09 12:53:42', '2026-02-09 12:53:42', 0);
INSERT INTO `operation_log` VALUES (494, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 2]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:53:42', '2026-02-09 12:53:42', 0);
INSERT INTO `operation_log` VALUES (495, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 1, '2026-02-09 12:53:50', '2026-02-09 12:53:50', 0);
INSERT INTO `operation_log` VALUES (496, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-08]', '192.168.2.11', 1, NULL, 7, '2026-02-09 12:54:11', '2026-02-09 12:54:11', 0);
INSERT INTO `operation_log` VALUES (497, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-04]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (498, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-01]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (499, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-03]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (500, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-02]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (501, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-06]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (502, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-05]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (503, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-07]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (504, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-10]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (505, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-09]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (506, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-12]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (507, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-08]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (508, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-11]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (509, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-13]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (510, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-18]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (511, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-14]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (512, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-17]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (513, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-15]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (514, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-16]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (515, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-19]', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (516, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-21]', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (517, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-20]', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (518, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-23]', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (519, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-22]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (520, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-24]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (521, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-25]', '192.168.2.11', 1, NULL, 1, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (522, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-29]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (523, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-26]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (524, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-27]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (525, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-28]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (526, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-30]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (527, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-31]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:54:12', '2026-02-09 12:54:12', 0);
INSERT INTO `operation_log` VALUES (528, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-27]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:54:19', '2026-02-09 12:54:19', 0);
INSERT INTO `operation_log` VALUES (529, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-27]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:19', '2026-02-09 12:54:19', 0);
INSERT INTO `operation_log` VALUES (530, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:54:20', '2026-02-09 12:54:20', 0);
INSERT INTO `operation_log` VALUES (531, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-01]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (532, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-04]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (533, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-02]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (534, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-03]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (535, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-05]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (536, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-06]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (537, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-07]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (538, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-09]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (539, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-08]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (540, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-10]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (541, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-11]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (542, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-12]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (543, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-13]', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (544, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-15]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (545, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-14]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (546, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-16]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (547, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-18]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (548, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-17]', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (549, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-19]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:31', '2026-02-09 12:54:31', 0);
INSERT INTO `operation_log` VALUES (550, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-20]', '192.168.2.11', 1, NULL, 1, '2026-02-09 12:54:32', '2026-02-09 12:54:32', 0);
INSERT INTO `operation_log` VALUES (551, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-22]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:32', '2026-02-09 12:54:32', 0);
INSERT INTO `operation_log` VALUES (552, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-21]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:32', '2026-02-09 12:54:32', 0);
INSERT INTO `operation_log` VALUES (553, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-24]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:32', '2026-02-09 12:54:32', 0);
INSERT INTO `operation_log` VALUES (554, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-25]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:32', '2026-02-09 12:54:32', 0);
INSERT INTO `operation_log` VALUES (555, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-23]', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:54:32', '2026-02-09 12:54:32', 0);
INSERT INTO `operation_log` VALUES (556, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-26]', '192.168.2.11', 1, NULL, 2, '2026-02-09 12:54:32', '2026-02-09 12:54:32', 0);
INSERT INTO `operation_log` VALUES (557, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-27]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:32', '2026-02-09 12:54:32', 0);
INSERT INTO `operation_log` VALUES (558, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-28]', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:54:32', '2026-02-09 12:54:32', 0);
INSERT INTO `operation_log` VALUES (559, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-29]', '192.168.2.11', 1, NULL, 1, '2026-02-09 12:54:32', '2026-02-09 12:54:32', 0);
INSERT INTO `operation_log` VALUES (560, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-31]', '192.168.2.11', 1, NULL, 1, '2026-02-09 12:54:32', '2026-02-09 12:54:32', 0);
INSERT INTO `operation_log` VALUES (561, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-30]', '192.168.2.11', 1, NULL, 1, '2026-02-09 12:54:32', '2026-02-09 12:54:32', 0);
INSERT INTO `operation_log` VALUES (562, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:54:50', '2026-02-09 12:54:50', 0);
INSERT INTO `operation_log` VALUES (563, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:55:20', '2026-02-09 12:55:20', 0);
INSERT INTO `operation_log` VALUES (564, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 12:55:50', '2026-02-09 12:55:50', 0);
INSERT INTO `operation_log` VALUES (565, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 12:56:51', '2026-02-09 12:56:51', 0);
INSERT INTO `operation_log` VALUES (566, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 12:57:52', '2026-02-09 12:57:52', 0);
INSERT INTO `operation_log` VALUES (567, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:58:53', '2026-02-09 12:58:53', 0);
INSERT INTO `operation_log` VALUES (568, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 12:59:54', '2026-02-09 12:59:54', 0);
INSERT INTO `operation_log` VALUES (569, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:34:11', '2026-02-09 13:34:11', 0);
INSERT INTO `operation_log` VALUES (570, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-04]', '192.168.2.11', 1, NULL, 26, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (571, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-03]', '192.168.2.11', 1, NULL, 26, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (572, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-06]', '192.168.2.11', 1, NULL, 26, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (573, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-05]', '192.168.2.11', 1, NULL, 26, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (574, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-02]', '192.168.2.11', 1, NULL, 26, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (575, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-01]', '192.168.2.11', 1, NULL, 26, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (576, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-11]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (577, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (578, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-12]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (579, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (580, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-10]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (581, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-07]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (582, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-17]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (583, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-14]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (584, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-15]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (585, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-16]', '192.168.2.11', 1, NULL, 11, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (586, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-13]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (587, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-18]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (588, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-19]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (589, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-20]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (590, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-21]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (591, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-22]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (592, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-23]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (593, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-24]', '192.168.2.11', 1, NULL, 18, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (594, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-26]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (595, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-27]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (596, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-25]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (597, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-28]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:34:59', '2026-02-09 13:34:59', 0);
INSERT INTO `operation_log` VALUES (598, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:35:01', '2026-02-09 13:35:01', 0);
INSERT INTO `operation_log` VALUES (599, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:35:01', '2026-02-09 13:35:01', 0);
INSERT INTO `operation_log` VALUES (600, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-04]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (601, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-01]', '192.168.2.11', 1, NULL, 9, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (602, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-02]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (603, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-05]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (604, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-03]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (605, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-06]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (606, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (607, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-07]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (608, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-12]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (609, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-11]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (610, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 9, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (611, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-10]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (612, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-13]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (613, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-16]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (614, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-14]', '192.168.2.11', 1, NULL, 10, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (615, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-15]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (616, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-18]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (617, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-17]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (618, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-19]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (619, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-20]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (620, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-22]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (621, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-21]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (622, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-24]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (623, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-23]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (624, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-25]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (625, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-26]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (626, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-27]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (627, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-28]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:35:04', '2026-02-09 13:35:04', 0);
INSERT INTO `operation_log` VALUES (628, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-01]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (629, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-05]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (630, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-02]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (631, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-03]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (632, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-04]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (633, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-06]', '192.168.2.11', 1, NULL, 9, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (634, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-11]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (635, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-07]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (636, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-09]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (637, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-12]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (638, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-10]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (639, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-08]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (640, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-14]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (641, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-13]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (642, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-17]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (643, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-15]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (644, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-16]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (645, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-18]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (646, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-23]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (647, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-20]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (648, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-19]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (649, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-22]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (650, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-21]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (651, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-24]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (652, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-26]', '192.168.2.11', 1, NULL, 9, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (653, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-25]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (654, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-28]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (655, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-27]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (656, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-30]', '192.168.2.11', 1, NULL, 9, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (657, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-29]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (658, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-31]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:35:06', '2026-02-09 13:35:06', 0);
INSERT INTO `operation_log` VALUES (659, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 11, '2026-02-09 13:35:17', '2026-02-09 13:35:17', 0);
INSERT INTO `operation_log` VALUES (660, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:35:47', '2026-02-09 13:35:47', 0);
INSERT INTO `operation_log` VALUES (661, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:36:17', '2026-02-09 13:36:17', 0);
INSERT INTO `operation_log` VALUES (662, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 97, '2026-02-09 13:36:38', '2026-02-09 13:36:38', 0);
INSERT INTO `operation_log` VALUES (663, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:36:47', '2026-02-09 13:36:47', 0);
INSERT INTO `operation_log` VALUES (664, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 15, '2026-02-09 13:36:50', '2026-02-09 13:36:50', 0);
INSERT INTO `operation_log` VALUES (665, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:37:17', '2026-02-09 13:37:17', 0);
INSERT INTO `operation_log` VALUES (666, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:37:47', '2026-02-09 13:37:47', 0);
INSERT INTO `operation_log` VALUES (667, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:38:17', '2026-02-09 13:38:17', 0);
INSERT INTO `operation_log` VALUES (668, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:39:18', '2026-02-09 13:39:18', 0);
INSERT INTO `operation_log` VALUES (669, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:40:18', '2026-02-09 13:40:18', 0);
INSERT INTO `operation_log` VALUES (670, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:02', '2026-02-09 13:46:02', 0);
INSERT INTO `operation_log` VALUES (671, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:03', '2026-02-09 13:46:03', 0);
INSERT INTO `operation_log` VALUES (672, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:46:03', '2026-02-09 13:46:03', 0);
INSERT INTO `operation_log` VALUES (673, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:46:43', '2026-02-09 13:46:43', 0);
INSERT INTO `operation_log` VALUES (674, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 13, '2026-02-09 13:46:43', '2026-02-09 13:46:43', 0);
INSERT INTO `operation_log` VALUES (675, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-03]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (676, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-02]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (677, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-04]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (678, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-01]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (679, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-06]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (680, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-05]', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (681, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-07]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (682, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-11]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (683, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-10]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (684, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (685, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (686, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-12]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (687, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-13]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (688, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-16]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (689, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-14]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (690, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-17]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (691, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-15]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (692, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-18]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (693, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-19]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (694, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-20]', '192.168.2.11', 1, NULL, 13, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (695, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-22]', '192.168.2.11', 1, NULL, 20, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (696, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-21]', '192.168.2.11', 1, NULL, 14, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (697, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-24]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (698, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-23]', '192.168.2.11', 1, NULL, 21, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (699, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-25]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (700, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-26]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (701, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-27]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (702, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-28]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:53', '2026-02-09 13:46:53', 0);
INSERT INTO `operation_log` VALUES (703, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-02]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (704, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-01]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (705, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-04]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (706, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-03]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (707, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-06]', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (708, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-05]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (709, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-07]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (710, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-09]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (711, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-11]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (712, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-08]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (713, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-12]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (714, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-10]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (715, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-13]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (716, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-14]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (717, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-15]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (718, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-16]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (719, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-17]', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (720, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-18]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:46:56', '2026-02-09 13:46:56', 0);
INSERT INTO `operation_log` VALUES (721, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-19]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:57', '2026-02-09 13:46:57', 0);
INSERT INTO `operation_log` VALUES (722, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-20]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:46:57', '2026-02-09 13:46:57', 0);
INSERT INTO `operation_log` VALUES (723, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-21]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:57', '2026-02-09 13:46:57', 0);
INSERT INTO `operation_log` VALUES (724, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-23]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:57', '2026-02-09 13:46:57', 0);
INSERT INTO `operation_log` VALUES (725, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-22]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:57', '2026-02-09 13:46:57', 0);
INSERT INTO `operation_log` VALUES (726, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-24]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:57', '2026-02-09 13:46:57', 0);
INSERT INTO `operation_log` VALUES (727, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-25]', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:46:57', '2026-02-09 13:46:57', 0);
INSERT INTO `operation_log` VALUES (728, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-26]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:57', '2026-02-09 13:46:57', 0);
INSERT INTO `operation_log` VALUES (729, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-29]', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:46:57', '2026-02-09 13:46:57', 0);
INSERT INTO `operation_log` VALUES (730, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-28]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:46:57', '2026-02-09 13:46:57', 0);
INSERT INTO `operation_log` VALUES (731, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-27]', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:46:57', '2026-02-09 13:46:57', 0);
INSERT INTO `operation_log` VALUES (732, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-31]', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:46:57', '2026-02-09 13:46:57', 0);
INSERT INTO `operation_log` VALUES (733, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-30]', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:46:57', '2026-02-09 13:46:57', 0);
INSERT INTO `operation_log` VALUES (734, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:47:13', '2026-02-09 13:47:13', 0);
INSERT INTO `operation_log` VALUES (735, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:47:42', '2026-02-09 13:47:42', 0);
INSERT INTO `operation_log` VALUES (736, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:47:43', '2026-02-09 13:47:43', 0);
INSERT INTO `operation_log` VALUES (737, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:47:55', '2026-02-09 13:47:55', 0);
INSERT INTO `operation_log` VALUES (738, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:48:11', '2026-02-09 13:48:11', 0);
INSERT INTO `operation_log` VALUES (739, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:48:13', '2026-02-09 13:48:13', 0);
INSERT INTO `operation_log` VALUES (740, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:48:43', '2026-02-09 13:48:43', 0);
INSERT INTO `operation_log` VALUES (741, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-04]', '192.168.2.11', 1, NULL, 26, '2026-02-09 13:48:58', '2026-02-09 13:48:58', 0);
INSERT INTO `operation_log` VALUES (742, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-05]', '192.168.2.11', 1, NULL, 26, '2026-02-09 13:48:58', '2026-02-09 13:48:58', 0);
INSERT INTO `operation_log` VALUES (743, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-06]', '192.168.2.11', 1, NULL, 25, '2026-02-09 13:48:58', '2026-02-09 13:48:58', 0);
INSERT INTO `operation_log` VALUES (744, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-03]', '192.168.2.11', 1, NULL, 25, '2026-02-09 13:48:58', '2026-02-09 13:48:58', 0);
INSERT INTO `operation_log` VALUES (745, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-02]', '192.168.2.11', 1, NULL, 26, '2026-02-09 13:48:58', '2026-02-09 13:48:58', 0);
INSERT INTO `operation_log` VALUES (746, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-01]', '192.168.2.11', 1, NULL, 26, '2026-02-09 13:48:58', '2026-02-09 13:48:58', 0);
INSERT INTO `operation_log` VALUES (747, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-07]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:48:58', '2026-02-09 13:48:58', 0);
INSERT INTO `operation_log` VALUES (748, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-12]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:48:58', '2026-02-09 13:48:58', 0);
INSERT INTO `operation_log` VALUES (749, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-11]', '192.168.2.11', 1, NULL, 9, '2026-02-09 13:48:58', '2026-02-09 13:48:58', 0);
INSERT INTO `operation_log` VALUES (750, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 9, '2026-02-09 13:48:58', '2026-02-09 13:48:58', 0);
INSERT INTO `operation_log` VALUES (751, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-10]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:48:58', '2026-02-09 13:48:58', 0);
INSERT INTO `operation_log` VALUES (752, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:48:58', '2026-02-09 13:48:58', 0);
INSERT INTO `operation_log` VALUES (753, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-17]', '192.168.2.11', 1, NULL, 10, '2026-02-09 13:48:58', '2026-02-09 13:48:58', 0);
INSERT INTO `operation_log` VALUES (754, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-14]', '192.168.2.11', 1, NULL, 11, '2026-02-09 13:48:58', '2026-02-09 13:48:58', 0);
INSERT INTO `operation_log` VALUES (755, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-13]', '192.168.2.11', 1, NULL, 13, '2026-02-09 13:48:58', '2026-02-09 13:48:58', 0);
INSERT INTO `operation_log` VALUES (756, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-16]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:48:58', '2026-02-09 13:48:58', 0);
INSERT INTO `operation_log` VALUES (757, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-18]', '192.168.2.11', 1, NULL, 11, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (758, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-15]', '192.168.2.11', 1, NULL, 10, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (759, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-19]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (760, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-20]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (761, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-22]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (762, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-25]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (763, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-23]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (764, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-21]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (765, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-24]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (766, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-26]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (767, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-27]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (768, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-28]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (769, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-05]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (770, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-02]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (771, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-01]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (772, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-03]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (773, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-06]', '192.168.2.11', 1, NULL, 10, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (774, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-04]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (775, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-07]', '192.168.2.11', 1, NULL, 14, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (776, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-11]', '192.168.2.11', 1, NULL, 11, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (777, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-08]', '192.168.2.11', 1, NULL, 14, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (778, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-09]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (779, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-10]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (780, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-12]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (781, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-13]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (782, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-14]', '192.168.2.11', 1, NULL, 10, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (783, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-15]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (784, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-18]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (785, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-16]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (786, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-17]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (787, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-19]', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (788, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-20]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (789, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-22]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (790, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-21]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (791, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-23]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (792, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-24]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (793, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-25]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (794, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-26]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (795, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-27]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (796, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-28]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (797, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-29]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (798, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-30]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (799, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-31]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:48:59', '2026-02-09 13:48:59', 0);
INSERT INTO `operation_log` VALUES (800, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-27]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:49:01', '2026-02-09 13:49:01', 0);
INSERT INTO `operation_log` VALUES (801, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-27]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:49:01', '2026-02-09 13:49:01', 0);
INSERT INTO `operation_log` VALUES (802, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:49:13', '2026-02-09 13:49:13', 0);
INSERT INTO `operation_log` VALUES (803, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-03]', '192.168.2.11', 1, NULL, 10, '2026-02-09 13:49:36', '2026-02-09 13:49:36', 0);
INSERT INTO `operation_log` VALUES (804, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-01]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:49:36', '2026-02-09 13:49:36', 0);
INSERT INTO `operation_log` VALUES (805, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-04]', '192.168.2.11', 1, NULL, 16, '2026-02-09 13:49:36', '2026-02-09 13:49:36', 0);
INSERT INTO `operation_log` VALUES (806, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-06]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:49:36', '2026-02-09 13:49:36', 0);
INSERT INTO `operation_log` VALUES (807, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-02]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:49:36', '2026-02-09 13:49:36', 0);
INSERT INTO `operation_log` VALUES (808, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-05]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:49:36', '2026-02-09 13:49:36', 0);
INSERT INTO `operation_log` VALUES (809, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-07]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (810, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-09]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (811, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-08]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (812, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-10]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (813, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-11]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (814, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-12]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (815, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-13]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (816, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-14]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (817, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-17]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (818, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-16]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (819, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-15]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (820, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-18]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (821, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-20]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (822, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-19]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (823, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-21]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (824, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-24]', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (825, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-22]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (826, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-23]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (827, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-25]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (828, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-26]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (829, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-29]', '192.168.2.11', 1, NULL, 11, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (830, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-28]', '192.168.2.11', 1, NULL, 9, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (831, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-30]', '192.168.2.11', 1, NULL, 10, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (832, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-27]', '192.168.2.11', 1, NULL, 11, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (833, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-31]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:49:37', '2026-02-09 13:49:37', 0);
INSERT INTO `operation_log` VALUES (834, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:49:43', '2026-02-09 13:49:43', 0);
INSERT INTO `operation_log` VALUES (835, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:50:13', '2026-02-09 13:50:13', 0);
INSERT INTO `operation_log` VALUES (836, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:50:43', '2026-02-09 13:50:43', 0);
INSERT INTO `operation_log` VALUES (837, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:51:13', '2026-02-09 13:51:13', 0);
INSERT INTO `operation_log` VALUES (838, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 115, '2026-02-09 13:51:33', '2026-02-09 13:51:33', 0);
INSERT INTO `operation_log` VALUES (839, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:52:14', '2026-02-09 13:52:14', 0);
INSERT INTO `operation_log` VALUES (840, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:52:45', '2026-02-09 13:52:45', 0);
INSERT INTO `operation_log` VALUES (841, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-04]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (842, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-03]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (843, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-05]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (844, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-02]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (845, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-01]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (846, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-06]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (847, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-07]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (848, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (849, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (850, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-10]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (851, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-11]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (852, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-12]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (853, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-13]', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (854, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-14]', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (855, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-18]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (856, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-17]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (857, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-15]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (858, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-16]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (859, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-19]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (860, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-20]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (861, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-21]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (862, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-22]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (863, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-24]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (864, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-23]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (865, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-26]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (866, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-25]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (867, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-27]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (868, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-28]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:52:46', '2026-02-09 13:52:46', 0);
INSERT INTO `operation_log` VALUES (869, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-05]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (870, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-03]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (871, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-04]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (872, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-01]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (873, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-06]', '192.168.2.11', 1, NULL, 10, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (874, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-02]', '192.168.2.11', 1, NULL, 9, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (875, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-10]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (876, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-11]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (877, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-09]', '192.168.2.11', 1, NULL, 10, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (878, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-08]', '192.168.2.11', 1, NULL, 9, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (879, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-07]', '192.168.2.11', 1, NULL, 10, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (880, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-12]', '192.168.2.11', 1, NULL, 9, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (881, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-13]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (882, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-15]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (883, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-16]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (884, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-18]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (885, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-14]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (886, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-17]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (887, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-19]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (888, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-20]', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (889, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-22]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (890, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-21]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (891, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-23]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (892, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-24]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (893, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-25]', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (894, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-26]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (895, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-29]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (896, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-30]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (897, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-28]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (898, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-27]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (899, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-31]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:52:48', '2026-02-09 13:52:48', 0);
INSERT INTO `operation_log` VALUES (900, 1, NULL, 4, '日程管理', '日程管理修改', 'PUT', '/api/front/schedule', '[UpDataScheduleDTO(id=4, title=日程和任务的区别是什么, content=我也不知道, scheduleDate=null, startTime=03:04, endTime=15:59:44, location=, reminder=0)]', '192.168.2.11', 0, '无权访问该日程', 10, '2026-02-09 13:52:50', '2026-02-09 13:52:50', 0);
INSERT INTO `operation_log` VALUES (901, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 16, '2026-02-09 13:53:14', '2026-02-09 13:53:14', 0);
INSERT INTO `operation_log` VALUES (902, 1, NULL, 4, '日程管理', '日程管理修改', 'PUT', '/api/front/schedule', '[UpDataScheduleDTO(id=4, title=日程和任务的区别是什么, content=我也不知道, scheduleDate=null, startTime=03:04, endTime=15:59:44, location=, reminder=0)]', '192.168.2.11', 0, '无权访问该日程', 9, '2026-02-09 13:53:14', '2026-02-09 13:53:14', 0);
INSERT INTO `operation_log` VALUES (903, 1, NULL, 4, '日程管理', '日程管理修改', 'PUT', '/api/front/schedule', '[UpDataScheduleDTO(id=4, title=日程和任务的区别是什么, content=我也不知道, scheduleDate=null, startTime=03:04, endTime=15:59:44, location=, reminder=0)]', '192.168.2.11', 0, '无权访问该日程', 7, '2026-02-09 13:53:15', '2026-02-09 13:53:15', 0);
INSERT INTO `operation_log` VALUES (904, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:53:43', '2026-02-09 13:53:43', 0);
INSERT INTO `operation_log` VALUES (905, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:53:46', '2026-02-09 13:53:46', 0);
INSERT INTO `operation_log` VALUES (906, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 176, '2026-02-09 13:53:52', '2026-02-09 13:53:52', 0);
INSERT INTO `operation_log` VALUES (907, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-06]', '192.168.2.11', 1, NULL, 21, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (908, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-05]', '192.168.2.11', 1, NULL, 21, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (909, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-03]', '192.168.2.11', 1, NULL, 17, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (910, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-02]', '192.168.2.11', 1, NULL, 20, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (911, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-04]', '192.168.2.11', 1, NULL, 21, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (912, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-01]', '192.168.2.11', 1, NULL, 24, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (913, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-07]', '192.168.2.11', 1, NULL, 14, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (914, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (915, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-10]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (916, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 10, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (917, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-11]', '192.168.2.11', 1, NULL, 11, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (918, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-12]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (919, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-13]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (920, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-14]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (921, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-18]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (922, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-17]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (923, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-15]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (924, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-16]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (925, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-19]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (926, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-20]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (927, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-21]', '192.168.2.11', 1, NULL, 9, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (928, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-23]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (929, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-22]', '192.168.2.11', 1, NULL, 9, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (930, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-24]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (931, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-25]', '192.168.2.11', 1, NULL, 11, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (932, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-26]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (933, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-27]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (934, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-28]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:53:53', '2026-02-09 13:53:53', 0);
INSERT INTO `operation_log` VALUES (935, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-03]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (936, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-04]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (937, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-02]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (938, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-05]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (939, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-01]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (940, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-06]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (941, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-07]', '192.168.2.11', 1, NULL, 14, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (942, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-08]', '192.168.2.11', 1, NULL, 16, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (943, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-10]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (944, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-11]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (945, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-09]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (946, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-12]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (947, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-13]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (948, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-14]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (949, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-16]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (950, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-18]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (951, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-15]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (952, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-17]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (953, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-20]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (954, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-19]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (955, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-21]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (956, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-22]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (957, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-23]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (958, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-24]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (959, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-25]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (960, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-26]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (961, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-27]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (962, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-29]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (963, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-28]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (964, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-30]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (965, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-31]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:53:54', '2026-02-09 13:53:54', 0);
INSERT INTO `operation_log` VALUES (966, 1, NULL, 4, '日程管理', '日程管理修改', 'PUT', '/api/front/schedule', '[UpDataScheduleDTO(id=4, title=日程和任务的区别是什么, content=我也不知道, scheduleDate=null, startTime=03:04, endTime=15:59:44, location=, reminder=0)]', '192.168.2.11', 0, '无权访问该日程', 5, '2026-02-09 13:53:56', '2026-02-09 13:53:56', 0);
INSERT INTO `operation_log` VALUES (967, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:54:13', '2026-02-09 13:54:13', 0);
INSERT INTO `operation_log` VALUES (968, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:54:16', '2026-02-09 13:54:16', 0);
INSERT INTO `operation_log` VALUES (969, 1, NULL, 3, '日程管理', '日程管理新增', 'POST', '/api/front/schedule', '[ScheduleDTO(id=null, title=测试拖拽日程, content=, startTime=2026-02-09T13:54:27, endTime=2026-02-14T13:54:29, location=, reminder=0)]', '192.168.2.11', 1, NULL, 38, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (970, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-02]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (971, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-01]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (972, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-05]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (973, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-03]', '192.168.2.11', 1, NULL, 9, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (974, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-04]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (975, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 24, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (976, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-06]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (977, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-08]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (978, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-10]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (979, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-09]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (980, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-11]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (981, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-07]', '192.168.2.11', 1, NULL, 10, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (982, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-12]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (983, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-13]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (984, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-15]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (985, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-14]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (986, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-16]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (987, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-17]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (988, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-18]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (989, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-19]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (990, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-20]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (991, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-22]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (992, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-23]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (993, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-24]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (994, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-21]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (995, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-25]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (996, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-26]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (997, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-27]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (998, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-28]', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (999, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-29]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (1000, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-30]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (1001, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-01-31]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:34', '2026-02-09 13:54:34', 0);
INSERT INTO `operation_log` VALUES (1002, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-04]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1003, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-01]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1004, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-03]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1005, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-02]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1006, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-05]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1007, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-06]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1008, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 14, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1009, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-07]', '192.168.2.11', 1, NULL, 15, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1010, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-12]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1011, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-10]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1012, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1013, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-11]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1014, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-13]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1015, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-14]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1016, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-16]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1017, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-15]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1018, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-17]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1019, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-18]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1020, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-19]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1021, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-20]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1022, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-21]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1023, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-23]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1024, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-24]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1025, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-22]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1026, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-25]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1027, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-26]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1028, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-28]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1029, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-27]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:54:37', '2026-02-09 13:54:37', 0);
INSERT INTO `operation_log` VALUES (1030, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-06]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1031, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-03]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1032, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-02]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1033, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-04]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1034, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-01]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1035, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-05]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1036, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-07]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1037, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1038, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-11]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1039, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1040, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-12]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1041, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-10]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1042, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-13]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1043, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-14]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1044, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-16]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1045, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-15]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1046, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-17]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1047, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-18]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1048, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-19]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1049, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-22]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1050, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-21]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1051, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-20]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1052, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-23]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1053, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-24]', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1054, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-25]', '192.168.2.11', 1, NULL, 1, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1055, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-26]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1056, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-27]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1057, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-28]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:54:38', '2026-02-09 13:54:38', 0);
INSERT INTO `operation_log` VALUES (1058, 1, NULL, 4, '日程管理', '日程管理修改', 'PUT', '/api/front/schedule', '[UpDataScheduleDTO(id=5, title=测试拖拽日程, content=, scheduleDate=null, startTime=13:54, endTime=13:54:02, location=, reminder=0)]', '192.168.2.11', 0, '无权访问该日程', 5, '2026-02-09 13:54:42', '2026-02-09 13:54:42', 0);
INSERT INTO `operation_log` VALUES (1059, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:54:43', '2026-02-09 13:54:43', 0);
INSERT INTO `operation_log` VALUES (1060, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:54:46', '2026-02-09 13:54:46', 0);
INSERT INTO `operation_log` VALUES (1061, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:55:14', '2026-02-09 13:55:14', 0);
INSERT INTO `operation_log` VALUES (1062, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:55:16', '2026-02-09 13:55:16', 0);
INSERT INTO `operation_log` VALUES (1063, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 14005, '2026-02-09 13:56:08', '2026-02-09 13:56:08', 0);
INSERT INTO `operation_log` VALUES (1064, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 14006, '2026-02-09 13:56:08', '2026-02-09 13:56:08', 0);
INSERT INTO `operation_log` VALUES (1065, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:56:15', '2026-02-09 13:56:15', 0);
INSERT INTO `operation_log` VALUES (1066, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:58:33', '2026-02-09 13:58:33', 0);
INSERT INTO `operation_log` VALUES (1067, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:58:33', '2026-02-09 13:58:33', 0);
INSERT INTO `operation_log` VALUES (1068, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:58:33', '2026-02-09 13:58:33', 0);
INSERT INTO `operation_log` VALUES (1069, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:58:33', '2026-02-09 13:58:33', 0);
INSERT INTO `operation_log` VALUES (1070, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:58:33', '2026-02-09 13:58:33', 0);
INSERT INTO `operation_log` VALUES (1071, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-09 13:58:33', '2026-02-09 13:58:33', 0);
INSERT INTO `operation_log` VALUES (1072, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:58:33', '2026-02-09 13:58:33', 0);
INSERT INTO `operation_log` VALUES (1073, 1, NULL, 4, '日程管理', '日程管理修改', 'PUT', '/api/front/schedule', '[UpDataScheduleDTO(id=4, title=日程和任务的区别是什么, content=我也不知道, scheduleDate=null, startTime=03:04, endTime=15:59:44, location=, reminder=0)]', '192.168.2.11', 0, '无权访问该日程', 178031, '2026-02-09 13:58:33', '2026-02-09 13:58:33', 0);
INSERT INTO `operation_log` VALUES (1074, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 10, '2026-02-09 13:58:44', '2026-02-09 13:58:44', 0);
INSERT INTO `operation_log` VALUES (1075, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:58:59', '2026-02-09 13:58:59', 0);
INSERT INTO `operation_log` VALUES (1076, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:59:30', '2026-02-09 13:59:30', 0);
INSERT INTO `operation_log` VALUES (1077, 1, NULL, 4, '日程管理', '日程管理修改', 'PUT', '/api/front/schedule', '[UpDataScheduleDTO(id=4, title=日程和任务的区别是什么, content=我也不知道, scheduleDate=null, startTime=03:04, endTime=15:59:44, location=, reminder=0)]', '192.168.2.11', 1, NULL, 28880, '2026-02-09 13:59:30', '2026-02-09 13:59:30', 0);
INSERT INTO `operation_log` VALUES (1078, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:59:43', '2026-02-09 13:59:43', 0);
INSERT INTO `operation_log` VALUES (1079, 1, NULL, 4, '日程管理', '日程管理修改', 'PUT', '/api/front/schedule', '[UpDataScheduleDTO(id=5, title=测试拖拽日程, content=, scheduleDate=null, startTime=13:54, endTime=13:54:02, location=, reminder=0)]', '192.168.2.11', 1, NULL, 15, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1080, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-01]', '192.168.2.11', 1, NULL, 17, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1081, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-02]', '192.168.2.11', 1, NULL, 18, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1082, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-04]', '192.168.2.11', 1, NULL, 18, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1083, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-03]', '192.168.2.11', 1, NULL, 19, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1084, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-05]', '192.168.2.11', 1, NULL, 17, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1085, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-06]', '192.168.2.11', 1, NULL, 22, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1086, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-10]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1087, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-11]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1088, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1089, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-07]', '192.168.2.11', 1, NULL, 10, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1090, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-12]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1091, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 11, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1092, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-13]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1093, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-17]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1094, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-15]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1095, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-14]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1096, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-16]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1097, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-18]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1098, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-19]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1099, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-23]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1100, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-21]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1101, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-20]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1102, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-22]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1103, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-24]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1104, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-25]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1105, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-27]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1106, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-26]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1107, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-28]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:59:46', '2026-02-09 13:59:46', 0);
INSERT INTO `operation_log` VALUES (1108, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:59:49', '2026-02-09 13:59:49', 0);
INSERT INTO `operation_log` VALUES (1109, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 155, '2026-02-09 13:59:49', '2026-02-09 13:59:49', 0);
INSERT INTO `operation_log` VALUES (1110, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-04]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1111, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-01]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1112, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-02]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1113, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-03]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1114, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-06]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1115, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-05]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1116, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-07]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1117, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1118, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-10]', '192.168.2.11', 1, NULL, 10, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1119, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-11]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1120, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-12]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1121, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1122, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-18]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1123, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-15]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1124, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-16]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1125, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-17]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1126, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-13]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1127, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-14]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1128, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-20]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1129, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-19]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1130, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-24]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1131, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-21]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1132, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-23]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1133, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-22]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1134, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-26]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1135, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-25]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1136, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-28]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1137, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-27]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:50', '2026-02-09 13:59:50', 0);
INSERT INTO `operation_log` VALUES (1138, 1, NULL, 4, '日程管理', '日程管理修改', 'PUT', '/api/front/schedule', '[UpDataScheduleDTO(id=5, title=测试拖拽日程, content=, scheduleDate=null, startTime=13:54, endTime=13:54:02, location=, reminder=0)]', '192.168.2.11', 1, NULL, 14, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1139, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-04]', '192.168.2.11', 1, NULL, 7, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1140, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-02]', '192.168.2.11', 1, NULL, 9, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1141, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-06]', '192.168.2.11', 1, NULL, 9, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1142, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-01]', '192.168.2.11', 1, NULL, 8, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1143, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-03]', '192.168.2.11', 1, NULL, 9, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1144, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-05]', '192.168.2.11', 1, NULL, 10, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1145, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-07]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1146, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 6, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1147, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-10]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1148, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-12]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1149, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-11]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1150, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1151, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-14]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1152, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-13]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1153, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-15]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1154, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-17]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1155, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-16]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1156, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-18]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1157, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-19]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1158, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-20]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1159, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-22]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1160, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-24]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1161, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-23]', '192.168.2.11', 1, NULL, 4, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1162, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-21]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1163, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-25]', '192.168.2.11', 1, NULL, 5, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1164, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-26]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:59:52', '2026-02-09 13:59:52', 0);
INSERT INTO `operation_log` VALUES (1165, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-27]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:59:53', '2026-02-09 13:59:53', 0);
INSERT INTO `operation_log` VALUES (1166, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-28]', '192.168.2.11', 1, NULL, 3, '2026-02-09 13:59:53', '2026-02-09 13:59:53', 0);
INSERT INTO `operation_log` VALUES (1167, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-04]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1168, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-02]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1169, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-03]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1170, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-01]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1171, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-06]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1172, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-05]', '192.168.2.11', 1, NULL, 6, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1173, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-07]', '192.168.2.11', 1, NULL, 9, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1174, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-10]', '192.168.2.11', 1, NULL, 8, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1175, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-12]', '192.168.2.11', 1, NULL, 8, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1176, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 8, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1177, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-11]', '192.168.2.11', 1, NULL, 8, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1178, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 7, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1179, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-13]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1180, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-17]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1181, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-15]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1182, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-14]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1183, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-16]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1184, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-18]', '192.168.2.11', 1, NULL, 5, '2026-02-09 14:00:13', '2026-02-09 14:00:13', 0);
INSERT INTO `operation_log` VALUES (1185, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-19]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:00:14', '2026-02-09 14:00:14', 0);
INSERT INTO `operation_log` VALUES (1186, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-20]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:00:14', '2026-02-09 14:00:14', 0);
INSERT INTO `operation_log` VALUES (1187, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-24]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:00:14', '2026-02-09 14:00:14', 0);
INSERT INTO `operation_log` VALUES (1188, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-22]', '192.168.2.11', 1, NULL, 5, '2026-02-09 14:00:14', '2026-02-09 14:00:14', 0);
INSERT INTO `operation_log` VALUES (1189, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-23]', '192.168.2.11', 1, NULL, 5, '2026-02-09 14:00:14', '2026-02-09 14:00:14', 0);
INSERT INTO `operation_log` VALUES (1190, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-21]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:00:14', '2026-02-09 14:00:14', 0);
INSERT INTO `operation_log` VALUES (1191, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-25]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:00:14', '2026-02-09 14:00:14', 0);
INSERT INTO `operation_log` VALUES (1192, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-26]', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:00:14', '2026-02-09 14:00:14', 0);
INSERT INTO `operation_log` VALUES (1193, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-28]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:00:14', '2026-02-09 14:00:14', 0);
INSERT INTO `operation_log` VALUES (1194, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-27]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:00:14', '2026-02-09 14:00:14', 0);
INSERT INTO `operation_log` VALUES (1195, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:00:19', '2026-02-09 14:00:19', 0);
INSERT INTO `operation_log` VALUES (1196, 1, NULL, 4, '日程管理', '日程管理修改', 'PUT', '/api/front/schedule', '[UpDataScheduleDTO(id=5, title=测试拖拽日程, content=, scheduleDate=null, startTime=13:54, endTime=13:54:02, location=, reminder=0)]', '192.168.2.11', 1, NULL, 13, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1197, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-02]', '192.168.2.11', 1, NULL, 5, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1198, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-04]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1199, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-03]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1200, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-01]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1201, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-05]', '192.168.2.11', 1, NULL, 7, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1202, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-06]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1203, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 7, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1204, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-07]', '192.168.2.11', 1, NULL, 5, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1205, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-10]', '192.168.2.11', 1, NULL, 10, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1206, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 8, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1207, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-12]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1208, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-11]', '192.168.2.11', 1, NULL, 5, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1209, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-13]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1210, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-14]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1211, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-15]', '192.168.2.11', 1, NULL, 7, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1212, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-16]', '192.168.2.11', 1, NULL, 5, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1213, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-17]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1214, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-18]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1215, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-19]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1216, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-20]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1217, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-22]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1218, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-24]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1219, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-21]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1220, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-23]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1221, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-25]', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1222, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-28]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1223, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-26]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1224, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-27]', '192.168.2.11', 1, NULL, 0, '2026-02-09 14:00:25', '2026-02-09 14:00:25', 0);
INSERT INTO `operation_log` VALUES (1225, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:00:49', '2026-02-09 14:00:49', 0);
INSERT INTO `operation_log` VALUES (1226, 1, NULL, 4, '日程管理', '日程管理修改', 'PUT', '/api/front/schedule', '[UpDataScheduleDTO(id=5, title=测试拖拽日程, content=, scheduleDate=null, startTime=13:54, endTime=13:54:02, location=, reminder=0)]', '192.168.2.11', 1, NULL, 11, '2026-02-09 14:01:05', '2026-02-09 14:01:05', 0);
INSERT INTO `operation_log` VALUES (1227, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-05]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:01:05', '2026-02-09 14:01:05', 0);
INSERT INTO `operation_log` VALUES (1228, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-03]', '192.168.2.11', 1, NULL, 5, '2026-02-09 14:01:05', '2026-02-09 14:01:05', 0);
INSERT INTO `operation_log` VALUES (1229, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-01]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:01:05', '2026-02-09 14:01:05', 0);
INSERT INTO `operation_log` VALUES (1230, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-04]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:01:05', '2026-02-09 14:01:05', 0);
INSERT INTO `operation_log` VALUES (1231, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-06]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:01:05', '2026-02-09 14:01:05', 0);
INSERT INTO `operation_log` VALUES (1232, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-02]', '192.168.2.11', 1, NULL, 5, '2026-02-09 14:01:05', '2026-02-09 14:01:05', 0);
INSERT INTO `operation_log` VALUES (1233, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-07]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:01:05', '2026-02-09 14:01:05', 0);
INSERT INTO `operation_log` VALUES (1234, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:01:05', '2026-02-09 14:01:05', 0);
INSERT INTO `operation_log` VALUES (1235, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-10]', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:01:05', '2026-02-09 14:01:05', 0);
INSERT INTO `operation_log` VALUES (1236, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-11]', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:01:05', '2026-02-09 14:01:05', 0);
INSERT INTO `operation_log` VALUES (1237, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:01:05', '2026-02-09 14:01:05', 0);
INSERT INTO `operation_log` VALUES (1238, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-12]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:01:05', '2026-02-09 14:01:05', 0);
INSERT INTO `operation_log` VALUES (1239, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-13]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:01:05', '2026-02-09 14:01:05', 0);
INSERT INTO `operation_log` VALUES (1240, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-14]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:01:05', '2026-02-09 14:01:05', 0);
INSERT INTO `operation_log` VALUES (1241, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-15]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:01:06', '2026-02-09 14:01:06', 0);
INSERT INTO `operation_log` VALUES (1242, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-16]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:01:06', '2026-02-09 14:01:06', 0);
INSERT INTO `operation_log` VALUES (1243, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-18]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:01:06', '2026-02-09 14:01:06', 0);
INSERT INTO `operation_log` VALUES (1244, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-17]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:01:06', '2026-02-09 14:01:06', 0);
INSERT INTO `operation_log` VALUES (1245, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-19]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:01:06', '2026-02-09 14:01:06', 0);
INSERT INTO `operation_log` VALUES (1246, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-20]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:01:06', '2026-02-09 14:01:06', 0);
INSERT INTO `operation_log` VALUES (1247, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-24]', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:01:06', '2026-02-09 14:01:06', 0);
INSERT INTO `operation_log` VALUES (1248, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-22]', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:01:06', '2026-02-09 14:01:06', 0);
INSERT INTO `operation_log` VALUES (1249, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-21]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:01:06', '2026-02-09 14:01:06', 0);
INSERT INTO `operation_log` VALUES (1250, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-23]', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:01:06', '2026-02-09 14:01:06', 0);
INSERT INTO `operation_log` VALUES (1251, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-25]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:01:06', '2026-02-09 14:01:06', 0);
INSERT INTO `operation_log` VALUES (1252, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-26]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:01:06', '2026-02-09 14:01:06', 0);
INSERT INTO `operation_log` VALUES (1253, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-28]', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:01:06', '2026-02-09 14:01:06', 0);
INSERT INTO `operation_log` VALUES (1254, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-27]', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:01:06', '2026-02-09 14:01:06', 0);
INSERT INTO `operation_log` VALUES (1255, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:01:19', '2026-02-09 14:01:19', 0);
INSERT INTO `operation_log` VALUES (1256, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:01:49', '2026-02-09 14:01:49', 0);
INSERT INTO `operation_log` VALUES (1257, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:02:19', '2026-02-09 14:02:19', 0);
INSERT INTO `operation_log` VALUES (1258, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:02:49', '2026-02-09 14:02:49', 0);
INSERT INTO `operation_log` VALUES (1259, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 18, '2026-02-09 14:03:15', '2026-02-09 14:03:15', 0);
INSERT INTO `operation_log` VALUES (1260, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 24, '2026-02-09 14:03:18', '2026-02-09 14:03:18', 0);
INSERT INTO `operation_log` VALUES (1261, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 14:03:19', '2026-02-09 14:03:19', 0);
INSERT INTO `operation_log` VALUES (1262, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 19, '2026-02-09 14:03:21', '2026-02-09 14:03:21', 0);
INSERT INTO `operation_log` VALUES (1263, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 12, '2026-02-09 14:03:36', '2026-02-09 14:03:36', 0);
INSERT INTO `operation_log` VALUES (1264, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 12, '2026-02-09 14:03:40', '2026-02-09 14:03:40', 0);
INSERT INTO `operation_log` VALUES (1265, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 23, '2026-02-09 14:03:43', '2026-02-09 14:03:43', 0);
INSERT INTO `operation_log` VALUES (1266, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 14:04:18', '2026-02-09 14:04:18', 0);
INSERT INTO `operation_log` VALUES (1267, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 14:05:03', '2026-02-09 14:05:03', 0);
INSERT INTO `operation_log` VALUES (1268, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-01]', '192.168.2.11', 1, NULL, 7, '2026-02-09 14:05:05', '2026-02-09 14:05:05', 0);
INSERT INTO `operation_log` VALUES (1269, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-05]', '192.168.2.11', 1, NULL, 6, '2026-02-09 14:05:05', '2026-02-09 14:05:05', 0);
INSERT INTO `operation_log` VALUES (1270, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-04]', '192.168.2.11', 1, NULL, 8, '2026-02-09 14:05:05', '2026-02-09 14:05:05', 0);
INSERT INTO `operation_log` VALUES (1271, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-02]', '192.168.2.11', 1, NULL, 9, '2026-02-09 14:05:05', '2026-02-09 14:05:05', 0);
INSERT INTO `operation_log` VALUES (1272, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-06]', '192.168.2.11', 1, NULL, 6, '2026-02-09 14:05:05', '2026-02-09 14:05:05', 0);
INSERT INTO `operation_log` VALUES (1273, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-03]', '192.168.2.11', 1, NULL, 15, '2026-02-09 14:05:05', '2026-02-09 14:05:05', 0);
INSERT INTO `operation_log` VALUES (1274, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-07]', '192.168.2.11', 1, NULL, 7, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1275, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-11]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1276, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1277, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-10]', '192.168.2.11', 1, NULL, 6, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1278, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1279, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-12]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1280, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-13]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1281, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-16]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1282, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-17]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1283, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-15]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1284, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-14]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1285, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-18]', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1286, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-19]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1287, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-20]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1288, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-21]', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1289, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-22]', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1290, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-24]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1291, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-23]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1292, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-25]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1293, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-26]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1294, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-28]', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1295, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-27]', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:05:06', '2026-02-09 14:05:06', 0);
INSERT INTO `operation_log` VALUES (1296, 1, NULL, 4, '日程管理', '日程管理修改', 'PUT', '/api/front/schedule', '[UpDataScheduleDTO(id=5, title=测试拖拽日程, content=, scheduleDate=2026-02-10, startTime=13:54, endTime=13:54:02, location=, reminder=0)]', '192.168.2.11', 1, NULL, 10, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1297, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-01]', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1298, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-03]', '192.168.2.11', 1, NULL, 0, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1299, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-02]', '192.168.2.11', 1, NULL, 0, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1300, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-04]', '192.168.2.11', 1, NULL, 0, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1301, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-05]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1302, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-06]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1303, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-12]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1304, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-09]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1305, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-07]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1306, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-08]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1307, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-11]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1308, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-10]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1309, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-18]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1310, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-14]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1311, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-15]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1312, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-16]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1313, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-17]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1314, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-13]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:07', '2026-02-09 14:05:07', 0);
INSERT INTO `operation_log` VALUES (1315, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-20]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:08', '2026-02-09 14:05:08', 0);
INSERT INTO `operation_log` VALUES (1316, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-19]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:08', '2026-02-09 14:05:08', 0);
INSERT INTO `operation_log` VALUES (1317, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-22]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:05:08', '2026-02-09 14:05:08', 0);
INSERT INTO `operation_log` VALUES (1318, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-24]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:05:08', '2026-02-09 14:05:08', 0);
INSERT INTO `operation_log` VALUES (1319, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-23]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:05:08', '2026-02-09 14:05:08', 0);
INSERT INTO `operation_log` VALUES (1320, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-21]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:05:08', '2026-02-09 14:05:08', 0);
INSERT INTO `operation_log` VALUES (1321, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-25]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:05:08', '2026-02-09 14:05:08', 0);
INSERT INTO `operation_log` VALUES (1322, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-26]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:05:08', '2026-02-09 14:05:08', 0);
INSERT INTO `operation_log` VALUES (1323, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-27]', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:08', '2026-02-09 14:05:08', 0);
INSERT INTO `operation_log` VALUES (1324, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-02-28]', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:05:08', '2026-02-09 14:05:08', 0);
INSERT INTO `operation_log` VALUES (1325, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:05:19', '2026-02-09 14:05:19', 0);
INSERT INTO `operation_log` VALUES (1326, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 14:05:49', '2026-02-09 14:05:49', 0);
INSERT INTO `operation_log` VALUES (1327, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:06:50', '2026-02-09 14:06:50', 0);
INSERT INTO `operation_log` VALUES (1328, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 13, '2026-02-09 14:07:34', '2026-02-09 14:07:34', 0);
INSERT INTO `operation_log` VALUES (1329, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 22, '2026-02-09 14:07:36', '2026-02-09 14:07:36', 0);
INSERT INTO `operation_log` VALUES (1330, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 22, '2026-02-09 14:07:48', '2026-02-09 14:07:48', 0);
INSERT INTO `operation_log` VALUES (1331, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:07:51', '2026-02-09 14:07:51', 0);
INSERT INTO `operation_log` VALUES (1332, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 19, '2026-02-09 14:08:04', '2026-02-09 14:08:04', 0);
INSERT INTO `operation_log` VALUES (1333, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:08:52', '2026-02-09 14:08:52', 0);
INSERT INTO `operation_log` VALUES (1334, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:09:53', '2026-02-09 14:09:53', 0);
INSERT INTO `operation_log` VALUES (1335, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:10:54', '2026-02-09 14:10:54', 0);
INSERT INTO `operation_log` VALUES (1336, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:12:38', '2026-02-09 14:12:38', 0);
INSERT INTO `operation_log` VALUES (1337, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:12:39', '2026-02-09 14:12:39', 0);
INSERT INTO `operation_log` VALUES (1338, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 16, '2026-02-09 14:12:39', '2026-02-09 14:12:39', 0);
INSERT INTO `operation_log` VALUES (1339, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-02-09 14:18:12', '2026-02-09 14:18:12', 0);
INSERT INTO `operation_log` VALUES (1340, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-02-09 14:19:12', '2026-02-09 14:19:12', 0);
INSERT INTO `operation_log` VALUES (1341, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:20:13', '2026-02-09 14:20:13', 0);
INSERT INTO `operation_log` VALUES (1342, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:21:14', '2026-02-09 14:21:14', 0);
INSERT INTO `operation_log` VALUES (1343, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 14:22:05', '2026-02-09 14:22:05', 0);
INSERT INTO `operation_log` VALUES (1344, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/range', '[2026-02-01, 2026-02-28]', '192.168.2.11', 1, NULL, 14, '2026-02-09 14:22:07', '2026-02-09 14:22:07', 0);
INSERT INTO `operation_log` VALUES (1345, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 14:22:09', '2026-02-09 14:22:09', 0);
INSERT INTO `operation_log` VALUES (1346, 1, NULL, 4, '日程管理', '日程管理修改', 'PUT', '/api/front/schedule', '[UpDataScheduleDTO(id=5, title=测试拖拽日程, content=, scheduleDate=2026-02-10, startTime=13:54, endTime=13:54:02, location=, reminder=0)]', '192.168.2.11', 1, NULL, 25, '2026-02-09 14:22:13', '2026-02-09 14:22:13', 0);
INSERT INTO `operation_log` VALUES (1347, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/range', '[2026-02-01, 2026-02-28]', '192.168.2.11', 1, NULL, 5, '2026-02-09 14:22:13', '2026-02-09 14:22:13', 0);
INSERT INTO `operation_log` VALUES (1348, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 14:22:39', '2026-02-09 14:22:39', 0);
INSERT INTO `operation_log` VALUES (1349, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:23:09', '2026-02-09 14:23:09', 0);
INSERT INTO `operation_log` VALUES (1350, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:23:39', '2026-02-09 14:23:39', 0);
INSERT INTO `operation_log` VALUES (1351, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 14:24:09', '2026-02-09 14:24:09', 0);
INSERT INTO `operation_log` VALUES (1352, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 14:24:39', '2026-02-09 14:24:39', 0);
INSERT INTO `operation_log` VALUES (1353, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-02-09 14:25:09', '2026-02-09 14:25:09', 0);
INSERT INTO `operation_log` VALUES (1354, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:25:39', '2026-02-09 14:25:39', 0);
INSERT INTO `operation_log` VALUES (1355, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-02-09 14:26:09', '2026-02-09 14:26:09', 0);
INSERT INTO `operation_log` VALUES (1356, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:26:39', '2026-02-09 14:26:39', 0);
INSERT INTO `operation_log` VALUES (1357, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:27:09', '2026-02-09 14:27:09', 0);
INSERT INTO `operation_log` VALUES (1358, 1, NULL, 4, '日程管理', '日程管理修改', 'PUT', '/api/front/schedule', '[UpDataScheduleDTO(id=5, title=测试拖拽日程, content=, scheduleDate=2026-02-11, startTime=13:54, endTime=13:54:02, location=, reminder=0)]', '192.168.2.11', 1, NULL, 28, '2026-02-09 14:27:24', '2026-02-09 14:27:24', 0);
INSERT INTO `operation_log` VALUES (1359, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/range', '[2026-02-01, 2026-02-28]', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:27:25', '2026-02-09 14:27:25', 0);
INSERT INTO `operation_log` VALUES (1360, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-02-09 14:27:39', '2026-02-09 14:27:39', 0);
INSERT INTO `operation_log` VALUES (1361, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:28:09', '2026-02-09 14:28:09', 0);
INSERT INTO `operation_log` VALUES (1362, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 1, '2026-02-09 14:28:39', '2026-02-09 14:28:39', 0);
INSERT INTO `operation_log` VALUES (1363, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-02-09 14:29:18', '2026-02-09 14:29:18', 0);
INSERT INTO `operation_log` VALUES (1364, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-02-09 14:30:18', '2026-02-09 14:30:18', 0);
INSERT INTO `operation_log` VALUES (1365, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-02-09 14:31:18', '2026-02-09 14:31:18', 0);
INSERT INTO `operation_log` VALUES (1366, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 23, '2026-03-02 10:33:14', '2026-03-02 10:33:14', 0);
INSERT INTO `operation_log` VALUES (1367, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-02]', '192.168.10.11', 1, NULL, 21, '2026-03-02 10:33:17', '2026-03-02 10:33:17', 0);
INSERT INTO `operation_log` VALUES (1368, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.11', 1, NULL, 28, '2026-03-02 10:33:17', '2026-03-02 10:33:17', 0);
INSERT INTO `operation_log` VALUES (1369, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.10.11', 1, NULL, 86, '2026-03-02 10:33:18', '2026-03-02 10:33:18', 0);
INSERT INTO `operation_log` VALUES (1370, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '192.168.10.11', 1, NULL, 32, '2026-03-02 10:33:18', '2026-03-02 10:33:18', 0);
INSERT INTO `operation_log` VALUES (1371, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '192.168.10.11', 1, NULL, 22, '2026-03-02 10:33:18', '2026-03-02 10:33:18', 0);
INSERT INTO `operation_log` VALUES (1372, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.11', 1, NULL, 36, '2026-03-02 10:33:18', '2026-03-02 10:33:18', 0);
INSERT INTO `operation_log` VALUES (1373, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.11', 1, NULL, 36, '2026-03-02 10:33:18', '2026-03-02 10:33:18', 0);
INSERT INTO `operation_log` VALUES (1374, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.11', 1, NULL, 178, '2026-03-02 10:33:20', '2026-03-02 10:33:20', 0);
INSERT INTO `operation_log` VALUES (1375, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 10:33:20', '2026-03-02 10:33:20', 0);
INSERT INTO `operation_log` VALUES (1376, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/sleep/duration-by-date', '[2026-03-01, 2026-03-31]', '192.168.10.11', 1, NULL, 18, '2026-03-02 10:33:25', '2026-03-02 10:33:25', 0);
INSERT INTO `operation_log` VALUES (1377, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercise-types', '', '192.168.10.11', 1, NULL, 13, '2026-03-02 10:33:25', '2026-03-02 10:33:25', 0);
INSERT INTO `operation_log` VALUES (1378, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/duration-by-date', '[2026-03-01, 2026-03-31]', '192.168.10.11', 1, NULL, 16, '2026-03-02 10:33:25', '2026-03-02 10:33:25', 0);
INSERT INTO `operation_log` VALUES (1379, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/count-by-type', '[2026-03-01, 2026-03-31]', '192.168.10.11', 1, NULL, 10, '2026-03-02 10:33:25', '2026-03-02 10:33:25', 0);
INSERT INTO `operation_log` VALUES (1380, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/reports/summary', '[2026-03-01, 2026-03-31]', '192.168.10.11', 1, NULL, 28, '2026-03-02 10:33:25', '2026-03-02 10:33:25', 0);
INSERT INTO `operation_log` VALUES (1381, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 3, '2026-03-02 10:33:30', '2026-03-02 10:33:30', 0);
INSERT INTO `operation_log` VALUES (1382, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercise-types', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 10:33:30', '2026-03-02 10:33:30', 0);
INSERT INTO `operation_log` VALUES (1383, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/duration-by-date', '[2026-03-01, 2026-03-31]', '192.168.10.11', 1, NULL, 3, '2026-03-02 10:33:30', '2026-03-02 10:33:30', 0);
INSERT INTO `operation_log` VALUES (1384, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/sleep/duration-by-date', '[2026-03-01, 2026-03-31]', '192.168.10.11', 1, NULL, 2, '2026-03-02 10:33:30', '2026-03-02 10:33:30', 0);
INSERT INTO `operation_log` VALUES (1385, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/count-by-type', '[2026-03-01, 2026-03-31]', '192.168.10.11', 1, NULL, 3, '2026-03-02 10:33:30', '2026-03-02 10:33:30', 0);
INSERT INTO `operation_log` VALUES (1386, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/reports/summary', '[2026-03-01, 2026-03-31]', '192.168.10.11', 1, NULL, 13, '2026-03-02 10:33:30', '2026-03-02 10:33:30', 0);
INSERT INTO `operation_log` VALUES (1387, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 6, '2026-03-02 10:34:00', '2026-03-02 10:34:00', 0);
INSERT INTO `operation_log` VALUES (1388, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 2, '2026-03-02 10:34:30', '2026-03-02 10:34:30', 0);
INSERT INTO `operation_log` VALUES (1389, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 5, '2026-03-02 10:35:00', '2026-03-02 10:35:00', 0);
INSERT INTO `operation_log` VALUES (1390, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 5, '2026-03-02 10:35:30', '2026-03-02 10:35:30', 0);
INSERT INTO `operation_log` VALUES (1391, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 10:36:00', '2026-03-02 10:36:00', 0);
INSERT INTO `operation_log` VALUES (1392, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 3, '2026-03-02 10:36:30', '2026-03-02 10:36:30', 0);
INSERT INTO `operation_log` VALUES (1393, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 6, '2026-03-02 10:37:00', '2026-03-02 10:37:00', 0);
INSERT INTO `operation_log` VALUES (1394, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 10:37:30', '2026-03-02 10:37:30', 0);
INSERT INTO `operation_log` VALUES (1395, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 10:38:00', '2026-03-02 10:38:00', 0);
INSERT INTO `operation_log` VALUES (1396, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 2, '2026-03-02 10:38:30', '2026-03-02 10:38:30', 0);
INSERT INTO `operation_log` VALUES (1397, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 6, '2026-03-02 10:39:00', '2026-03-02 10:39:00', 0);
INSERT INTO `operation_log` VALUES (1398, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 5, '2026-03-02 10:39:30', '2026-03-02 10:39:30', 0);
INSERT INTO `operation_log` VALUES (1399, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 12:34:45', '2026-03-02 12:34:45', 0);
INSERT INTO `operation_log` VALUES (1400, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 5, '2026-03-02 12:34:46', '2026-03-02 12:34:46', 0);
INSERT INTO `operation_log` VALUES (1401, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/sleep/duration-by-date', '[2026-03-01, 2026-03-31]', '192.168.10.11', 1, NULL, 2, '2026-03-02 12:34:47', '2026-03-02 12:34:47', 0);
INSERT INTO `operation_log` VALUES (1402, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/count-by-type', '[2026-03-01, 2026-03-31]', '192.168.10.11', 1, NULL, 2, '2026-03-02 12:34:47', '2026-03-02 12:34:47', 0);
INSERT INTO `operation_log` VALUES (1403, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/duration-by-date', '[2026-03-01, 2026-03-31]', '192.168.10.11', 1, NULL, 4, '2026-03-02 12:34:47', '2026-03-02 12:34:47', 0);
INSERT INTO `operation_log` VALUES (1404, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercise-types', '', '192.168.10.11', 1, NULL, 2, '2026-03-02 12:34:47', '2026-03-02 12:34:47', 0);
INSERT INTO `operation_log` VALUES (1405, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/reports/summary', '[2026-03-01, 2026-03-31]', '192.168.10.11', 1, NULL, 15, '2026-03-02 12:34:47', '2026-03-02 12:34:47', 0);
INSERT INTO `operation_log` VALUES (1406, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 8, '2026-03-02 12:35:16', '2026-03-02 12:35:16', 0);
INSERT INTO `operation_log` VALUES (1407, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 12:35:30', '2026-03-02 12:35:30', 0);
INSERT INTO `operation_log` VALUES (1408, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercise-types', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 12:35:30', '2026-03-02 12:35:30', 0);
INSERT INTO `operation_log` VALUES (1409, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/sleep/duration-by-date', '[2026-03-01, 2026-03-31]', '192.168.10.11', 1, NULL, 4, '2026-03-02 12:35:30', '2026-03-02 12:35:30', 0);
INSERT INTO `operation_log` VALUES (1410, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/count-by-type', '[2026-03-01, 2026-03-31]', '192.168.10.11', 1, NULL, 3, '2026-03-02 12:35:30', '2026-03-02 12:35:30', 0);
INSERT INTO `operation_log` VALUES (1411, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/duration-by-date', '[2026-03-01, 2026-03-31]', '192.168.10.11', 1, NULL, 5, '2026-03-02 12:35:30', '2026-03-02 12:35:30', 0);
INSERT INTO `operation_log` VALUES (1412, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/reports/summary', '[2026-03-01, 2026-03-31]', '192.168.10.11', 1, NULL, 17, '2026-03-02 12:35:30', '2026-03-02 12:35:30', 0);
INSERT INTO `operation_log` VALUES (1413, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-02]', '192.168.10.11', 1, NULL, 7, '2026-03-02 12:35:34', '2026-03-02 12:35:34', 0);
INSERT INTO `operation_log` VALUES (1414, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.11', 1, NULL, 12, '2026-03-02 12:35:34', '2026-03-02 12:35:34', 0);
INSERT INTO `operation_log` VALUES (1415, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.10.11', 1, NULL, 38, '2026-03-02 12:35:34', '2026-03-02 12:35:34', 0);
INSERT INTO `operation_log` VALUES (1416, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '192.168.10.11', 1, NULL, 5, '2026-03-02 12:35:34', '2026-03-02 12:35:34', 0);
INSERT INTO `operation_log` VALUES (1417, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '192.168.10.11', 1, NULL, 4, '2026-03-02 12:35:34', '2026-03-02 12:35:34', 0);
INSERT INTO `operation_log` VALUES (1418, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.11', 1, NULL, 5, '2026-03-02 12:35:34', '2026-03-02 12:35:34', 0);
INSERT INTO `operation_log` VALUES (1419, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.11', 1, NULL, 5, '2026-03-02 12:35:34', '2026-03-02 12:35:34', 0);
INSERT INTO `operation_log` VALUES (1420, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.11', 1, NULL, 8, '2026-03-02 12:35:36', '2026-03-02 12:35:36', 0);
INSERT INTO `operation_log` VALUES (1421, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.11', 1, NULL, 9, '2026-03-02 12:35:37', '2026-03-02 12:35:37', 0);
INSERT INTO `operation_log` VALUES (1422, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 12:36:00', '2026-03-02 12:36:00', 0);
INSERT INTO `operation_log` VALUES (1423, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 7, '2026-03-02 12:36:30', '2026-03-02 12:36:30', 0);
INSERT INTO `operation_log` VALUES (1424, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 5, '2026-03-02 12:37:00', '2026-03-02 12:37:00', 0);
INSERT INTO `operation_log` VALUES (1425, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 3, '2026-03-02 12:37:30', '2026-03-02 12:37:30', 0);
INSERT INTO `operation_log` VALUES (1426, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 8, '2026-03-02 12:38:00', '2026-03-02 12:38:00', 0);
INSERT INTO `operation_log` VALUES (1427, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 5, '2026-03-02 12:38:30', '2026-03-02 12:38:30', 0);
INSERT INTO `operation_log` VALUES (1428, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 3, '2026-03-02 12:39:00', '2026-03-02 12:39:00', 0);
INSERT INTO `operation_log` VALUES (1429, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 12:40:01', '2026-03-02 12:40:01', 0);
INSERT INTO `operation_log` VALUES (1430, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 5, '2026-03-02 12:41:02', '2026-03-02 12:41:02', 0);
INSERT INTO `operation_log` VALUES (1431, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 12:41:42', '2026-03-02 12:41:42', 0);
INSERT INTO `operation_log` VALUES (1432, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 5, '2026-03-02 12:42:00', '2026-03-02 12:42:00', 0);
INSERT INTO `operation_log` VALUES (1433, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 5, '2026-03-02 12:42:30', '2026-03-02 12:42:30', 0);
INSERT INTO `operation_log` VALUES (1434, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 12:43:00', '2026-03-02 12:43:00', 0);
INSERT INTO `operation_log` VALUES (1435, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 6, '2026-03-02 12:44:01', '2026-03-02 12:44:01', 0);
INSERT INTO `operation_log` VALUES (1436, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 6, '2026-03-02 12:45:02', '2026-03-02 12:45:02', 0);
INSERT INTO `operation_log` VALUES (1437, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 3, '2026-03-02 12:46:03', '2026-03-02 12:46:03', 0);
INSERT INTO `operation_log` VALUES (1438, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 12:47:04', '2026-03-02 12:47:04', 0);
INSERT INTO `operation_log` VALUES (1439, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 3, '2026-03-02 12:48:05', '2026-03-02 12:48:05', 0);
INSERT INTO `operation_log` VALUES (1440, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 11, '2026-03-02 12:49:06', '2026-03-02 12:49:06', 0);
INSERT INTO `operation_log` VALUES (1441, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 8, '2026-03-02 12:50:07', '2026-03-02 12:50:07', 0);
INSERT INTO `operation_log` VALUES (1442, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 3, '2026-03-02 12:51:08', '2026-03-02 12:51:08', 0);
INSERT INTO `operation_log` VALUES (1443, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 12:52:09', '2026-03-02 12:52:09', 0);
INSERT INTO `operation_log` VALUES (1444, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 3, '2026-03-02 12:53:10', '2026-03-02 12:53:10', 0);
INSERT INTO `operation_log` VALUES (1445, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 1, '2026-03-02 12:54:11', '2026-03-02 12:54:11', 0);
INSERT INTO `operation_log` VALUES (1446, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 2, '2026-03-02 12:55:12', '2026-03-02 12:55:12', 0);
INSERT INTO `operation_log` VALUES (1447, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 7, '2026-03-02 12:56:13', '2026-03-02 12:56:13', 0);
INSERT INTO `operation_log` VALUES (1448, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 3, '2026-03-02 12:57:14', '2026-03-02 12:57:14', 0);
INSERT INTO `operation_log` VALUES (1449, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 3, '2026-03-02 12:58:15', '2026-03-02 12:58:15', 0);
INSERT INTO `operation_log` VALUES (1450, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 12:59:16', '2026-03-02 12:59:16', 0);
INSERT INTO `operation_log` VALUES (1451, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 3, '2026-03-02 13:00:17', '2026-03-02 13:00:17', 0);
INSERT INTO `operation_log` VALUES (1452, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 3, '2026-03-02 13:01:18', '2026-03-02 13:01:18', 0);
INSERT INTO `operation_log` VALUES (1453, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 5, '2026-03-02 13:02:19', '2026-03-02 13:02:19', 0);
INSERT INTO `operation_log` VALUES (1454, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 12, '2026-03-02 13:03:20', '2026-03-02 13:03:20', 0);
INSERT INTO `operation_log` VALUES (1455, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 13:04:21', '2026-03-02 13:04:21', 0);
INSERT INTO `operation_log` VALUES (1456, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 13, '2026-03-02 13:05:22', '2026-03-02 13:05:22', 0);
INSERT INTO `operation_log` VALUES (1457, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 5, '2026-03-02 13:06:23', '2026-03-02 13:06:23', 0);
INSERT INTO `operation_log` VALUES (1458, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 3, '2026-03-02 13:07:24', '2026-03-02 13:07:24', 0);
INSERT INTO `operation_log` VALUES (1459, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 13:08:25', '2026-03-02 13:08:25', 0);
INSERT INTO `operation_log` VALUES (1460, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 6, '2026-03-02 13:09:26', '2026-03-02 13:09:26', 0);
INSERT INTO `operation_log` VALUES (1461, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 13:10:27', '2026-03-02 13:10:27', 0);
INSERT INTO `operation_log` VALUES (1462, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 3, '2026-03-02 13:11:28', '2026-03-02 13:11:28', 0);
INSERT INTO `operation_log` VALUES (1463, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 13:12:29', '2026-03-02 13:12:29', 0);
INSERT INTO `operation_log` VALUES (1464, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 6, '2026-03-02 13:13:29', '2026-03-02 13:13:29', 0);
INSERT INTO `operation_log` VALUES (1465, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 4, '2026-03-02 13:14:29', '2026-03-02 13:14:29', 0);
INSERT INTO `operation_log` VALUES (1466, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 6, '2026-03-02 13:15:29', '2026-03-02 13:15:29', 0);
INSERT INTO `operation_log` VALUES (1467, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 3, '2026-03-02 13:16:29', '2026-03-02 13:16:29', 0);
INSERT INTO `operation_log` VALUES (1468, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 13, '2026-03-02 13:17:29', '2026-03-02 13:17:29', 0);
INSERT INTO `operation_log` VALUES (1469, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 9, '2026-03-02 13:18:29', '2026-03-02 13:18:29', 0);
INSERT INTO `operation_log` VALUES (1470, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 3, '2026-03-02 13:19:29', '2026-03-02 13:19:29', 0);
INSERT INTO `operation_log` VALUES (1471, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.11', 1, NULL, 7, '2026-03-02 13:20:29', '2026-03-02 13:20:29', 0);
INSERT INTO `operation_log` VALUES (1472, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 50, '2026-03-03 01:32:54', '2026-03-03 01:32:54', 0);
INSERT INTO `operation_log` VALUES (1473, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.3', 1, NULL, 44, '2026-03-03 01:32:58', '2026-03-03 01:32:58', 0);
INSERT INTO `operation_log` VALUES (1474, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-02]', '192.168.10.3', 1, NULL, 20, '2026-03-03 01:32:58', '2026-03-03 01:32:58', 0);
INSERT INTO `operation_log` VALUES (1475, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.10.3', 1, NULL, 170, '2026-03-03 01:32:59', '2026-03-03 01:32:59', 0);
INSERT INTO `operation_log` VALUES (1476, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '192.168.10.3', 1, NULL, 19, '2026-03-03 01:32:59', '2026-03-03 01:32:59', 0);
INSERT INTO `operation_log` VALUES (1477, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '192.168.10.3', 1, NULL, 11, '2026-03-03 01:32:59', '2026-03-03 01:32:59', 0);
INSERT INTO `operation_log` VALUES (1478, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 169, '2026-03-03 01:33:00', '2026-03-03 01:33:00', 0);
INSERT INTO `operation_log` VALUES (1479, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 169, '2026-03-03 01:33:00', '2026-03-03 01:33:00', 0);
INSERT INTO `operation_log` VALUES (1480, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-03 01:33:24', '2026-03-03 01:33:24', 0);
INSERT INTO `operation_log` VALUES (1481, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-03 01:33:54', '2026-03-03 01:33:54', 0);
INSERT INTO `operation_log` VALUES (1482, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-03 01:34:24', '2026-03-03 01:34:24', 0);
INSERT INTO `operation_log` VALUES (1483, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-03 01:34:54', '2026-03-03 01:34:54', 0);
INSERT INTO `operation_log` VALUES (1484, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 01:35:24', '2026-03-03 01:35:24', 0);
INSERT INTO `operation_log` VALUES (1485, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-03 01:35:54', '2026-03-03 01:35:54', 0);
INSERT INTO `operation_log` VALUES (1486, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 14, '2026-03-03 01:36:25', '2026-03-03 01:36:25', 0);
INSERT INTO `operation_log` VALUES (1487, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-03 01:37:25', '2026-03-03 01:37:25', 0);
INSERT INTO `operation_log` VALUES (1488, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-03 01:38:26', '2026-03-03 01:38:26', 0);
INSERT INTO `operation_log` VALUES (1489, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-03 01:39:27', '2026-03-03 01:39:27', 0);
INSERT INTO `operation_log` VALUES (1490, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-03 01:40:28', '2026-03-03 01:40:28', 0);
INSERT INTO `operation_log` VALUES (1491, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 8, '2026-03-03 01:41:29', '2026-03-03 01:41:29', 0);
INSERT INTO `operation_log` VALUES (1492, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-03 01:42:29', '2026-03-03 01:42:29', 0);
INSERT INTO `operation_log` VALUES (1493, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-03 01:43:29', '2026-03-03 01:43:29', 0);
INSERT INTO `operation_log` VALUES (1494, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 01:44:29', '2026-03-03 01:44:29', 0);
INSERT INTO `operation_log` VALUES (1495, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 01:45:29', '2026-03-03 01:45:29', 0);
INSERT INTO `operation_log` VALUES (1496, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-03 01:46:29', '2026-03-03 01:46:29', 0);
INSERT INTO `operation_log` VALUES (1497, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 01:47:29', '2026-03-03 01:47:29', 0);
INSERT INTO `operation_log` VALUES (1498, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 01:48:29', '2026-03-03 01:48:29', 0);
INSERT INTO `operation_log` VALUES (1499, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-03 01:49:29', '2026-03-03 01:49:29', 0);
INSERT INTO `operation_log` VALUES (1500, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 8, '2026-03-03 01:50:29', '2026-03-03 01:50:29', 0);
INSERT INTO `operation_log` VALUES (1501, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-03 01:50:55', '2026-03-03 01:50:55', 0);
INSERT INTO `operation_log` VALUES (1502, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 8, '2026-03-03 01:50:56', '2026-03-03 01:50:56', 0);
INSERT INTO `operation_log` VALUES (1503, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 8, '2026-03-03 01:50:56', '2026-03-03 01:50:56', 0);
INSERT INTO `operation_log` VALUES (1504, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 01:51:26', '2026-03-03 01:51:26', 0);
INSERT INTO `operation_log` VALUES (1505, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 2, '2026-03-03 01:51:56', '2026-03-03 01:51:56', 0);
INSERT INTO `operation_log` VALUES (1506, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-03 01:56:47', '2026-03-03 01:56:47', 0);
INSERT INTO `operation_log` VALUES (1507, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-03 01:56:47', '2026-03-03 01:56:47', 0);
INSERT INTO `operation_log` VALUES (1508, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 5, '2026-03-03 01:56:48', '2026-03-03 01:56:48', 0);
INSERT INTO `operation_log` VALUES (1509, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 5, '2026-03-03 01:56:48', '2026-03-03 01:56:48', 0);
INSERT INTO `operation_log` VALUES (1510, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 01:57:18', '2026-03-03 01:57:18', 0);
INSERT INTO `operation_log` VALUES (1511, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 01:57:48', '2026-03-03 01:57:48', 0);
INSERT INTO `operation_log` VALUES (1512, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-03 01:58:18', '2026-03-03 01:58:18', 0);
INSERT INTO `operation_log` VALUES (1513, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 01:58:48', '2026-03-03 01:58:48', 0);
INSERT INTO `operation_log` VALUES (1514, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-03 01:59:18', '2026-03-03 01:59:18', 0);
INSERT INTO `operation_log` VALUES (1515, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-03 01:59:48', '2026-03-03 01:59:48', 0);
INSERT INTO `operation_log` VALUES (1516, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-03 02:00:29', '2026-03-03 02:00:29', 0);
INSERT INTO `operation_log` VALUES (1517, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 8, '2026-03-03 02:01:29', '2026-03-03 02:01:29', 0);
INSERT INTO `operation_log` VALUES (1518, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 02:02:29', '2026-03-03 02:02:29', 0);
INSERT INTO `operation_log` VALUES (1519, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 9, '2026-03-03 02:03:29', '2026-03-03 02:03:29', 0);
INSERT INTO `operation_log` VALUES (1520, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-03 02:04:29', '2026-03-03 02:04:29', 0);
INSERT INTO `operation_log` VALUES (1521, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 02:05:29', '2026-03-03 02:05:29', 0);
INSERT INTO `operation_log` VALUES (1522, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-03 02:06:06', '2026-03-03 02:06:06', 0);
INSERT INTO `operation_log` VALUES (1523, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 12, '2026-03-03 02:06:06', '2026-03-03 02:06:06', 0);
INSERT INTO `operation_log` VALUES (1524, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 12, '2026-03-03 02:06:06', '2026-03-03 02:06:06', 0);
INSERT INTO `operation_log` VALUES (1525, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-03 02:06:26', '2026-03-03 02:06:26', 0);
INSERT INTO `operation_log` VALUES (1526, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 4, '2026-03-03 02:06:26', '2026-03-03 02:06:26', 0);
INSERT INTO `operation_log` VALUES (1527, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 4, '2026-03-03 02:06:26', '2026-03-03 02:06:26', 0);
INSERT INTO `operation_log` VALUES (1528, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 5, '2026-03-03 02:06:34', '2026-03-03 02:06:34', 0);
INSERT INTO `operation_log` VALUES (1529, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 5, '2026-03-03 02:06:34', '2026-03-03 02:06:34', 0);
INSERT INTO `operation_log` VALUES (1530, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-03 02:06:34', '2026-03-03 02:06:34', 0);
INSERT INTO `operation_log` VALUES (1531, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 6, '2026-03-03 02:06:34', '2026-03-03 02:06:34', 0);
INSERT INTO `operation_log` VALUES (1532, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 6, '2026-03-03 02:06:34', '2026-03-03 02:06:34', 0);
INSERT INTO `operation_log` VALUES (1533, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 02:07:03', '2026-03-03 02:07:03', 0);
INSERT INTO `operation_log` VALUES (1534, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 5, '2026-03-03 02:07:03', '2026-03-03 02:07:03', 0);
INSERT INTO `operation_log` VALUES (1535, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 6, '2026-03-03 02:07:03', '2026-03-03 02:07:03', 0);
INSERT INTO `operation_log` VALUES (1536, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 4, '2026-03-03 02:07:03', '2026-03-03 02:07:03', 0);
INSERT INTO `operation_log` VALUES (1537, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 4, '2026-03-03 02:07:03', '2026-03-03 02:07:03', 0);
INSERT INTO `operation_log` VALUES (1538, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-03 02:07:04', '2026-03-03 02:07:04', 0);
INSERT INTO `operation_log` VALUES (1539, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 8, '2026-03-03 02:07:04', '2026-03-03 02:07:04', 0);
INSERT INTO `operation_log` VALUES (1540, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 4, '2026-03-03 02:07:04', '2026-03-03 02:07:04', 0);
INSERT INTO `operation_log` VALUES (1541, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 14, '2026-03-03 02:07:34', '2026-03-03 02:07:34', 0);
INSERT INTO `operation_log` VALUES (1542, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-03 02:07:35', '2026-03-03 02:07:35', 0);
INSERT INTO `operation_log` VALUES (1543, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 120, '2026-03-03 02:07:35', '2026-03-03 02:07:35', 0);
INSERT INTO `operation_log` VALUES (1544, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 120, '2026-03-03 02:07:35', '2026-03-03 02:07:35', 0);
INSERT INTO `operation_log` VALUES (1545, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 8, '2026-03-03 02:07:40', '2026-03-03 02:07:40', 0);
INSERT INTO `operation_log` VALUES (1546, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 14, '2026-03-03 02:07:40', '2026-03-03 02:07:40', 0);
INSERT INTO `operation_log` VALUES (1547, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 14, '2026-03-03 02:07:40', '2026-03-03 02:07:40', 0);
INSERT INTO `operation_log` VALUES (1548, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 8, '2026-03-03 02:08:02', '2026-03-03 02:08:02', 0);
INSERT INTO `operation_log` VALUES (1549, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 13, '2026-03-03 02:08:02', '2026-03-03 02:08:02', 0);
INSERT INTO `operation_log` VALUES (1550, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 17, '2026-03-03 02:08:02', '2026-03-03 02:08:02', 0);
INSERT INTO `operation_log` VALUES (1551, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-03 02:08:26', '2026-03-03 02:08:26', 0);
INSERT INTO `operation_log` VALUES (1552, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 6, '2026-03-03 02:08:26', '2026-03-03 02:08:26', 0);
INSERT INTO `operation_log` VALUES (1553, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 6, '2026-03-03 02:08:26', '2026-03-03 02:08:26', 0);
INSERT INTO `operation_log` VALUES (1554, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.10.3', 1, NULL, 123, '2026-03-03 02:08:35', '2026-03-03 02:08:35', 0);
INSERT INTO `operation_log` VALUES (1555, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-03 02:08:35', '2026-03-03 02:08:35', 0);
INSERT INTO `operation_log` VALUES (1556, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-03 02:08:56', '2026-03-03 02:08:56', 0);
INSERT INTO `operation_log` VALUES (1557, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-03 02:09:13', '2026-03-03 02:09:13', 0);
INSERT INTO `operation_log` VALUES (1558, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.10.3', 1, NULL, 9, '2026-03-03 02:09:13', '2026-03-03 02:09:13', 0);
INSERT INTO `operation_log` VALUES (1559, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-03 02:09:13', '2026-03-03 02:09:13', 0);
INSERT INTO `operation_log` VALUES (1560, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-03 02:09:43', '2026-03-03 02:09:43', 0);
INSERT INTO `operation_log` VALUES (1561, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 9, '2026-03-03 02:10:13', '2026-03-03 02:10:13', 0);
INSERT INTO `operation_log` VALUES (1562, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-03 02:10:43', '2026-03-03 02:10:43', 0);
INSERT INTO `operation_log` VALUES (1563, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-03 02:11:13', '2026-03-03 02:11:13', 0);
INSERT INTO `operation_log` VALUES (1564, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 9, '2026-03-03 02:11:43', '2026-03-03 02:11:43', 0);
INSERT INTO `operation_log` VALUES (1565, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 02:12:13', '2026-03-03 02:12:13', 0);
INSERT INTO `operation_log` VALUES (1566, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-03 02:12:43', '2026-03-03 02:12:43', 0);
INSERT INTO `operation_log` VALUES (1567, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 10, '2026-03-03 02:14:12', '2026-03-03 02:14:12', 0);
INSERT INTO `operation_log` VALUES (1568, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-03 02:14:12', '2026-03-03 02:14:12', 0);
INSERT INTO `operation_log` VALUES (1569, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.10.3', 1, NULL, 220, '2026-03-03 02:14:12', '2026-03-03 02:14:12', 0);
INSERT INTO `operation_log` VALUES (1570, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 02:14:12', '2026-03-03 02:14:12', 0);
INSERT INTO `operation_log` VALUES (1571, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 02:15:23', '2026-03-03 02:15:23', 0);
INSERT INTO `operation_log` VALUES (1572, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 8, '2026-03-03 02:17:25', '2026-03-03 02:17:25', 0);
INSERT INTO `operation_log` VALUES (1573, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-03 02:17:33', '2026-03-03 02:17:33', 0);
INSERT INTO `operation_log` VALUES (1574, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.3', 1, NULL, 22, '2026-03-03 02:17:40', '2026-03-03 02:17:40', 0);
INSERT INTO `operation_log` VALUES (1575, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-02]', '192.168.10.3', 1, NULL, 9, '2026-03-03 02:17:40', '2026-03-03 02:17:40', 0);
INSERT INTO `operation_log` VALUES (1576, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.10.3', 1, NULL, 52, '2026-03-03 02:17:40', '2026-03-03 02:17:40', 0);
INSERT INTO `operation_log` VALUES (1577, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '192.168.10.3', 1, NULL, 16, '2026-03-03 02:17:40', '2026-03-03 02:17:40', 0);
INSERT INTO `operation_log` VALUES (1578, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '192.168.10.3', 1, NULL, 16, '2026-03-03 02:17:40', '2026-03-03 02:17:40', 0);
INSERT INTO `operation_log` VALUES (1579, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 32, '2026-03-03 02:17:40', '2026-03-03 02:17:40', 0);
INSERT INTO `operation_log` VALUES (1580, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 32, '2026-03-03 02:17:40', '2026-03-03 02:17:40', 0);
INSERT INTO `operation_log` VALUES (1581, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.3', 1, NULL, 22, '2026-03-03 02:17:41', '2026-03-03 02:17:41', 0);
INSERT INTO `operation_log` VALUES (1582, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.10.3', 1, NULL, 18, '2026-03-03 02:17:42', '2026-03-03 02:17:42', 0);
INSERT INTO `operation_log` VALUES (1583, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-03 02:17:43', '2026-03-03 02:17:43', 0);
INSERT INTO `operation_log` VALUES (1584, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 02:18:03', '2026-03-03 02:18:03', 0);
INSERT INTO `operation_log` VALUES (1585, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.10.3', 1, NULL, 14, '2026-03-03 02:18:07', '2026-03-03 02:18:07', 0);
INSERT INTO `operation_log` VALUES (1586, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 9, '2026-03-03 02:18:07', '2026-03-03 02:18:07', 0);
INSERT INTO `operation_log` VALUES (1587, 1, NULL, 3, '系统', '系统操作', 'POST', '/api/front/notifications/check-overdue-tasks', '', '192.168.10.3', 1, NULL, 84, '2026-03-03 02:18:13', '2026-03-03 02:18:13', 0);
INSERT INTO `operation_log` VALUES (1588, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.10.3', 1, NULL, 8, '2026-03-03 02:18:13', '2026-03-03 02:18:13', 0);
INSERT INTO `operation_log` VALUES (1589, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-03 02:18:13', '2026-03-03 02:18:13', 0);
INSERT INTO `operation_log` VALUES (1590, 1, NULL, 3, '系统', '系统操作', 'POST', '/api/front/notifications/check-overdue-tasks', '', '192.168.10.3', 1, NULL, 14, '2026-03-03 02:18:16', '2026-03-03 02:18:16', 0);
INSERT INTO `operation_log` VALUES (1591, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.10.3', 1, NULL, 7, '2026-03-03 02:18:16', '2026-03-03 02:18:16', 0);
INSERT INTO `operation_log` VALUES (1592, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-03 02:18:16', '2026-03-03 02:18:16', 0);
INSERT INTO `operation_log` VALUES (1593, 1, NULL, 3, '系统', '系统操作', 'POST', '/api/front/notifications/check-overdue-tasks', '', '192.168.10.3', 1, NULL, 12, '2026-03-03 02:18:16', '2026-03-03 02:18:16', 0);
INSERT INTO `operation_log` VALUES (1594, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.10.3', 1, NULL, 16, '2026-03-03 02:18:16', '2026-03-03 02:18:16', 0);
INSERT INTO `operation_log` VALUES (1595, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-03 02:18:16', '2026-03-03 02:18:16', 0);
INSERT INTO `operation_log` VALUES (1596, 1, NULL, 4, '系统', '系统操作', 'PUT', '/api/front/notifications/read-all', '', '192.168.10.3', 1, NULL, 66, '2026-03-03 02:18:24', '2026-03-03 02:18:24', 0);
INSERT INTO `operation_log` VALUES (1597, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.10.3', 1, NULL, 8, '2026-03-03 02:18:24', '2026-03-03 02:18:24', 0);
INSERT INTO `operation_log` VALUES (1598, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-03 02:18:24', '2026-03-03 02:18:24', 0);
INSERT INTO `operation_log` VALUES (1599, 1, NULL, 3, '系统', '系统操作', 'POST', '/api/front/notifications/check-overdue-tasks', '', '192.168.10.3', 1, NULL, 13, '2026-03-03 02:18:25', '2026-03-03 02:18:25', 0);
INSERT INTO `operation_log` VALUES (1600, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '192.168.10.3', 1, NULL, 12, '2026-03-03 02:18:25', '2026-03-03 02:18:25', 0);
INSERT INTO `operation_log` VALUES (1601, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 02:18:25', '2026-03-03 02:18:25', 0);
INSERT INTO `operation_log` VALUES (1602, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-03 02:18:29', '2026-03-03 02:18:29', 0);
INSERT INTO `operation_log` VALUES (1603, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 98, '2026-03-04 00:40:19', '2026-03-04 00:40:19', 0);
INSERT INTO `operation_log` VALUES (1604, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.3', 1, NULL, 76, '2026-03-04 00:40:32', '2026-03-04 00:40:32', 0);
INSERT INTO `operation_log` VALUES (1605, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.3', 1, NULL, 140, '2026-03-04 00:40:34', '2026-03-04 00:40:34', 0);
INSERT INTO `operation_log` VALUES (1606, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 46, '2026-03-04 00:40:35', '2026-03-04 00:40:35', 0);
INSERT INTO `operation_log` VALUES (1607, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 46, '2026-03-04 00:40:35', '2026-03-04 00:40:35', 0);
INSERT INTO `operation_log` VALUES (1608, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.3', 1, NULL, 8, '2026-03-04 00:40:36', '2026-03-04 00:40:36', 0);
INSERT INTO `operation_log` VALUES (1609, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-03]', '192.168.10.3', 1, NULL, 20, '2026-03-04 00:40:36', '2026-03-04 00:40:36', 0);
INSERT INTO `operation_log` VALUES (1610, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.10.3', 1, NULL, 80, '2026-03-04 00:40:36', '2026-03-04 00:40:36', 0);
INSERT INTO `operation_log` VALUES (1611, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '192.168.10.3', 1, NULL, 28, '2026-03-04 00:40:36', '2026-03-04 00:40:36', 0);
INSERT INTO `operation_log` VALUES (1612, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '192.168.10.3', 1, NULL, 24, '2026-03-04 00:40:36', '2026-03-04 00:40:36', 0);
INSERT INTO `operation_log` VALUES (1613, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 00:40:48', '2026-03-04 00:40:48', 0);
INSERT INTO `operation_log` VALUES (1614, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 00:41:18', '2026-03-04 00:41:18', 0);
INSERT INTO `operation_log` VALUES (1615, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 00:41:48', '2026-03-04 00:41:48', 0);
INSERT INTO `operation_log` VALUES (1616, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 00:42:18', '2026-03-04 00:42:18', 0);
INSERT INTO `operation_log` VALUES (1617, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 00:42:48', '2026-03-04 00:42:48', 0);
INSERT INTO `operation_log` VALUES (1618, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 00:43:19', '2026-03-04 00:43:19', 0);
INSERT INTO `operation_log` VALUES (1619, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 00:43:49', '2026-03-04 00:43:49', 0);
INSERT INTO `operation_log` VALUES (1620, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 00:44:19', '2026-03-04 00:44:19', 0);
INSERT INTO `operation_log` VALUES (1621, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 00:44:49', '2026-03-04 00:44:49', 0);
INSERT INTO `operation_log` VALUES (1622, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 00:45:19', '2026-03-04 00:45:19', 0);
INSERT INTO `operation_log` VALUES (1623, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 00:45:48', '2026-03-04 00:45:48', 0);
INSERT INTO `operation_log` VALUES (1624, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 00:46:05', '2026-03-04 00:46:05', 0);
INSERT INTO `operation_log` VALUES (1625, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 00:46:35', '2026-03-04 00:46:35', 0);
INSERT INTO `operation_log` VALUES (1626, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 17, '2026-03-04 00:47:06', '2026-03-04 00:47:06', 0);
INSERT INTO `operation_log` VALUES (1627, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 00:47:35', '2026-03-04 00:47:35', 0);
INSERT INTO `operation_log` VALUES (1628, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 00:48:05', '2026-03-04 00:48:05', 0);
INSERT INTO `operation_log` VALUES (1629, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 00:48:35', '2026-03-04 00:48:35', 0);
INSERT INTO `operation_log` VALUES (1630, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 00:49:05', '2026-03-04 00:49:05', 0);
INSERT INTO `operation_log` VALUES (1631, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 00:49:35', '2026-03-04 00:49:35', 0);
INSERT INTO `operation_log` VALUES (1632, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 15, '2026-03-04 00:50:06', '2026-03-04 00:50:06', 0);
INSERT INTO `operation_log` VALUES (1633, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 2, '2026-03-04 00:50:35', '2026-03-04 00:50:35', 0);
INSERT INTO `operation_log` VALUES (1634, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 00:51:06', '2026-03-04 00:51:06', 0);
INSERT INTO `operation_log` VALUES (1635, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 00:51:35', '2026-03-04 00:51:35', 0);
INSERT INTO `operation_log` VALUES (1636, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 00:52:05', '2026-03-04 00:52:05', 0);
INSERT INTO `operation_log` VALUES (1637, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 2, '2026-03-04 00:52:35', '2026-03-04 00:52:35', 0);
INSERT INTO `operation_log` VALUES (1638, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 00:53:05', '2026-03-04 00:53:05', 0);
INSERT INTO `operation_log` VALUES (1639, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.3', 1, NULL, 156, '2026-03-04 00:53:22', '2026-03-04 00:53:22', 0);
INSERT INTO `operation_log` VALUES (1640, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 00:53:26', '2026-03-04 00:53:26', 0);
INSERT INTO `operation_log` VALUES (1641, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.3', 1, NULL, 14, '2026-03-04 00:53:26', '2026-03-04 00:53:26', 0);
INSERT INTO `operation_log` VALUES (1642, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 00:53:56', '2026-03-04 00:53:56', 0);
INSERT INTO `operation_log` VALUES (1643, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 00:54:26', '2026-03-04 00:54:26', 0);
INSERT INTO `operation_log` VALUES (1644, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 00:54:56', '2026-03-04 00:54:56', 0);
INSERT INTO `operation_log` VALUES (1645, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 00:55:26', '2026-03-04 00:55:26', 0);
INSERT INTO `operation_log` VALUES (1646, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 1, '2026-03-04 00:55:56', '2026-03-04 00:55:56', 0);
INSERT INTO `operation_log` VALUES (1647, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 00:56:26', '2026-03-04 00:56:26', 0);
INSERT INTO `operation_log` VALUES (1648, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 00:56:56', '2026-03-04 00:56:56', 0);
INSERT INTO `operation_log` VALUES (1649, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 15, '2026-03-04 00:57:56', '2026-03-04 00:57:56', 0);
INSERT INTO `operation_log` VALUES (1650, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.3', 1, NULL, 127, '2026-03-04 00:57:56', '2026-03-04 00:57:56', 0);
INSERT INTO `operation_log` VALUES (1651, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 00:58:25', '2026-03-04 00:58:25', 0);
INSERT INTO `operation_log` VALUES (1652, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 00:58:55', '2026-03-04 00:58:55', 0);
INSERT INTO `operation_log` VALUES (1653, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 8, '2026-03-04 00:59:24', '2026-03-04 00:59:24', 0);
INSERT INTO `operation_log` VALUES (1654, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.3', 1, NULL, 16, '2026-03-04 00:59:24', '2026-03-04 00:59:24', 0);
INSERT INTO `operation_log` VALUES (1655, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 00:59:54', '2026-03-04 00:59:54', 0);
INSERT INTO `operation_log` VALUES (1656, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:00:24', '2026-03-04 01:00:24', 0);
INSERT INTO `operation_log` VALUES (1657, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 01:00:54', '2026-03-04 01:00:54', 0);
INSERT INTO `operation_log` VALUES (1658, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:01:24', '2026-03-04 01:01:24', 0);
INSERT INTO `operation_log` VALUES (1659, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 01:01:54', '2026-03-04 01:01:54', 0);
INSERT INTO `operation_log` VALUES (1660, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:02:24', '2026-03-04 01:02:24', 0);
INSERT INTO `operation_log` VALUES (1661, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 11, '2026-03-04 01:03:31', '2026-03-04 01:03:31', 0);
INSERT INTO `operation_log` VALUES (1662, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:03:31', '2026-03-04 01:03:31', 0);
INSERT INTO `operation_log` VALUES (1663, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.3', 1, NULL, 145, '2026-03-04 01:03:32', '2026-03-04 01:03:32', 0);
INSERT INTO `operation_log` VALUES (1664, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 01:04:01', '2026-03-04 01:04:01', 0);
INSERT INTO `operation_log` VALUES (1665, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:04:31', '2026-03-04 01:04:31', 0);
INSERT INTO `operation_log` VALUES (1666, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 2, '2026-03-04 01:05:02', '2026-03-04 01:05:02', 0);
INSERT INTO `operation_log` VALUES (1667, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 2, '2026-03-04 01:05:32', '2026-03-04 01:05:32', 0);
INSERT INTO `operation_log` VALUES (1668, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:06:02', '2026-03-04 01:06:02', 0);
INSERT INTO `operation_log` VALUES (1669, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 2, '2026-03-04 01:06:32', '2026-03-04 01:06:32', 0);
INSERT INTO `operation_log` VALUES (1670, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:07:01', '2026-03-04 01:07:01', 0);
INSERT INTO `operation_log` VALUES (1671, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:07:32', '2026-03-04 01:07:32', 0);
INSERT INTO `operation_log` VALUES (1672, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:08:02', '2026-03-04 01:08:02', 0);
INSERT INTO `operation_log` VALUES (1673, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 10, '2026-03-04 01:08:32', '2026-03-04 01:08:32', 0);
INSERT INTO `operation_log` VALUES (1674, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:09:01', '2026-03-04 01:09:01', 0);
INSERT INTO `operation_log` VALUES (1675, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:09:32', '2026-03-04 01:09:32', 0);
INSERT INTO `operation_log` VALUES (1676, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 01:10:02', '2026-03-04 01:10:02', 0);
INSERT INTO `operation_log` VALUES (1677, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:10:32', '2026-03-04 01:10:32', 0);
INSERT INTO `operation_log` VALUES (1678, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 01:11:33', '2026-03-04 01:11:33', 0);
INSERT INTO `operation_log` VALUES (1679, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 01:12:34', '2026-03-04 01:12:34', 0);
INSERT INTO `operation_log` VALUES (1680, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:13:35', '2026-03-04 01:13:35', 0);
INSERT INTO `operation_log` VALUES (1681, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:14:36', '2026-03-04 01:14:36', 0);
INSERT INTO `operation_log` VALUES (1682, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:15:37', '2026-03-04 01:15:37', 0);
INSERT INTO `operation_log` VALUES (1683, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:17:16', '2026-03-04 01:17:16', 0);
INSERT INTO `operation_log` VALUES (1684, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:17:16', '2026-03-04 01:17:16', 0);
INSERT INTO `operation_log` VALUES (1685, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.3', 1, NULL, 130, '2026-03-04 01:17:17', '2026-03-04 01:17:17', 0);
INSERT INTO `operation_log` VALUES (1686, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 13, '2026-03-04 01:17:46', '2026-03-04 01:17:46', 0);
INSERT INTO `operation_log` VALUES (1687, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:18:16', '2026-03-04 01:18:16', 0);
INSERT INTO `operation_log` VALUES (1688, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:18:46', '2026-03-04 01:18:46', 0);
INSERT INTO `operation_log` VALUES (1689, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:19:16', '2026-03-04 01:19:16', 0);
INSERT INTO `operation_log` VALUES (1690, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 37, '2026-03-04 01:19:46', '2026-03-04 01:19:46', 0);
INSERT INTO `operation_log` VALUES (1691, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 01:20:16', '2026-03-04 01:20:16', 0);
INSERT INTO `operation_log` VALUES (1692, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:20:46', '2026-03-04 01:20:46', 0);
INSERT INTO `operation_log` VALUES (1693, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:21:16', '2026-03-04 01:21:16', 0);
INSERT INTO `operation_log` VALUES (1694, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:21:43', '2026-03-04 01:21:43', 0);
INSERT INTO `operation_log` VALUES (1695, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.3', 1, NULL, 12, '2026-03-04 01:21:44', '2026-03-04 01:21:44', 0);
INSERT INTO `operation_log` VALUES (1696, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:22:13', '2026-03-04 01:22:13', 0);
INSERT INTO `operation_log` VALUES (1697, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:22:43', '2026-03-04 01:22:43', 0);
INSERT INTO `operation_log` VALUES (1698, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:23:13', '2026-03-04 01:23:13', 0);
INSERT INTO `operation_log` VALUES (1699, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:23:43', '2026-03-04 01:23:43', 0);
INSERT INTO `operation_log` VALUES (1700, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:24:13', '2026-03-04 01:24:13', 0);
INSERT INTO `operation_log` VALUES (1701, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:24:43', '2026-03-04 01:24:43', 0);
INSERT INTO `operation_log` VALUES (1702, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:25:14', '2026-03-04 01:25:14', 0);
INSERT INTO `operation_log` VALUES (1703, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 1, '2026-03-04 01:25:44', '2026-03-04 01:25:44', 0);
INSERT INTO `operation_log` VALUES (1704, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 2, '2026-03-04 01:26:14', '2026-03-04 01:26:14', 0);
INSERT INTO `operation_log` VALUES (1705, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 2, '2026-03-04 01:26:49', '2026-03-04 01:26:49', 0);
INSERT INTO `operation_log` VALUES (1706, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:27:49', '2026-03-04 01:27:49', 0);
INSERT INTO `operation_log` VALUES (1707, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 01:28:14', '2026-03-04 01:28:14', 0);
INSERT INTO `operation_log` VALUES (1708, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:28:44', '2026-03-04 01:28:44', 0);
INSERT INTO `operation_log` VALUES (1709, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 01:29:45', '2026-03-04 01:29:45', 0);
INSERT INTO `operation_log` VALUES (1710, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 12, '2026-03-04 01:30:45', '2026-03-04 01:30:45', 0);
INSERT INTO `operation_log` VALUES (1711, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:31:13', '2026-03-04 01:31:13', 0);
INSERT INTO `operation_log` VALUES (1712, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 01:31:43', '2026-03-04 01:31:43', 0);
INSERT INTO `operation_log` VALUES (1713, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 01:32:14', '2026-03-04 01:32:14', 0);
INSERT INTO `operation_log` VALUES (1714, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 8, '2026-03-04 01:32:44', '2026-03-04 01:32:44', 0);
INSERT INTO `operation_log` VALUES (1715, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:33:22', '2026-03-04 01:33:22', 0);
INSERT INTO `operation_log` VALUES (1716, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:33:43', '2026-03-04 01:33:43', 0);
INSERT INTO `operation_log` VALUES (1717, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:34:13', '2026-03-04 01:34:13', 0);
INSERT INTO `operation_log` VALUES (1718, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:34:43', '2026-03-04 01:34:43', 0);
INSERT INTO `operation_log` VALUES (1719, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 01:35:13', '2026-03-04 01:35:13', 0);
INSERT INTO `operation_log` VALUES (1720, 1, NULL, 3, '日程管理', '日程管理新增', 'POST', '/api/front/schedule', '[ScheduleDTO(id=null, title=力量训练, content=, startTime=2026-03-05T15:00, endTime=2026-03-05T16:00, location=, reminder=0)]', '192.168.10.3', 1, NULL, 26, '2026-03-04 01:35:19', '2026-03-04 01:35:19', 0);
INSERT INTO `operation_log` VALUES (1721, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:35:22', '2026-03-04 01:35:22', 0);
INSERT INTO `operation_log` VALUES (1722, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.3', 1, NULL, 129, '2026-03-04 01:35:22', '2026-03-04 01:35:22', 0);
INSERT INTO `operation_log` VALUES (1723, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.3', 1, NULL, 20, '2026-03-04 01:35:26', '2026-03-04 01:35:26', 0);
INSERT INTO `operation_log` VALUES (1724, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:35:28', '2026-03-04 01:35:28', 0);
INSERT INTO `operation_log` VALUES (1725, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:35:28', '2026-03-04 01:35:28', 0);
INSERT INTO `operation_log` VALUES (1726, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.3', 1, NULL, 15, '2026-03-04 01:35:30', '2026-03-04 01:35:30', 0);
INSERT INTO `operation_log` VALUES (1727, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 37, '2026-03-04 01:35:30', '2026-03-04 01:35:30', 0);
INSERT INTO `operation_log` VALUES (1728, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 36, '2026-03-04 01:35:30', '2026-03-04 01:35:30', 0);
INSERT INTO `operation_log` VALUES (1729, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.3', 1, NULL, 8, '2026-03-04 01:35:32', '2026-03-04 01:35:32', 0);
INSERT INTO `operation_log` VALUES (1730, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-03]', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:35:32', '2026-03-04 01:35:32', 0);
INSERT INTO `operation_log` VALUES (1731, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.10.3', 1, NULL, 55, '2026-03-04 01:35:32', '2026-03-04 01:35:32', 0);
INSERT INTO `operation_log` VALUES (1732, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '192.168.10.3', 1, NULL, 9, '2026-03-04 01:35:32', '2026-03-04 01:35:32', 0);
INSERT INTO `operation_log` VALUES (1733, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '192.168.10.3', 1, NULL, 12, '2026-03-04 01:35:32', '2026-03-04 01:35:32', 0);
INSERT INTO `operation_log` VALUES (1734, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:35:38', '2026-03-04 01:35:38', 0);
INSERT INTO `operation_log` VALUES (1735, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-03]', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:35:38', '2026-03-04 01:35:38', 0);
INSERT INTO `operation_log` VALUES (1736, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 01:35:38', '2026-03-04 01:35:38', 0);
INSERT INTO `operation_log` VALUES (1737, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.10.3', 1, NULL, 21, '2026-03-04 01:35:38', '2026-03-04 01:35:38', 0);
INSERT INTO `operation_log` VALUES (1738, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:35:38', '2026-03-04 01:35:38', 0);
INSERT INTO `operation_log` VALUES (1739, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:35:38', '2026-03-04 01:35:38', 0);
INSERT INTO `operation_log` VALUES (1740, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 01:36:07', '2026-03-04 01:36:07', 0);
INSERT INTO `operation_log` VALUES (1741, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:36:08', '2026-03-04 01:36:08', 0);
INSERT INTO `operation_log` VALUES (1742, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.3', 1, NULL, 15, '2026-03-04 01:36:23', '2026-03-04 01:36:23', 0);
INSERT INTO `operation_log` VALUES (1743, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:36:38', '2026-03-04 01:36:38', 0);
INSERT INTO `operation_log` VALUES (1744, 1, NULL, 3, '日程管理', '日程管理新增', 'POST', '/api/front/schedule', '[ScheduleDTO(id=null, title=力量训练, content=, startTime=2026-03-05T15:00, endTime=2026-03-05T16:00, location=, reminder=0)]', '192.168.10.3', 1, NULL, 11, '2026-03-04 01:36:50', '2026-03-04 01:36:50', 0);
INSERT INTO `operation_log` VALUES (1745, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:37:08', '2026-03-04 01:37:08', 0);
INSERT INTO `operation_log` VALUES (1746, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 15, '2026-03-04 01:37:27', '2026-03-04 01:37:27', 0);
INSERT INTO `operation_log` VALUES (1747, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.3', 1, NULL, 14, '2026-03-04 01:37:27', '2026-03-04 01:37:27', 0);
INSERT INTO `operation_log` VALUES (1748, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 01:37:32', '2026-03-04 01:37:32', 0);
INSERT INTO `operation_log` VALUES (1749, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:37:34', '2026-03-04 01:37:34', 0);
INSERT INTO `operation_log` VALUES (1750, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:37:34', '2026-03-04 01:37:34', 0);
INSERT INTO `operation_log` VALUES (1751, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.10.3', 1, NULL, 1, '2026-03-04 01:37:35', '2026-03-04 01:37:35', 0);
INSERT INTO `operation_log` VALUES (1752, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:37:35', '2026-03-04 01:37:35', 0);
INSERT INTO `operation_log` VALUES (1753, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-03]', '192.168.10.3', 1, NULL, 2, '2026-03-04 01:37:35', '2026-03-04 01:37:35', 0);
INSERT INTO `operation_log` VALUES (1754, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:37:35', '2026-03-04 01:37:35', 0);
INSERT INTO `operation_log` VALUES (1755, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:37:35', '2026-03-04 01:37:35', 0);
INSERT INTO `operation_log` VALUES (1756, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.10.3', 1, NULL, 18, '2026-03-04 01:37:40', '2026-03-04 01:37:40', 0);
INSERT INTO `operation_log` VALUES (1757, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:38:04', '2026-03-04 01:38:04', 0);
INSERT INTO `operation_log` VALUES (1758, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:38:34', '2026-03-04 01:38:34', 0);
INSERT INTO `operation_log` VALUES (1759, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 01:39:04', '2026-03-04 01:39:04', 0);
INSERT INTO `operation_log` VALUES (1760, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:39:34', '2026-03-04 01:39:34', 0);
INSERT INTO `operation_log` VALUES (1761, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 1, '2026-03-04 01:40:04', '2026-03-04 01:40:04', 0);
INSERT INTO `operation_log` VALUES (1762, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 1, '2026-03-04 01:40:34', '2026-03-04 01:40:34', 0);
INSERT INTO `operation_log` VALUES (1763, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:41:04', '2026-03-04 01:41:04', 0);
INSERT INTO `operation_log` VALUES (1764, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:41:34', '2026-03-04 01:41:34', 0);
INSERT INTO `operation_log` VALUES (1765, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:42:04', '2026-03-04 01:42:04', 0);
INSERT INTO `operation_log` VALUES (1766, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:42:34', '2026-03-04 01:42:34', 0);
INSERT INTO `operation_log` VALUES (1767, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 01:43:04', '2026-03-04 01:43:04', 0);
INSERT INTO `operation_log` VALUES (1768, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 01:43:34', '2026-03-04 01:43:34', 0);
INSERT INTO `operation_log` VALUES (1769, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:44:04', '2026-03-04 01:44:04', 0);
INSERT INTO `operation_log` VALUES (1770, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 2, '2026-03-04 01:44:34', '2026-03-04 01:44:34', 0);
INSERT INTO `operation_log` VALUES (1771, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:45:57', '2026-03-04 01:45:57', 0);
INSERT INTO `operation_log` VALUES (1772, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:45:57', '2026-03-04 01:45:57', 0);
INSERT INTO `operation_log` VALUES (1773, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.10.3', 1, NULL, 11, '2026-03-04 01:45:57', '2026-03-04 01:45:57', 0);
INSERT INTO `operation_log` VALUES (1774, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:46:01', '2026-03-04 01:46:01', 0);
INSERT INTO `operation_log` VALUES (1775, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.3', 1, NULL, 12, '2026-03-04 01:46:02', '2026-03-04 01:46:02', 0);
INSERT INTO `operation_log` VALUES (1776, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 2, '2026-03-04 01:46:27', '2026-03-04 01:46:27', 0);
INSERT INTO `operation_log` VALUES (1777, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:46:57', '2026-03-04 01:46:57', 0);
INSERT INTO `operation_log` VALUES (1778, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:47:27', '2026-03-04 01:47:27', 0);
INSERT INTO `operation_log` VALUES (1779, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:47:57', '2026-03-04 01:47:57', 0);
INSERT INTO `operation_log` VALUES (1780, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 1, '2026-03-04 01:48:27', '2026-03-04 01:48:27', 0);
INSERT INTO `operation_log` VALUES (1781, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 01:48:57', '2026-03-04 01:48:57', 0);
INSERT INTO `operation_log` VALUES (1782, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:49:27', '2026-03-04 01:49:27', 0);
INSERT INTO `operation_log` VALUES (1783, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:49:57', '2026-03-04 01:49:57', 0);
INSERT INTO `operation_log` VALUES (1784, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:50:27', '2026-03-04 01:50:27', 0);
INSERT INTO `operation_log` VALUES (1785, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 01:50:57', '2026-03-04 01:50:57', 0);
INSERT INTO `operation_log` VALUES (1786, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:51:27', '2026-03-04 01:51:27', 0);
INSERT INTO `operation_log` VALUES (1787, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:52:28', '2026-03-04 01:52:28', 0);
INSERT INTO `operation_log` VALUES (1788, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 01:52:57', '2026-03-04 01:52:57', 0);
INSERT INTO `operation_log` VALUES (1789, 1, NULL, 3, '日程管理', '日程管理新增', 'POST', '/api/front/schedule', '[ScheduleDTO(id=null, title=力量训练, content=, startTime=2026-03-05T15:00, endTime=2026-03-05T16:00, location=, reminder=0)]', '192.168.10.3', 1, NULL, 12, '2026-03-04 01:53:10', '2026-03-04 01:53:10', 0);
INSERT INTO `operation_log` VALUES (1790, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 01:53:27', '2026-03-04 01:53:27', 0);
INSERT INTO `operation_log` VALUES (1791, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 2, '2026-03-04 01:53:57', '2026-03-04 01:53:57', 0);
INSERT INTO `operation_log` VALUES (1792, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:54:27', '2026-03-04 01:54:27', 0);
INSERT INTO `operation_log` VALUES (1793, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:54:57', '2026-03-04 01:54:57', 0);
INSERT INTO `operation_log` VALUES (1794, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 2, '2026-03-04 01:55:27', '2026-03-04 01:55:27', 0);
INSERT INTO `operation_log` VALUES (1795, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:55:57', '2026-03-04 01:55:57', 0);
INSERT INTO `operation_log` VALUES (1796, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:56:27', '2026-03-04 01:56:27', 0);
INSERT INTO `operation_log` VALUES (1797, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:56:57', '2026-03-04 01:56:57', 0);
INSERT INTO `operation_log` VALUES (1798, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 01:57:27', '2026-03-04 01:57:27', 0);
INSERT INTO `operation_log` VALUES (1799, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 01:57:57', '2026-03-04 01:57:57', 0);
INSERT INTO `operation_log` VALUES (1800, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 1, '2026-03-04 01:58:27', '2026-03-04 01:58:27', 0);
INSERT INTO `operation_log` VALUES (1801, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 1, '2026-03-04 01:58:57', '2026-03-04 01:58:57', 0);
INSERT INTO `operation_log` VALUES (1802, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 1, '2026-03-04 01:59:27', '2026-03-04 01:59:27', 0);
INSERT INTO `operation_log` VALUES (1803, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 11, '2026-03-04 02:03:37', '2026-03-04 02:03:37', 0);
INSERT INTO `operation_log` VALUES (1804, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 02:03:38', '2026-03-04 02:03:38', 0);
INSERT INTO `operation_log` VALUES (1805, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.10.3', 1, NULL, 109, '2026-03-04 02:03:38', '2026-03-04 02:03:38', 0);
INSERT INTO `operation_log` VALUES (1806, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 02:04:08', '2026-03-04 02:04:08', 0);
INSERT INTO `operation_log` VALUES (1807, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 02:04:38', '2026-03-04 02:04:38', 0);
INSERT INTO `operation_log` VALUES (1808, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 02:05:08', '2026-03-04 02:05:08', 0);
INSERT INTO `operation_log` VALUES (1809, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 02:05:38', '2026-03-04 02:05:38', 0);
INSERT INTO `operation_log` VALUES (1810, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:06:08', '2026-03-04 02:06:08', 0);
INSERT INTO `operation_log` VALUES (1811, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:06:38', '2026-03-04 02:06:38', 0);
INSERT INTO `operation_log` VALUES (1812, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 02:07:08', '2026-03-04 02:07:08', 0);
INSERT INTO `operation_log` VALUES (1813, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 02:07:38', '2026-03-04 02:07:38', 0);
INSERT INTO `operation_log` VALUES (1814, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:08:39', '2026-03-04 02:08:39', 0);
INSERT INTO `operation_log` VALUES (1815, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:09:40', '2026-03-04 02:09:40', 0);
INSERT INTO `operation_log` VALUES (1816, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 02:10:41', '2026-03-04 02:10:41', 0);
INSERT INTO `operation_log` VALUES (1817, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 2, '2026-03-04 02:11:42', '2026-03-04 02:11:42', 0);
INSERT INTO `operation_log` VALUES (1818, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 02:12:43', '2026-03-04 02:12:43', 0);
INSERT INTO `operation_log` VALUES (1819, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 02:13:44', '2026-03-04 02:13:44', 0);
INSERT INTO `operation_log` VALUES (1820, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 1, '2026-03-04 02:14:45', '2026-03-04 02:14:45', 0);
INSERT INTO `operation_log` VALUES (1821, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 02:15:46', '2026-03-04 02:15:46', 0);
INSERT INTO `operation_log` VALUES (1822, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 02:16:47', '2026-03-04 02:16:47', 0);
INSERT INTO `operation_log` VALUES (1823, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 9, '2026-03-04 02:17:49', '2026-03-04 02:17:49', 0);
INSERT INTO `operation_log` VALUES (1824, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 02:18:49', '2026-03-04 02:18:49', 0);
INSERT INTO `operation_log` VALUES (1825, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 02:19:36', '2026-03-04 02:19:36', 0);
INSERT INTO `operation_log` VALUES (1826, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:19:38', '2026-03-04 02:19:38', 0);
INSERT INTO `operation_log` VALUES (1827, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 02:20:08', '2026-03-04 02:20:08', 0);
INSERT INTO `operation_log` VALUES (1828, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 02:20:38', '2026-03-04 02:20:38', 0);
INSERT INTO `operation_log` VALUES (1829, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 02:21:08', '2026-03-04 02:21:08', 0);
INSERT INTO `operation_log` VALUES (1830, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 02:21:38', '2026-03-04 02:21:38', 0);
INSERT INTO `operation_log` VALUES (1831, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 02:22:08', '2026-03-04 02:22:08', 0);
INSERT INTO `operation_log` VALUES (1832, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:22:38', '2026-03-04 02:22:38', 0);
INSERT INTO `operation_log` VALUES (1833, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 02:23:39', '2026-03-04 02:23:39', 0);
INSERT INTO `operation_log` VALUES (1834, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 13, '2026-03-04 02:24:10', '2026-03-04 02:24:10', 0);
INSERT INTO `operation_log` VALUES (1835, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 02:24:16', '2026-03-04 02:24:16', 0);
INSERT INTO `operation_log` VALUES (1836, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.10.3', 1, NULL, 131, '2026-03-04 02:24:16', '2026-03-04 02:24:16', 0);
INSERT INTO `operation_log` VALUES (1837, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:24:46', '2026-03-04 02:24:46', 0);
INSERT INTO `operation_log` VALUES (1838, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 2, '2026-03-04 02:25:16', '2026-03-04 02:25:16', 0);
INSERT INTO `operation_log` VALUES (1839, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 02:25:46', '2026-03-04 02:25:46', 0);
INSERT INTO `operation_log` VALUES (1840, 1, NULL, 3, '日程管理', '日程管理新增', 'POST', '/api/front/schedule', '[ScheduleDTO(id=null, title=背 100 个单词, content=, startTime=2026-03-05T09:00, endTime=2026-03-05T10:00, location=, reminder=0)]', '192.168.10.3', 1, NULL, 46, '2026-03-04 02:25:57', '2026-03-04 02:25:57', 0);
INSERT INTO `operation_log` VALUES (1841, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:26:16', '2026-03-04 02:26:16', 0);
INSERT INTO `operation_log` VALUES (1842, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 02:26:27', '2026-03-04 02:26:27', 0);
INSERT INTO `operation_log` VALUES (1843, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.10.3', 1, NULL, 14, '2026-03-04 02:26:27', '2026-03-04 02:26:27', 0);
INSERT INTO `operation_log` VALUES (1844, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 02:26:57', '2026-03-04 02:26:57', 0);
INSERT INTO `operation_log` VALUES (1845, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:27:27', '2026-03-04 02:27:27', 0);
INSERT INTO `operation_log` VALUES (1846, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 2, '2026-03-04 02:27:57', '2026-03-04 02:27:57', 0);
INSERT INTO `operation_log` VALUES (1847, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 10, '2026-03-04 02:28:27', '2026-03-04 02:28:27', 0);
INSERT INTO `operation_log` VALUES (1848, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 02:28:57', '2026-03-04 02:28:57', 0);
INSERT INTO `operation_log` VALUES (1849, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 02:29:27', '2026-03-04 02:29:27', 0);
INSERT INTO `operation_log` VALUES (1850, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:29:57', '2026-03-04 02:29:57', 0);
INSERT INTO `operation_log` VALUES (1851, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 02:30:27', '2026-03-04 02:30:27', 0);
INSERT INTO `operation_log` VALUES (1852, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 02:30:57', '2026-03-04 02:30:57', 0);
INSERT INTO `operation_log` VALUES (1853, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 02:31:27', '2026-03-04 02:31:27', 0);
INSERT INTO `operation_log` VALUES (1854, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 9, '2026-03-04 02:31:57', '2026-03-04 02:31:57', 0);
INSERT INTO `operation_log` VALUES (1855, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:32:27', '2026-03-04 02:32:27', 0);
INSERT INTO `operation_log` VALUES (1856, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:32:57', '2026-03-04 02:32:57', 0);
INSERT INTO `operation_log` VALUES (1857, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 02:33:27', '2026-03-04 02:33:27', 0);
INSERT INTO `operation_log` VALUES (1858, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:33:57', '2026-03-04 02:33:57', 0);
INSERT INTO `operation_log` VALUES (1859, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.3', 1, NULL, 19, '2026-03-04 02:34:22', '2026-03-04 02:34:22', 0);
INSERT INTO `operation_log` VALUES (1860, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.3', 1, NULL, 20, '2026-03-04 02:34:26', '2026-03-04 02:34:26', 0);
INSERT INTO `operation_log` VALUES (1861, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:34:27', '2026-03-04 02:34:27', 0);
INSERT INTO `operation_log` VALUES (1862, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 02:34:57', '2026-03-04 02:34:57', 0);
INSERT INTO `operation_log` VALUES (1863, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 9, '2026-03-04 02:35:27', '2026-03-04 02:35:27', 0);
INSERT INTO `operation_log` VALUES (1864, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 02:35:57', '2026-03-04 02:35:57', 0);
INSERT INTO `operation_log` VALUES (1865, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 10, '2026-03-04 02:36:27', '2026-03-04 02:36:27', 0);
INSERT INTO `operation_log` VALUES (1866, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:36:57', '2026-03-04 02:36:57', 0);
INSERT INTO `operation_log` VALUES (1867, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 1, '2026-03-04 02:37:27', '2026-03-04 02:37:27', 0);
INSERT INTO `operation_log` VALUES (1868, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 02:37:57', '2026-03-04 02:37:57', 0);
INSERT INTO `operation_log` VALUES (1869, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 02:38:27', '2026-03-04 02:38:27', 0);
INSERT INTO `operation_log` VALUES (1870, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 02:38:57', '2026-03-04 02:38:57', 0);
INSERT INTO `operation_log` VALUES (1871, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:39:27', '2026-03-04 02:39:27', 0);
INSERT INTO `operation_log` VALUES (1872, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:39:57', '2026-03-04 02:39:57', 0);
INSERT INTO `operation_log` VALUES (1873, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 9, '2026-03-04 02:40:27', '2026-03-04 02:40:27', 0);
INSERT INTO `operation_log` VALUES (1874, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 02:40:57', '2026-03-04 02:40:57', 0);
INSERT INTO `operation_log` VALUES (1875, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 02:41:27', '2026-03-04 02:41:27', 0);
INSERT INTO `operation_log` VALUES (1876, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 02:41:57', '2026-03-04 02:41:57', 0);
INSERT INTO `operation_log` VALUES (1877, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 02:42:27', '2026-03-04 02:42:27', 0);
INSERT INTO `operation_log` VALUES (1878, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 02:42:57', '2026-03-04 02:42:57', 0);
INSERT INTO `operation_log` VALUES (1879, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 02:43:27', '2026-03-04 02:43:27', 0);
INSERT INTO `operation_log` VALUES (1880, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 02:43:57', '2026-03-04 02:43:57', 0);
INSERT INTO `operation_log` VALUES (1881, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 03:11:13', '2026-03-04 03:11:13', 0);
INSERT INTO `operation_log` VALUES (1882, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 03:11:15', '2026-03-04 03:11:15', 0);
INSERT INTO `operation_log` VALUES (1883, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.10.3', 1, NULL, 18, '2026-03-04 03:11:15', '2026-03-04 03:11:15', 0);
INSERT INTO `operation_log` VALUES (1884, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 28, '2026-03-04 03:11:19', '2026-03-04 03:11:19', 0);
INSERT INTO `operation_log` VALUES (1885, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.10.3', 1, NULL, 28, '2026-03-04 03:11:19', '2026-03-04 03:11:19', 0);
INSERT INTO `operation_log` VALUES (1886, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.10.3', 1, NULL, 9, '2026-03-04 03:11:28', '2026-03-04 03:11:28', 0);
INSERT INTO `operation_log` VALUES (1887, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 03:11:45', '2026-03-04 03:11:45', 0);
INSERT INTO `operation_log` VALUES (1888, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 03:12:15', '2026-03-04 03:12:15', 0);
INSERT INTO `operation_log` VALUES (1889, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 03:12:45', '2026-03-04 03:12:45', 0);
INSERT INTO `operation_log` VALUES (1890, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 9, '2026-03-04 03:13:15', '2026-03-04 03:13:15', 0);
INSERT INTO `operation_log` VALUES (1891, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 03:13:45', '2026-03-04 03:13:45', 0);
INSERT INTO `operation_log` VALUES (1892, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 4, '2026-03-04 03:14:15', '2026-03-04 03:14:15', 0);
INSERT INTO `operation_log` VALUES (1893, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 03:14:45', '2026-03-04 03:14:45', 0);
INSERT INTO `operation_log` VALUES (1894, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 03:15:15', '2026-03-04 03:15:15', 0);
INSERT INTO `operation_log` VALUES (1895, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 03:15:45', '2026-03-04 03:15:45', 0);
INSERT INTO `operation_log` VALUES (1896, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 8, '2026-03-04 03:16:15', '2026-03-04 03:16:15', 0);
INSERT INTO `operation_log` VALUES (1897, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 03:16:45', '2026-03-04 03:16:45', 0);
INSERT INTO `operation_log` VALUES (1898, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 03:17:15', '2026-03-04 03:17:15', 0);
INSERT INTO `operation_log` VALUES (1899, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 03:17:45', '2026-03-04 03:17:45', 0);
INSERT INTO `operation_log` VALUES (1900, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 7, '2026-03-04 03:18:15', '2026-03-04 03:18:15', 0);
INSERT INTO `operation_log` VALUES (1901, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 03:18:45', '2026-03-04 03:18:45', 0);
INSERT INTO `operation_log` VALUES (1902, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 03:19:46', '2026-03-04 03:19:46', 0);
INSERT INTO `operation_log` VALUES (1903, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 03:20:47', '2026-03-04 03:20:47', 0);
INSERT INTO `operation_log` VALUES (1904, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 03:21:48', '2026-03-04 03:21:48', 0);
INSERT INTO `operation_log` VALUES (1905, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 03:22:49', '2026-03-04 03:22:49', 0);
INSERT INTO `operation_log` VALUES (1906, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 10, '2026-03-04 03:23:49', '2026-03-04 03:23:49', 0);
INSERT INTO `operation_log` VALUES (1907, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 6, '2026-03-04 03:24:49', '2026-03-04 03:24:49', 0);
INSERT INTO `operation_log` VALUES (1908, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 5, '2026-03-04 03:25:49', '2026-03-04 03:25:49', 0);
INSERT INTO `operation_log` VALUES (1909, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 10, '2026-03-04 03:26:49', '2026-03-04 03:26:49', 0);
INSERT INTO `operation_log` VALUES (1910, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.10.3', 1, NULL, 3, '2026-03-04 03:27:49', '2026-03-04 03:27:49', 0);
INSERT INTO `operation_log` VALUES (1911, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 87, '2026-03-04 23:35:16', '2026-03-04 23:35:16', 0);
INSERT INTO `operation_log` VALUES (1912, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 166, '2026-03-04 23:35:24', '2026-03-04 23:35:24', 0);
INSERT INTO `operation_log` VALUES (1913, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 41, '2026-03-04 23:35:33', '2026-03-04 23:35:33', 0);
INSERT INTO `operation_log` VALUES (1914, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 50, '2026-03-04 23:35:39', '2026-03-04 23:35:39', 0);
INSERT INTO `operation_log` VALUES (1915, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 50, '2026-03-04 23:35:39', '2026-03-04 23:35:39', 0);
INSERT INTO `operation_log` VALUES (1916, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 0, NULL, 20, '2026-03-04 23:35:39', '2026-03-04 23:35:39', 0);
INSERT INTO `operation_log` VALUES (1917, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.2.11', 0, NULL, 30, '2026-03-04 23:35:39', '2026-03-04 23:35:39', 0);
INSERT INTO `operation_log` VALUES (1918, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-04]', '192.168.2.11', 1, NULL, 19, '2026-03-04 23:35:39', '2026-03-04 23:35:39', 0);
INSERT INTO `operation_log` VALUES (1919, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-04 23:35:45', '2026-03-04 23:35:45', 0);
INSERT INTO `operation_log` VALUES (1920, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 0, NULL, 5, '2026-03-04 23:35:52', '2026-03-04 23:35:52', 0);
INSERT INTO `operation_log` VALUES (1921, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-03-04 23:36:15', '2026-03-04 23:36:15', 0);
INSERT INTO `operation_log` VALUES (1922, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 10, '2026-03-04 23:36:44', '2026-03-04 23:36:44', 0);
INSERT INTO `operation_log` VALUES (1923, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 0, NULL, 2, '2026-03-04 23:36:45', '2026-03-04 23:36:45', 0);
INSERT INTO `operation_log` VALUES (1924, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-03-04 23:37:15', '2026-03-04 23:37:15', 0);
INSERT INTO `operation_log` VALUES (1925, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-03-04 23:37:45', '2026-03-04 23:37:45', 0);
INSERT INTO `operation_log` VALUES (1926, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-03-04 23:38:15', '2026-03-04 23:38:15', 0);
INSERT INTO `operation_log` VALUES (1927, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-03-04 23:38:45', '2026-03-04 23:38:45', 0);
INSERT INTO `operation_log` VALUES (1928, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-03-04 23:39:15', '2026-03-04 23:39:15', 0);
INSERT INTO `operation_log` VALUES (1929, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-03-04 23:39:45', '2026-03-04 23:39:45', 0);
INSERT INTO `operation_log` VALUES (1930, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-04 23:40:15', '2026-03-04 23:40:15', 0);
INSERT INTO `operation_log` VALUES (1931, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-04 23:41:16', '2026-03-04 23:41:16', 0);
INSERT INTO `operation_log` VALUES (1932, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-04 23:42:17', '2026-03-04 23:42:17', 0);
INSERT INTO `operation_log` VALUES (1933, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-04 23:43:18', '2026-03-04 23:43:18', 0);
INSERT INTO `operation_log` VALUES (1934, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-03-04 23:45:21', '2026-03-04 23:45:21', 0);
INSERT INTO `operation_log` VALUES (1935, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-04 23:46:21', '2026-03-04 23:46:21', 0);
INSERT INTO `operation_log` VALUES (1936, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-04 23:47:22', '2026-03-04 23:47:22', 0);
INSERT INTO `operation_log` VALUES (1937, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-04 23:48:23', '2026-03-04 23:48:23', 0);
INSERT INTO `operation_log` VALUES (1938, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 11, '2026-03-04 23:53:36', '2026-03-04 23:53:36', 0);
INSERT INTO `operation_log` VALUES (1939, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-04 23:53:36', '2026-03-04 23:53:36', 0);
INSERT INTO `operation_log` VALUES (1940, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 18, '2026-03-04 23:53:37', '2026-03-04 23:53:37', 0);
INSERT INTO `operation_log` VALUES (1941, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-03-04 23:53:42', '2026-03-04 23:53:42', 0);
INSERT INTO `operation_log` VALUES (1942, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 8, '2026-03-04 23:53:42', '2026-03-04 23:53:42', 0);
INSERT INTO `operation_log` VALUES (1943, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 132, '2026-03-04 23:53:43', '2026-03-04 23:53:43', 0);
INSERT INTO `operation_log` VALUES (1944, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-03-04 23:54:12', '2026-03-04 23:54:12', 0);
INSERT INTO `operation_log` VALUES (1945, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-03-04 23:54:42', '2026-03-04 23:54:42', 0);
INSERT INTO `operation_log` VALUES (1946, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-03-04 23:55:12', '2026-03-04 23:55:12', 0);
INSERT INTO `operation_log` VALUES (1947, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-04 23:55:42', '2026-03-04 23:55:42', 0);
INSERT INTO `operation_log` VALUES (1948, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-04 23:56:12', '2026-03-04 23:56:12', 0);
INSERT INTO `operation_log` VALUES (1949, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 21, '2026-03-04 23:56:44', '2026-03-04 23:56:44', 0);
INSERT INTO `operation_log` VALUES (1950, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 13, '2026-03-04 23:56:44', '2026-03-04 23:56:44', 0);
INSERT INTO `operation_log` VALUES (1951, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 113, '2026-03-04 23:56:54', '2026-03-04 23:56:54', 0);
INSERT INTO `operation_log` VALUES (1952, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 29, '2026-03-04 23:57:06', '2026-03-04 23:57:06', 0);
INSERT INTO `operation_log` VALUES (1953, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-03-04 23:57:14', '2026-03-04 23:57:14', 0);
INSERT INTO `operation_log` VALUES (1954, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-03-04 23:57:44', '2026-03-04 23:57:44', 0);
INSERT INTO `operation_log` VALUES (1955, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 12, '2026-03-04 23:58:14', '2026-03-04 23:58:14', 0);
INSERT INTO `operation_log` VALUES (1956, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-03-04 23:58:44', '2026-03-04 23:58:44', 0);
INSERT INTO `operation_log` VALUES (1957, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-03-04 23:59:14', '2026-03-04 23:59:14', 0);
INSERT INTO `operation_log` VALUES (1958, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-03-04 23:59:44', '2026-03-04 23:59:44', 0);
INSERT INTO `operation_log` VALUES (1959, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-03-05 00:00:14', '2026-03-05 00:00:14', 0);
INSERT INTO `operation_log` VALUES (1960, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-03-05 00:04:19', '2026-03-05 00:04:19', 0);
INSERT INTO `operation_log` VALUES (1961, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 50, '2026-03-05 00:04:31', '2026-03-05 00:04:31', 0);
INSERT INTO `operation_log` VALUES (1962, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-04]', '192.168.2.11', 1, NULL, 14, '2026-03-05 00:04:31', '2026-03-05 00:04:31', 0);
INSERT INTO `operation_log` VALUES (1963, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.2.11', 1, NULL, 118, '2026-03-05 00:04:31', '2026-03-05 00:04:31', 0);
INSERT INTO `operation_log` VALUES (1964, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '192.168.2.11', 1, NULL, 40, '2026-03-05 00:04:32', '2026-03-05 00:04:32', 0);
INSERT INTO `operation_log` VALUES (1965, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '192.168.2.11', 1, NULL, 24, '2026-03-05 00:04:32', '2026-03-05 00:04:32', 0);
INSERT INTO `operation_log` VALUES (1966, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 116, '2026-03-05 00:04:33', '2026-03-05 00:04:33', 0);
INSERT INTO `operation_log` VALUES (1967, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '192.168.2.11', 1, NULL, 116, '2026-03-05 00:04:33', '2026-03-05 00:04:33', 0);
INSERT INTO `operation_log` VALUES (1968, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-03-05 00:04:44', '2026-03-05 00:04:44', 0);
INSERT INTO `operation_log` VALUES (1969, 1, NULL, 3, '任务管理', '任务管理新增', 'POST', '/api/front/task', '[TaskDTO(id=null, taskName=论文初稿, taskDesc=, taskType=1, priority=2, status=0, deadline=null, scheduleId=null, startTime=null, endTime=null, repeatType=null, repeatEndType=null, repeatEndDate=null, repeatCount=null)]', '192.168.2.11', 1, NULL, 35, '2026-03-05 00:04:52', '2026-03-05 00:04:52', 0);
INSERT INTO `operation_log` VALUES (1970, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 40, '2026-03-05 00:04:52', '2026-03-05 00:04:52', 0);
INSERT INTO `operation_log` VALUES (1971, 1, NULL, 4, '任务管理', '任务管理修改', 'PUT', '/api/front/task', '[UpDataTaskDTO(id=8, taskName=论文初稿, taskDesc=, taskType=1, priority=2, status=0, startTime=null, endTime=null, repeatType=null, repeatEndType=null, repeatEndDate=null, repeatCount=null)]', '192.168.2.11', 1, NULL, 25, '2026-03-05 00:05:06', '2026-03-05 00:05:06', 0);
INSERT INTO `operation_log` VALUES (1972, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 28, '2026-03-05 00:05:06', '2026-03-05 00:05:06', 0);
INSERT INTO `operation_log` VALUES (1973, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:05:14', '2026-03-05 00:05:14', 0);
INSERT INTO `operation_log` VALUES (1974, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-03-05 00:05:44', '2026-03-05 00:05:44', 0);
INSERT INTO `operation_log` VALUES (1975, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:06:33', '2026-03-05 00:06:33', 0);
INSERT INTO `operation_log` VALUES (1976, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:06:59', '2026-03-05 00:06:59', 0);
INSERT INTO `operation_log` VALUES (1977, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 11, '2026-03-05 00:06:59', '2026-03-05 00:06:59', 0);
INSERT INTO `operation_log` VALUES (1978, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-03-05 00:07:33', '2026-03-05 00:07:33', 0);
INSERT INTO `operation_log` VALUES (1979, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 14, '2026-03-05 00:07:52', '2026-03-05 00:07:52', 0);
INSERT INTO `operation_log` VALUES (1980, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 7, '2026-03-05 00:08:05', '2026-03-05 00:08:05', 0);
INSERT INTO `operation_log` VALUES (1981, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 9, '2026-03-05 00:08:19', '2026-03-05 00:08:19', 0);
INSERT INTO `operation_log` VALUES (1982, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:08:19', '2026-03-05 00:08:19', 0);
INSERT INTO `operation_log` VALUES (1983, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:08:33', '2026-03-05 00:08:33', 0);
INSERT INTO `operation_log` VALUES (1984, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-03-05 00:09:33', '2026-03-05 00:09:33', 0);
INSERT INTO `operation_log` VALUES (1985, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-03-05 00:10:33', '2026-03-05 00:10:33', 0);
INSERT INTO `operation_log` VALUES (1986, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:11:38', '2026-03-05 00:11:38', 0);
INSERT INTO `operation_log` VALUES (1987, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:11:38', '2026-03-05 00:11:38', 0);
INSERT INTO `operation_log` VALUES (1988, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 11, '2026-03-05 00:11:38', '2026-03-05 00:11:38', 0);
INSERT INTO `operation_log` VALUES (1989, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 22, '2026-03-05 00:11:50', '2026-03-05 00:11:50', 0);
INSERT INTO `operation_log` VALUES (1990, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-04]', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:11:51', '2026-03-05 00:11:51', 0);
INSERT INTO `operation_log` VALUES (1991, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 6, '2026-03-05 00:11:51', '2026-03-05 00:11:51', 0);
INSERT INTO `operation_log` VALUES (1992, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.2.11', 1, NULL, 34, '2026-03-05 00:11:51', '2026-03-05 00:11:51', 0);
INSERT INTO `operation_log` VALUES (1993, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '192.168.2.11', 1, NULL, 9, '2026-03-05 00:11:51', '2026-03-05 00:11:51', 0);
INSERT INTO `operation_log` VALUES (1994, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '192.168.2.11', 1, NULL, 6, '2026-03-05 00:11:52', '2026-03-05 00:11:52', 0);
INSERT INTO `operation_log` VALUES (1995, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/6', '[6]', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:12:08', '2026-03-05 00:12:08', 0);
INSERT INTO `operation_log` VALUES (1996, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 15, '2026-03-05 00:12:08', '2026-03-05 00:12:08', 0);
INSERT INTO `operation_log` VALUES (1997, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 10, '2026-03-05 00:12:08', '2026-03-05 00:12:08', 0);
INSERT INTO `operation_log` VALUES (1998, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-03-05 00:12:38', '2026-03-05 00:12:38', 0);
INSERT INTO `operation_log` VALUES (1999, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-03-05 00:13:08', '2026-03-05 00:13:08', 0);
INSERT INTO `operation_log` VALUES (2000, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:13:38', '2026-03-05 00:13:38', 0);
INSERT INTO `operation_log` VALUES (2001, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:14:08', '2026-03-05 00:14:08', 0);
INSERT INTO `operation_log` VALUES (2002, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:14:38', '2026-03-05 00:14:38', 0);
INSERT INTO `operation_log` VALUES (2003, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:15:08', '2026-03-05 00:15:08', 0);
INSERT INTO `operation_log` VALUES (2004, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:16:09', '2026-03-05 00:16:09', 0);
INSERT INTO `operation_log` VALUES (2005, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-03-05 00:18:12', '2026-03-05 00:18:12', 0);
INSERT INTO `operation_log` VALUES (2006, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:19:01', '2026-03-05 00:19:01', 0);
INSERT INTO `operation_log` VALUES (2007, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:19:03', '2026-03-05 00:19:03', 0);
INSERT INTO `operation_log` VALUES (2008, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 67, '2026-03-05 00:19:03', '2026-03-05 00:19:03', 0);
INSERT INTO `operation_log` VALUES (2009, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 137, '2026-03-05 00:19:16', '2026-03-05 00:19:16', 0);
INSERT INTO `operation_log` VALUES (2010, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-03-05 00:19:33', '2026-03-05 00:19:33', 0);
INSERT INTO `operation_log` VALUES (2011, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-03-05 00:20:03', '2026-03-05 00:20:03', 0);
INSERT INTO `operation_log` VALUES (2012, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-03-05 00:20:33', '2026-03-05 00:20:33', 0);
INSERT INTO `operation_log` VALUES (2013, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 10, '2026-03-05 00:21:14', '2026-03-05 00:21:14', 0);
INSERT INTO `operation_log` VALUES (2014, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 31, '2026-03-05 00:21:14', '2026-03-05 00:21:14', 0);
INSERT INTO `operation_log` VALUES (2015, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/7', '[7]', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:21:18', '2026-03-05 00:21:18', 0);
INSERT INTO `operation_log` VALUES (2016, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 159, '2026-03-05 00:21:19', '2026-03-05 00:21:19', 0);
INSERT INTO `operation_log` VALUES (2017, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:21:44', '2026-03-05 00:21:44', 0);
INSERT INTO `operation_log` VALUES (2018, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:22:14', '2026-03-05 00:22:14', 0);
INSERT INTO `operation_log` VALUES (2019, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-03-05 00:22:44', '2026-03-05 00:22:44', 0);
INSERT INTO `operation_log` VALUES (2020, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:23:14', '2026-03-05 00:23:14', 0);
INSERT INTO `operation_log` VALUES (2021, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:23:44', '2026-03-05 00:23:44', 0);
INSERT INTO `operation_log` VALUES (2022, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-03-05 00:24:14', '2026-03-05 00:24:14', 0);
INSERT INTO `operation_log` VALUES (2023, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 13, '2026-03-05 00:24:35', '2026-03-05 00:24:35', 0);
INSERT INTO `operation_log` VALUES (2024, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-03-05 00:24:44', '2026-03-05 00:24:44', 0);
INSERT INTO `operation_log` VALUES (2025, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-03-05 00:25:33', '2026-03-05 00:25:33', 0);
INSERT INTO `operation_log` VALUES (2026, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-03-05 00:25:40', '2026-03-05 00:25:40', 0);
INSERT INTO `operation_log` VALUES (2027, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 18, '2026-03-05 00:25:40', '2026-03-05 00:25:40', 0);
INSERT INTO `operation_log` VALUES (2028, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/6', '[6]', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:25:43', '2026-03-05 00:25:43', 0);
INSERT INTO `operation_log` VALUES (2029, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/8', '[8]', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:25:47', '2026-03-05 00:25:47', 0);
INSERT INTO `operation_log` VALUES (2030, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/7', '[7]', '192.168.2.11', 1, NULL, 6, '2026-03-05 00:25:52', '2026-03-05 00:25:52', 0);
INSERT INTO `operation_log` VALUES (2031, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:25:58', '2026-03-05 00:25:58', 0);
INSERT INTO `operation_log` VALUES (2032, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 13, '2026-03-05 00:25:58', '2026-03-05 00:25:58', 0);
INSERT INTO `operation_log` VALUES (2033, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-03-05 00:26:28', '2026-03-05 00:26:28', 0);
INSERT INTO `operation_log` VALUES (2034, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/6', '[6]', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:26:31', '2026-03-05 00:26:31', 0);
INSERT INTO `operation_log` VALUES (2035, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:26:34', '2026-03-05 00:26:34', 0);
INSERT INTO `operation_log` VALUES (2036, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 14, '2026-03-05 00:26:34', '2026-03-05 00:26:34', 0);
INSERT INTO `operation_log` VALUES (2037, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:26:34', '2026-03-05 00:26:34', 0);
INSERT INTO `operation_log` VALUES (2038, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 10, '2026-03-05 00:26:35', '2026-03-05 00:26:35', 0);
INSERT INTO `operation_log` VALUES (2039, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:26:35', '2026-03-05 00:26:35', 0);
INSERT INTO `operation_log` VALUES (2040, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 10, '2026-03-05 00:26:35', '2026-03-05 00:26:35', 0);
INSERT INTO `operation_log` VALUES (2041, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-03-05 00:27:05', '2026-03-05 00:27:05', 0);
INSERT INTO `operation_log` VALUES (2042, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-03-05 00:27:35', '2026-03-05 00:27:35', 0);
INSERT INTO `operation_log` VALUES (2043, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:28:05', '2026-03-05 00:28:05', 0);
INSERT INTO `operation_log` VALUES (2044, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:28:35', '2026-03-05 00:28:35', 0);
INSERT INTO `operation_log` VALUES (2045, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:29:05', '2026-03-05 00:29:05', 0);
INSERT INTO `operation_log` VALUES (2046, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:29:35', '2026-03-05 00:29:35', 0);
INSERT INTO `operation_log` VALUES (2047, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-03-05 00:30:05', '2026-03-05 00:30:05', 0);
INSERT INTO `operation_log` VALUES (2048, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 13, '2026-03-05 00:32:05', '2026-03-05 00:32:05', 0);
INSERT INTO `operation_log` VALUES (2049, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-03-05 00:32:07', '2026-03-05 00:32:07', 0);
INSERT INTO `operation_log` VALUES (2050, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 49, '2026-03-05 00:32:07', '2026-03-05 00:32:07', 0);
INSERT INTO `operation_log` VALUES (2051, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/6', '[6]', '192.168.2.11', 1, NULL, 6, '2026-03-05 00:32:10', '2026-03-05 00:32:10', 0);
INSERT INTO `operation_log` VALUES (2052, 1, NULL, 4, '任务管理', '任务管理修改', 'PUT', '/api/front/task/7/status', '[7, 2]', '192.168.2.11', 1, NULL, 69, '2026-03-05 00:32:17', '2026-03-05 00:32:17', 0);
INSERT INTO `operation_log` VALUES (2053, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 16, '2026-03-05 00:32:17', '2026-03-05 00:32:17', 0);
INSERT INTO `operation_log` VALUES (2054, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/7', '[7]', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:32:20', '2026-03-05 00:32:20', 0);
INSERT INTO `operation_log` VALUES (2055, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/9', '[9]', '192.168.2.11', 1, NULL, 6, '2026-03-05 00:32:26', '2026-03-05 00:32:26', 0);
INSERT INTO `operation_log` VALUES (2056, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 11, '2026-03-05 00:32:37', '2026-03-05 00:32:37', 0);
INSERT INTO `operation_log` VALUES (2057, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/7', '[7]', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:32:55', '2026-03-05 00:32:55', 0);
INSERT INTO `operation_log` VALUES (2058, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 8, '2026-03-05 00:33:00', '2026-03-05 00:33:00', 0);
INSERT INTO `operation_log` VALUES (2059, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:33:04', '2026-03-05 00:33:04', 0);
INSERT INTO `operation_log` VALUES (2060, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 6, '2026-03-05 00:33:04', '2026-03-05 00:33:04', 0);
INSERT INTO `operation_log` VALUES (2061, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 156, '2026-03-05 00:33:06', '2026-03-05 00:33:06', 0);
INSERT INTO `operation_log` VALUES (2062, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 9, '2026-03-05 00:33:11', '2026-03-05 00:33:11', 0);
INSERT INTO `operation_log` VALUES (2063, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 39, '2026-03-05 00:33:20', '2026-03-05 00:33:20', 0);
INSERT INTO `operation_log` VALUES (2064, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:33:34', '2026-03-05 00:33:34', 0);
INSERT INTO `operation_log` VALUES (2065, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:34:04', '2026-03-05 00:34:04', 0);
INSERT INTO `operation_log` VALUES (2066, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '192.168.2.11', 1, NULL, 29, '2026-03-05 00:34:29', '2026-03-05 00:34:29', 0);
INSERT INTO `operation_log` VALUES (2067, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:34:34', '2026-03-05 00:34:34', 0);
INSERT INTO `operation_log` VALUES (2068, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:35:04', '2026-03-05 00:35:04', 0);
INSERT INTO `operation_log` VALUES (2069, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-03-05 00:35:34', '2026-03-05 00:35:34', 0);
INSERT INTO `operation_log` VALUES (2070, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:36:04', '2026-03-05 00:36:04', 0);
INSERT INTO `operation_log` VALUES (2071, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:36:34', '2026-03-05 00:36:34', 0);
INSERT INTO `operation_log` VALUES (2072, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:37:33', '2026-03-05 00:37:33', 0);
INSERT INTO `operation_log` VALUES (2073, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-03-05 00:38:27', '2026-03-05 00:38:27', 0);
INSERT INTO `operation_log` VALUES (2074, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:38:34', '2026-03-05 00:38:34', 0);
INSERT INTO `operation_log` VALUES (2075, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:39:04', '2026-03-05 00:39:04', 0);
INSERT INTO `operation_log` VALUES (2076, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:39:08', '2026-03-05 00:39:08', 0);
INSERT INTO `operation_log` VALUES (2077, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 10, '2026-03-05 00:39:08', '2026-03-05 00:39:08', 0);
INSERT INTO `operation_log` VALUES (2078, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 8, '2026-03-05 00:39:16', '2026-03-05 00:39:16', 0);
INSERT INTO `operation_log` VALUES (2079, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:39:17', '2026-03-05 00:39:17', 0);
INSERT INTO `operation_log` VALUES (2080, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 8, '2026-03-05 00:39:17', '2026-03-05 00:39:17', 0);
INSERT INTO `operation_log` VALUES (2081, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 2, '2026-03-05 00:39:17', '2026-03-05 00:39:17', 0);
INSERT INTO `operation_log` VALUES (2082, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 7, '2026-03-05 00:39:17', '2026-03-05 00:39:17', 0);
INSERT INTO `operation_log` VALUES (2083, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:39:18', '2026-03-05 00:39:18', 0);
INSERT INTO `operation_log` VALUES (2084, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 10, '2026-03-05 00:39:18', '2026-03-05 00:39:18', 0);
INSERT INTO `operation_log` VALUES (2085, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 14, '2026-03-05 00:39:21', '2026-03-05 00:39:21', 0);
INSERT INTO `operation_log` VALUES (2086, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:39:22', '2026-03-05 00:39:22', 0);
INSERT INTO `operation_log` VALUES (2087, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-04]', '192.168.2.11', 1, NULL, 6, '2026-03-05 00:39:22', '2026-03-05 00:39:22', 0);
INSERT INTO `operation_log` VALUES (2088, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.2.11', 1, NULL, 39, '2026-03-05 00:39:22', '2026-03-05 00:39:22', 0);
INSERT INTO `operation_log` VALUES (2089, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '192.168.2.11', 1, NULL, 11, '2026-03-05 00:39:22', '2026-03-05 00:39:22', 0);
INSERT INTO `operation_log` VALUES (2090, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '192.168.2.11', 1, NULL, 6, '2026-03-05 00:39:22', '2026-03-05 00:39:22', 0);
INSERT INTO `operation_log` VALUES (2091, 1, NULL, 3, '日程管理', '日程管理查询', 'POST', '/api/front/schedule/list', '[1, 10, ScheduleQueryDTO(title=, userId=null, scheduleDateBegin=null, scheduleDateEnd=null, reminder=null)]', '192.168.2.11', 1, NULL, 14, '2026-03-05 00:39:31', '2026-03-05 00:39:31', 0);
INSERT INTO `operation_log` VALUES (2092, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:39:46', '2026-03-05 00:39:46', 0);
INSERT INTO `operation_log` VALUES (2093, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:39:48', '2026-03-05 00:39:48', 0);
INSERT INTO `operation_log` VALUES (2094, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:40:18', '2026-03-05 00:40:18', 0);
INSERT INTO `operation_log` VALUES (2095, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:40:48', '2026-03-05 00:40:48', 0);
INSERT INTO `operation_log` VALUES (2096, 1, NULL, 4, '任务管理', '任务管理修改', 'PUT', '/api/front/task', '[UpDataTaskDTO(id=8, taskName=论文初稿, taskDesc=, taskType=1, priority=2, status=0, startTime=null, endTime=null, repeatType=null, repeatEndType=null, repeatEndDate=null, repeatCount=null)]', '192.168.2.11', 1, NULL, 26, '2026-03-05 00:40:51', '2026-03-05 00:40:51', 0);
INSERT INTO `operation_log` VALUES (2097, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 22, '2026-03-05 00:40:51', '2026-03-05 00:40:51', 0);
INSERT INTO `operation_log` VALUES (2098, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:40:54', '2026-03-05 00:40:54', 0);
INSERT INTO `operation_log` VALUES (2099, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 8, '2026-03-05 00:40:54', '2026-03-05 00:40:54', 0);
INSERT INTO `operation_log` VALUES (2100, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:40:58', '2026-03-05 00:40:58', 0);
INSERT INTO `operation_log` VALUES (2101, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 9, '2026-03-05 00:40:58', '2026-03-05 00:40:58', 0);
INSERT INTO `operation_log` VALUES (2102, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:40:59', '2026-03-05 00:40:59', 0);
INSERT INTO `operation_log` VALUES (2103, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-04]', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:40:59', '2026-03-05 00:40:59', 0);
INSERT INTO `operation_log` VALUES (2104, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '192.168.2.11', 1, NULL, 13, '2026-03-05 00:40:59', '2026-03-05 00:40:59', 0);
INSERT INTO `operation_log` VALUES (2105, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '192.168.2.11', 1, NULL, 2, '2026-03-05 00:40:59', '2026-03-05 00:40:59', 0);
INSERT INTO `operation_log` VALUES (2106, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '192.168.2.11', 1, NULL, 2, '2026-03-05 00:40:59', '2026-03-05 00:40:59', 0);
INSERT INTO `operation_log` VALUES (2107, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 9, '2026-03-05 00:40:59', '2026-03-05 00:40:59', 0);
INSERT INTO `operation_log` VALUES (2108, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:41:01', '2026-03-05 00:41:01', 0);
INSERT INTO `operation_log` VALUES (2109, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 11, '2026-03-05 00:41:01', '2026-03-05 00:41:01', 0);
INSERT INTO `operation_log` VALUES (2110, 1, NULL, 4, '任务管理', '任务管理修改', 'PUT', '/api/front/task', '[UpDataTaskDTO(id=8, taskName=论文初稿, taskDesc=, taskType=1, priority=2, status=0, startTime=null, endTime=null, repeatType=null, repeatEndType=null, repeatEndDate=null, repeatCount=null)]', '192.168.2.11', 1, NULL, 51, '2026-03-05 00:41:26', '2026-03-05 00:41:26', 0);
INSERT INTO `operation_log` VALUES (2111, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 14, '2026-03-05 00:41:26', '2026-03-05 00:41:26', 0);
INSERT INTO `operation_log` VALUES (2112, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:41:29', '2026-03-05 00:41:29', 0);
INSERT INTO `operation_log` VALUES (2113, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 11, '2026-03-05 00:41:29', '2026-03-05 00:41:29', 0);
INSERT INTO `operation_log` VALUES (2114, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:41:59', '2026-03-05 00:41:59', 0);
INSERT INTO `operation_log` VALUES (2115, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:42:29', '2026-03-05 00:42:29', 0);
INSERT INTO `operation_log` VALUES (2116, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:42:59', '2026-03-05 00:42:59', 0);
INSERT INTO `operation_log` VALUES (2117, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:43:00', '2026-03-05 00:43:00', 0);
INSERT INTO `operation_log` VALUES (2118, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 8, '2026-03-05 00:43:00', '2026-03-05 00:43:00', 0);
INSERT INTO `operation_log` VALUES (2119, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:43:30', '2026-03-05 00:43:30', 0);
INSERT INTO `operation_log` VALUES (2120, 1, NULL, 4, '任务管理', '任务管理修改', 'PUT', '/api/front/task', '[UpDataTaskDTO(id=8, taskName=论文初稿, taskDesc=, taskType=1, priority=2, status=0, startTime=null, endTime=null, repeatType=null, repeatEndType=null, repeatEndDate=null, repeatCount=null)]', '192.168.2.11', 1, NULL, 17, '2026-03-05 00:43:30', '2026-03-05 00:43:30', 0);
INSERT INTO `operation_log` VALUES (2121, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 17, '2026-03-05 00:43:30', '2026-03-05 00:43:30', 0);
INSERT INTO `operation_log` VALUES (2122, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 6, '2026-03-05 00:44:00', '2026-03-05 00:44:00', 0);
INSERT INTO `operation_log` VALUES (2123, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:44:30', '2026-03-05 00:44:30', 0);
INSERT INTO `operation_log` VALUES (2124, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:45:00', '2026-03-05 00:45:00', 0);
INSERT INTO `operation_log` VALUES (2125, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 8, '2026-03-05 00:45:30', '2026-03-05 00:45:30', 0);
INSERT INTO `operation_log` VALUES (2126, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 20, '2026-03-05 00:46:00', '2026-03-05 00:46:00', 0);
INSERT INTO `operation_log` VALUES (2127, 1, NULL, 4, '任务管理', '任务管理修改', 'PUT', '/api/front/task', '[UpDataTaskDTO(id=8, taskName=论文初稿, taskDesc=, taskType=1, priority=2, status=0, deadline=null, startTime=null, endTime=null, repeatType=null, repeatEndType=null, repeatEndDate=null, repeatCount=null)]', '192.168.2.11', 1, NULL, 77, '2026-03-05 00:46:00', '2026-03-05 00:46:00', 0);
INSERT INTO `operation_log` VALUES (2128, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 141, '2026-03-05 00:46:01', '2026-03-05 00:46:01', 0);
INSERT INTO `operation_log` VALUES (2129, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:46:03', '2026-03-05 00:46:03', 0);
INSERT INTO `operation_log` VALUES (2130, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 18, '2026-03-05 00:46:03', '2026-03-05 00:46:03', 0);
INSERT INTO `operation_log` VALUES (2131, 1, NULL, 4, '任务管理', '任务管理修改', 'PUT', '/api/front/task', '[UpDataTaskDTO(id=8, taskName=论文初稿1, taskDesc=, taskType=1, priority=2, status=0, deadline=null, startTime=null, endTime=null, repeatType=null, repeatEndType=null, repeatEndDate=null, repeatCount=null)]', '192.168.2.11', 1, NULL, 28, '2026-03-05 00:46:13', '2026-03-05 00:46:13', 0);
INSERT INTO `operation_log` VALUES (2132, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '192.168.2.11', 1, NULL, 19, '2026-03-05 00:46:13', '2026-03-05 00:46:13', 0);
INSERT INTO `operation_log` VALUES (2133, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 11, '2026-03-05 00:46:34', '2026-03-05 00:46:34', 0);
INSERT INTO `operation_log` VALUES (2134, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 3, '2026-03-05 00:47:03', '2026-03-05 00:47:03', 0);
INSERT INTO `operation_log` VALUES (2135, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 43, '2026-03-05 00:47:11', '2026-03-05 00:47:11', 0);
INSERT INTO `operation_log` VALUES (2136, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 4, '2026-03-05 00:47:11', '2026-03-05 00:47:11', 0);
INSERT INTO `operation_log` VALUES (2137, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '192.168.2.11', 1, NULL, 17, '2026-03-05 00:47:11', '2026-03-05 00:47:11', 0);
INSERT INTO `operation_log` VALUES (2138, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 9, '2026-03-05 00:47:42', '2026-03-05 00:47:42', 0);
INSERT INTO `operation_log` VALUES (2139, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 12, '2026-03-05 00:48:12', '2026-03-05 00:48:12', 0);
INSERT INTO `operation_log` VALUES (2140, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 7, '2026-03-05 00:48:42', '2026-03-05 00:48:42', 0);
INSERT INTO `operation_log` VALUES (2141, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '192.168.2.11', 1, NULL, 5, '2026-03-05 00:49:12', '2026-03-05 00:49:12', 0);
INSERT INTO `operation_log` VALUES (2142, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 7, '2026-03-05 09:21:47', '2026-03-05 09:21:47', 0);
INSERT INTO `operation_log` VALUES (2143, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 14, '2026-03-05 09:21:48', '2026-03-05 09:21:48', 0);
INSERT INTO `operation_log` VALUES (2144, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '172.31.128.1', 1, NULL, 65, '2026-03-05 09:22:15', '2026-03-05 09:22:15', 0);
INSERT INTO `operation_log` VALUES (2145, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:22:15', '2026-03-05 09:22:15', 0);
INSERT INTO `operation_log` VALUES (2146, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:22:17', '2026-03-05 09:22:17', 0);
INSERT INTO `operation_log` VALUES (2147, 1, NULL, 4, '系统', '系统操作', 'PUT', '/api/front/notifications/8/read', '[8]', '172.31.128.1', 1, NULL, 84, '2026-03-05 09:22:25', '2026-03-05 09:22:25', 0);
INSERT INTO `operation_log` VALUES (2148, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:22:25', '2026-03-05 09:22:25', 0);
INSERT INTO `operation_log` VALUES (2149, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:22:29', '2026-03-05 09:22:29', 0);
INSERT INTO `operation_log` VALUES (2150, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/page', '[1, 10, null, null]', '172.31.128.1', 1, NULL, 7, '2026-03-05 09:22:30', '2026-03-05 09:22:30', 0);
INSERT INTO `operation_log` VALUES (2151, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:22:30', '2026-03-05 09:22:30', 0);
INSERT INTO `operation_log` VALUES (2152, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:22:36', '2026-03-05 09:22:36', 0);
INSERT INTO `operation_log` VALUES (2153, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:23:00', '2026-03-05 09:23:00', 0);
INSERT INTO `operation_log` VALUES (2154, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:23:30', '2026-03-05 09:23:30', 0);
INSERT INTO `operation_log` VALUES (2155, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:24:00', '2026-03-05 09:24:00', 0);
INSERT INTO `operation_log` VALUES (2156, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:24:30', '2026-03-05 09:24:30', 0);
INSERT INTO `operation_log` VALUES (2157, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:25:00', '2026-03-05 09:25:00', 0);
INSERT INTO `operation_log` VALUES (2158, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:25:30', '2026-03-05 09:25:30', 0);
INSERT INTO `operation_log` VALUES (2159, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:26:00', '2026-03-05 09:26:00', 0);
INSERT INTO `operation_log` VALUES (2160, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 09:26:30', '2026-03-05 09:26:30', 0);
INSERT INTO `operation_log` VALUES (2161, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 09:26:46', '2026-03-05 09:26:46', 0);
INSERT INTO `operation_log` VALUES (2162, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 11, '2026-03-05 09:26:46', '2026-03-05 09:26:46', 0);
INSERT INTO `operation_log` VALUES (2163, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 09:27:00', '2026-03-05 09:27:00', 0);
INSERT INTO `operation_log` VALUES (2164, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:27:32', '2026-03-05 09:27:32', 0);
INSERT INTO `operation_log` VALUES (2165, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:28:00', '2026-03-05 09:28:00', 0);
INSERT INTO `operation_log` VALUES (2166, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:28:30', '2026-03-05 09:28:30', 0);
INSERT INTO `operation_log` VALUES (2167, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:29:00', '2026-03-05 09:29:00', 0);
INSERT INTO `operation_log` VALUES (2168, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:29:32', '2026-03-05 09:29:32', 0);
INSERT INTO `operation_log` VALUES (2169, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:30:32', '2026-03-05 09:30:32', 0);
INSERT INTO `operation_log` VALUES (2170, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:30:52', '2026-03-05 09:30:52', 0);
INSERT INTO `operation_log` VALUES (2171, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 09:30:52', '2026-03-05 09:30:52', 0);
INSERT INTO `operation_log` VALUES (2172, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:31:16', '2026-03-05 09:31:16', 0);
INSERT INTO `operation_log` VALUES (2173, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:31:19', '2026-03-05 09:31:19', 0);
INSERT INTO `operation_log` VALUES (2174, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:31:22', '2026-03-05 09:31:22', 0);
INSERT INTO `operation_log` VALUES (2175, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '172.31.128.1', 1, NULL, 8, '2026-03-05 09:31:23', '2026-03-05 09:31:23', 0);
INSERT INTO `operation_log` VALUES (2176, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:31:52', '2026-03-05 09:31:52', 0);
INSERT INTO `operation_log` VALUES (2177, 1, NULL, 4, '任务管理', '任务管理修改', 'PUT', '/api/front/task', '[UpDataTaskDTO(id=8, taskName=论文初稿1, taskDesc=, taskType=1, priority=2, status=0, deadline=2026-03-05T15:31:51, startTime=null, endTime=null, repeatType=null, repeatEndType=null, repeatEndDate=null, repeatCount=null)]', '172.31.128.1', 1, NULL, 133, '2026-03-05 09:32:04', '2026-03-05 09:32:04', 0);
INSERT INTO `operation_log` VALUES (2178, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '172.31.128.1', 1, NULL, 6, '2026-03-05 09:32:04', '2026-03-05 09:32:04', 0);
INSERT INTO `operation_log` VALUES (2179, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:32:08', '2026-03-05 09:32:08', 0);
INSERT INTO `operation_log` VALUES (2180, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:32:08', '2026-03-05 09:32:08', 0);
INSERT INTO `operation_log` VALUES (2181, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '172.31.128.1', 1, NULL, 4, '2026-03-05 09:32:16', '2026-03-05 09:32:16', 0);
INSERT INTO `operation_log` VALUES (2182, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 09:32:19', '2026-03-05 09:32:19', 0);
INSERT INTO `operation_log` VALUES (2183, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '172.31.128.1', 1, NULL, 7, '2026-03-05 09:32:19', '2026-03-05 09:32:19', 0);
INSERT INTO `operation_log` VALUES (2184, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:32:20', '2026-03-05 09:32:20', 0);
INSERT INTO `operation_log` VALUES (2185, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:32:23', '2026-03-05 09:32:23', 0);
INSERT INTO `operation_log` VALUES (2186, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 09:32:23', '2026-03-05 09:32:23', 0);
INSERT INTO `operation_log` VALUES (2187, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:32:53', '2026-03-05 09:32:53', 0);
INSERT INTO `operation_log` VALUES (2188, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:32:54', '2026-03-05 09:32:54', 0);
INSERT INTO `operation_log` VALUES (2189, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-05]', '172.31.128.1', 1, NULL, 6, '2026-03-05 09:32:54', '2026-03-05 09:32:54', 0);
INSERT INTO `operation_log` VALUES (2190, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '172.31.128.1', 1, NULL, 26, '2026-03-05 09:32:54', '2026-03-05 09:32:54', 0);
INSERT INTO `operation_log` VALUES (2191, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:32:54', '2026-03-05 09:32:54', 0);
INSERT INTO `operation_log` VALUES (2192, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 1, NULL, 18, '2026-03-05 09:32:54', '2026-03-05 09:32:54', 0);
INSERT INTO `operation_log` VALUES (2193, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:33:16', '2026-03-05 09:33:16', 0);
INSERT INTO `operation_log` VALUES (2194, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/8', '[8]', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:33:18', '2026-03-05 09:33:18', 0);
INSERT INTO `operation_log` VALUES (2195, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:33:23', '2026-03-05 09:33:23', 0);
INSERT INTO `operation_log` VALUES (2196, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 11, '2026-03-05 09:33:32', '2026-03-05 09:33:32', 0);
INSERT INTO `operation_log` VALUES (2197, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 25, '2026-03-05 09:33:32', '2026-03-05 09:33:32', 0);
INSERT INTO `operation_log` VALUES (2198, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[9]', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:33:34', '2026-03-05 09:33:34', 0);
INSERT INTO `operation_log` VALUES (2199, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[9, 1, 100]', '172.31.128.1', 1, NULL, 18, '2026-03-05 09:33:34', '2026-03-05 09:33:34', 0);
INSERT INTO `operation_log` VALUES (2200, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[9]', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:33:34', '2026-03-05 09:33:34', 0);
INSERT INTO `operation_log` VALUES (2201, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:33:36', '2026-03-05 09:33:36', 0);
INSERT INTO `operation_log` VALUES (2202, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 4, '2026-03-05 09:33:36', '2026-03-05 09:33:36', 0);
INSERT INTO `operation_log` VALUES (2203, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 4, '2026-03-05 09:33:36', '2026-03-05 09:33:36', 0);
INSERT INTO `operation_log` VALUES (2204, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:33:37', '2026-03-05 09:33:37', 0);
INSERT INTO `operation_log` VALUES (2205, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:33:37', '2026-03-05 09:33:37', 0);
INSERT INTO `operation_log` VALUES (2206, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 4, '2026-03-05 09:33:37', '2026-03-05 09:33:37', 0);
INSERT INTO `operation_log` VALUES (2207, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[9]', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:33:39', '2026-03-05 09:33:39', 0);
INSERT INTO `operation_log` VALUES (2208, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[9, 1, 100]', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:33:39', '2026-03-05 09:33:39', 0);
INSERT INTO `operation_log` VALUES (2209, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[9]', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:33:39', '2026-03-05 09:33:39', 0);
INSERT INTO `operation_log` VALUES (2210, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[9, 1, 100]', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:33:39', '2026-03-05 09:33:39', 0);
INSERT INTO `operation_log` VALUES (2211, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[9]', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:33:40', '2026-03-05 09:33:40', 0);
INSERT INTO `operation_log` VALUES (2212, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[8]', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:33:40', '2026-03-05 09:33:40', 0);
INSERT INTO `operation_log` VALUES (2213, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[8, 1, 100]', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:33:40', '2026-03-05 09:33:40', 0);
INSERT INTO `operation_log` VALUES (2214, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[8]', '172.31.128.1', 1, NULL, 0, '2026-03-05 09:33:41', '2026-03-05 09:33:41', 0);
INSERT INTO `operation_log` VALUES (2215, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[7]', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:33:41', '2026-03-05 09:33:41', 0);
INSERT INTO `operation_log` VALUES (2216, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[7, 1, 100]', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:33:41', '2026-03-05 09:33:41', 0);
INSERT INTO `operation_log` VALUES (2217, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[7]', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:33:41', '2026-03-05 09:33:41', 0);
INSERT INTO `operation_log` VALUES (2218, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[6]', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:33:43', '2026-03-05 09:33:43', 0);
INSERT INTO `operation_log` VALUES (2219, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[6, 1, 100]', '172.31.128.1', 1, NULL, 4, '2026-03-05 09:33:43', '2026-03-05 09:33:43', 0);
INSERT INTO `operation_log` VALUES (2220, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[6]', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:33:43', '2026-03-05 09:33:43', 0);
INSERT INTO `operation_log` VALUES (2221, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[7]', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:33:53', '2026-03-05 09:33:53', 0);
INSERT INTO `operation_log` VALUES (2222, 1, NULL, 6, '知识库', '知识库查询', 'GET', '/api/front/notes', '[7, 1, 100]', '172.31.128.1', 1, NULL, 4, '2026-03-05 09:33:53', '2026-03-05 09:33:53', 0);
INSERT INTO `operation_log` VALUES (2223, 1, NULL, 6, '知识库', '知识库操作', 'GET', '/api/front/notes/6', '[6]', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:33:57', '2026-03-05 09:33:57', 0);
INSERT INTO `operation_log` VALUES (2224, 1, NULL, 6, '知识库', '知识库操作', 'GET', '/api/front/notes/6', '[6]', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:33:57', '2026-03-05 09:33:57', 0);
INSERT INTO `operation_log` VALUES (2225, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:34:07', '2026-03-05 09:34:07', 0);
INSERT INTO `operation_log` VALUES (2226, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:34:38', '2026-03-05 09:34:38', 0);
INSERT INTO `operation_log` VALUES (2227, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:35:07', '2026-03-05 09:35:07', 0);
INSERT INTO `operation_log` VALUES (2228, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 13, '2026-03-05 09:35:38', '2026-03-05 09:35:38', 0);
INSERT INTO `operation_log` VALUES (2229, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:36:07', '2026-03-05 09:36:07', 0);
INSERT INTO `operation_log` VALUES (2230, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:36:38', '2026-03-05 09:36:38', 0);
INSERT INTO `operation_log` VALUES (2231, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:37:07', '2026-03-05 09:37:07', 0);
INSERT INTO `operation_log` VALUES (2232, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:37:38', '2026-03-05 09:37:38', 0);
INSERT INTO `operation_log` VALUES (2233, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:38:07', '2026-03-05 09:38:07', 0);
INSERT INTO `operation_log` VALUES (2234, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:38:38', '2026-03-05 09:38:38', 0);
INSERT INTO `operation_log` VALUES (2235, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:39:07', '2026-03-05 09:39:07', 0);
INSERT INTO `operation_log` VALUES (2236, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:39:38', '2026-03-05 09:39:38', 0);
INSERT INTO `operation_log` VALUES (2237, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:40:07', '2026-03-05 09:40:07', 0);
INSERT INTO `operation_log` VALUES (2238, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:40:38', '2026-03-05 09:40:38', 0);
INSERT INTO `operation_log` VALUES (2239, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:41:07', '2026-03-05 09:41:07', 0);
INSERT INTO `operation_log` VALUES (2240, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:41:38', '2026-03-05 09:41:38', 0);
INSERT INTO `operation_log` VALUES (2241, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:42:07', '2026-03-05 09:42:07', 0);
INSERT INTO `operation_log` VALUES (2242, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:42:38', '2026-03-05 09:42:38', 0);
INSERT INTO `operation_log` VALUES (2243, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:43:08', '2026-03-05 09:43:08', 0);
INSERT INTO `operation_log` VALUES (2244, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:44:09', '2026-03-05 09:44:09', 0);
INSERT INTO `operation_log` VALUES (2245, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:45:10', '2026-03-05 09:45:10', 0);
INSERT INTO `operation_log` VALUES (2246, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:45:56', '2026-03-05 09:45:56', 0);
INSERT INTO `operation_log` VALUES (2247, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:46:01', '2026-03-05 09:46:01', 0);
INSERT INTO `operation_log` VALUES (2248, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:46:04', '2026-03-05 09:46:04', 0);
INSERT INTO `operation_log` VALUES (2249, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:46:04', '2026-03-05 09:46:04', 0);
INSERT INTO `operation_log` VALUES (2250, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:46:15', '2026-03-05 09:46:15', 0);
INSERT INTO `operation_log` VALUES (2251, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-05]', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:46:15', '2026-03-05 09:46:15', 0);
INSERT INTO `operation_log` VALUES (2252, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 09:46:15', '2026-03-05 09:46:15', 0);
INSERT INTO `operation_log` VALUES (2253, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 11, '2026-03-05 09:46:15', '2026-03-05 09:46:15', 0);
INSERT INTO `operation_log` VALUES (2254, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:46:15', '2026-03-05 09:46:15', 0);
INSERT INTO `operation_log` VALUES (2255, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:46:35', '2026-03-05 09:46:35', 0);
INSERT INTO `operation_log` VALUES (2256, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:47:05', '2026-03-05 09:47:05', 0);
INSERT INTO `operation_log` VALUES (2257, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:47:35', '2026-03-05 09:47:35', 0);
INSERT INTO `operation_log` VALUES (2258, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:48:05', '2026-03-05 09:48:05', 0);
INSERT INTO `operation_log` VALUES (2259, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:48:35', '2026-03-05 09:48:35', 0);
INSERT INTO `operation_log` VALUES (2260, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:49:05', '2026-03-05 09:49:05', 0);
INSERT INTO `operation_log` VALUES (2261, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercise-types', '', '172.31.128.1', 1, NULL, 13, '2026-03-05 09:49:29', '2026-03-05 09:49:29', 0);
INSERT INTO `operation_log` VALUES (2262, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/total-duration', '[null, null]', '172.31.128.1', 1, NULL, 4, '2026-03-05 09:49:29', '2026-03-05 09:49:29', 0);
INSERT INTO `operation_log` VALUES (2263, 1, NULL, 3, '健康追踪', '健康追踪查询', 'POST', '/api/front/health/exercises/page', '[1, 10, null, null, null]', '172.31.128.1', 1, NULL, 8, '2026-03-05 09:49:29', '2026-03-05 09:49:29', 0);
INSERT INTO `operation_log` VALUES (2264, 1, NULL, 6, '健康追踪', '健康追踪查询', 'GET', '/api/front/health/exercises/total-calories', '[null, null]', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:49:29', '2026-03-05 09:49:29', 0);
INSERT INTO `operation_log` VALUES (2265, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:49:34', '2026-03-05 09:49:34', 0);
INSERT INTO `operation_log` VALUES (2266, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '172.31.128.1', 1, NULL, 4, '2026-03-05 09:49:36', '2026-03-05 09:49:36', 0);
INSERT INTO `operation_log` VALUES (2267, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:49:36', '2026-03-05 09:49:36', 0);
INSERT INTO `operation_log` VALUES (2268, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:49:37', '2026-03-05 09:49:37', 0);
INSERT INTO `operation_log` VALUES (2269, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:49:37', '2026-03-05 09:49:37', 0);
INSERT INTO `operation_log` VALUES (2270, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:50:04', '2026-03-05 09:50:04', 0);
INSERT INTO `operation_log` VALUES (2271, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:50:35', '2026-03-05 09:50:35', 0);
INSERT INTO `operation_log` VALUES (2272, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:51:05', '2026-03-05 09:51:05', 0);
INSERT INTO `operation_log` VALUES (2273, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:52:06', '2026-03-05 09:52:06', 0);
INSERT INTO `operation_log` VALUES (2274, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:52:18', '2026-03-05 09:52:18', 0);
INSERT INTO `operation_log` VALUES (2275, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:52:18', '2026-03-05 09:52:18', 0);
INSERT INTO `operation_log` VALUES (2276, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '172.31.128.1', 1, NULL, 3, '2026-03-05 09:52:18', '2026-03-05 09:52:18', 0);
INSERT INTO `operation_log` VALUES (2277, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:52:18', '2026-03-05 09:52:18', 0);
INSERT INTO `operation_log` VALUES (2278, 1, NULL, 3, '财务管理', '财务管理查询', 'POST', '/api/front/finance/records/page', '[1, 10, FinanceRecordQueryDTO(accountId=null, categoryId=null, recordType=null, startDate=null, endDate=null)]', '172.31.128.1', 1, NULL, 5, '2026-03-05 09:52:18', '2026-03-05 09:52:18', 0);
INSERT INTO `operation_log` VALUES (2279, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:52:18', '2026-03-05 09:52:18', 0);
INSERT INTO `operation_log` VALUES (2280, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:52:18', '2026-03-05 09:52:18', 0);
INSERT INTO `operation_log` VALUES (2281, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 1, NULL, 0, '2026-03-05 09:52:18', '2026-03-05 09:52:18', 0);
INSERT INTO `operation_log` VALUES (2282, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:52:34', '2026-03-05 09:52:34', 0);
INSERT INTO `operation_log` VALUES (2283, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:53:05', '2026-03-05 09:53:05', 0);
INSERT INTO `operation_log` VALUES (2284, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:53:34', '2026-03-05 09:53:34', 0);
INSERT INTO `operation_log` VALUES (2285, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:54:04', '2026-03-05 09:54:04', 0);
INSERT INTO `operation_log` VALUES (2286, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:54:35', '2026-03-05 09:54:35', 0);
INSERT INTO `operation_log` VALUES (2287, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:55:05', '2026-03-05 09:55:05', 0);
INSERT INTO `operation_log` VALUES (2288, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:56:06', '2026-03-05 09:56:06', 0);
INSERT INTO `operation_log` VALUES (2289, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:57:07', '2026-03-05 09:57:07', 0);
INSERT INTO `operation_log` VALUES (2290, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 09:58:08', '2026-03-05 09:58:08', 0);
INSERT INTO `operation_log` VALUES (2291, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 09:59:09', '2026-03-05 09:59:09', 0);
INSERT INTO `operation_log` VALUES (2292, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:00:10', '2026-03-05 10:00:10', 0);
INSERT INTO `operation_log` VALUES (2293, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:01:11', '2026-03-05 10:01:11', 0);
INSERT INTO `operation_log` VALUES (2294, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:02:12', '2026-03-05 10:02:12', 0);
INSERT INTO `operation_log` VALUES (2295, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:03:13', '2026-03-05 10:03:13', 0);
INSERT INTO `operation_log` VALUES (2296, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:04:14', '2026-03-05 10:04:14', 0);
INSERT INTO `operation_log` VALUES (2297, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:05:15', '2026-03-05 10:05:15', 0);
INSERT INTO `operation_log` VALUES (2298, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:06:16', '2026-03-05 10:06:16', 0);
INSERT INTO `operation_log` VALUES (2299, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:07:17', '2026-03-05 10:07:17', 0);
INSERT INTO `operation_log` VALUES (2300, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 0, '2026-03-05 10:08:18', '2026-03-05 10:08:18', 0);
INSERT INTO `operation_log` VALUES (2301, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:09:19', '2026-03-05 10:09:19', 0);
INSERT INTO `operation_log` VALUES (2302, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 16, '2026-03-05 10:14:26', '2026-03-05 10:14:26', 0);
INSERT INTO `operation_log` VALUES (2303, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 27, '2026-03-05 10:14:31', '2026-03-05 10:14:31', 0);
INSERT INTO `operation_log` VALUES (2304, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:14:56', '2026-03-05 10:14:56', 0);
INSERT INTO `operation_log` VALUES (2305, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:15:26', '2026-03-05 10:15:26', 0);
INSERT INTO `operation_log` VALUES (2306, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 10:15:56', '2026-03-05 10:15:56', 0);
INSERT INTO `operation_log` VALUES (2307, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:16:26', '2026-03-05 10:16:26', 0);
INSERT INTO `operation_log` VALUES (2308, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:16:56', '2026-03-05 10:16:56', 0);
INSERT INTO `operation_log` VALUES (2309, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:17:26', '2026-03-05 10:17:26', 0);
INSERT INTO `operation_log` VALUES (2310, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:17:56', '2026-03-05 10:17:56', 0);
INSERT INTO `operation_log` VALUES (2311, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:18:32', '2026-03-05 10:18:32', 0);
INSERT INTO `operation_log` VALUES (2312, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:19:32', '2026-03-05 10:19:32', 0);
INSERT INTO `operation_log` VALUES (2313, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:20:32', '2026-03-05 10:20:32', 0);
INSERT INTO `operation_log` VALUES (2314, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 10:21:32', '2026-03-05 10:21:32', 0);
INSERT INTO `operation_log` VALUES (2315, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 10:22:32', '2026-03-05 10:22:32', 0);
INSERT INTO `operation_log` VALUES (2316, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 10:23:32', '2026-03-05 10:23:32', 0);
INSERT INTO `operation_log` VALUES (2317, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 10:23:38', '2026-03-05 10:23:38', 0);
INSERT INTO `operation_log` VALUES (2318, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 22, '2026-03-05 10:23:39', '2026-03-05 10:23:39', 0);
INSERT INTO `operation_log` VALUES (2319, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 10:24:08', '2026-03-05 10:24:08', 0);
INSERT INTO `operation_log` VALUES (2320, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:24:39', '2026-03-05 10:24:39', 0);
INSERT INTO `operation_log` VALUES (2321, 1, NULL, 3, '财务管理', '财务管理新增', 'POST', '/api/front/finance/records', '[FinanceRecordCreateDTO(accountId=3, categoryId=null, recordType=2, amount=5, recordDate=2026-03-05, remark=早餐)]', '172.31.128.1', 0, '\r\n### Error updating database.  Cause: java.sql.SQLException: Field \'category_id\' doesn\'t have a default value\r\n### The error may exist in com/yct/livm/web/front/mapper/FinanceRecordMapper.java (best guess)\r\n### The error may involve com.yct.livm.web.front.mapper.FinanceRecordMapper.insert-Inline\r\n### The error occurred while setting parameters\r\n### SQL: INSERT INTO finance_record ( user_id, account_id,  record_type, amount, record_date, remark,create_time, update_time ) VALUES ( ?, ?,  ?, ?, ?, ?,?, ? )\r\n### Cause: java.sql.SQLException: Field \'category_id\' doesn\'t have a default value\n; Field \'category_id\' doesn\'t have a default value', 122, '2026-03-05 10:24:46', '2026-03-05 10:24:46', 0);
INSERT INTO `operation_log` VALUES (2322, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:25:09', '2026-03-05 10:25:09', 0);
INSERT INTO `operation_log` VALUES (2323, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:25:38', '2026-03-05 10:25:38', 0);
INSERT INTO `operation_log` VALUES (2324, 1, NULL, 3, '财务管理', '财务管理新增', 'POST', '/api/front/finance/records', '[FinanceRecordCreateDTO(accountId=3, categoryId=null, recordType=2, amount=5, recordDate=2026-03-05, remark=早餐)]', '172.31.128.1', 0, '\r\n### Error updating database.  Cause: java.sql.SQLException: Field \'category_id\' doesn\'t have a default value\r\n### The error may exist in com/yct/livm/web/front/mapper/FinanceRecordMapper.java (best guess)\r\n### The error may involve com.yct.livm.web.front.mapper.FinanceRecordMapper.insert-Inline\r\n### The error occurred while setting parameters\r\n### SQL: INSERT INTO finance_record ( user_id, account_id,  record_type, amount, record_date, remark,create_time, update_time ) VALUES ( ?, ?,  ?, ?, ?, ?,?, ? )\r\n### Cause: java.sql.SQLException: Field \'category_id\' doesn\'t have a default value\n; Field \'category_id\' doesn\'t have a default value', 1, '2026-03-05 10:25:39', '2026-03-05 10:25:39', 0);
INSERT INTO `operation_log` VALUES (2325, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 10:26:09', '2026-03-05 10:26:09', 0);
INSERT INTO `operation_log` VALUES (2326, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:26:39', '2026-03-05 10:26:39', 0);
INSERT INTO `operation_log` VALUES (2327, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:27:09', '2026-03-05 10:27:09', 0);
INSERT INTO `operation_log` VALUES (2328, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:28:10', '2026-03-05 10:28:10', 0);
INSERT INTO `operation_log` VALUES (2329, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:29:11', '2026-03-05 10:29:11', 0);
INSERT INTO `operation_log` VALUES (2330, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:30:12', '2026-03-05 10:30:12', 0);
INSERT INTO `operation_log` VALUES (2331, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 10:32:14', '2026-03-05 10:32:14', 0);
INSERT INTO `operation_log` VALUES (2332, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:33:15', '2026-03-05 10:33:15', 0);
INSERT INTO `operation_log` VALUES (2333, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 10:33:46', '2026-03-05 10:33:46', 0);
INSERT INTO `operation_log` VALUES (2334, 1, NULL, 3, '财务管理', '财务管理新增', 'POST', '/api/front/finance/records', '[FinanceRecordCreateDTO(accountId=3, categoryId=null, recordType=2, amount=5, recordDate=2026-03-05, remark=早餐)]', '172.31.128.1', 0, '\r\n### Error updating database.  Cause: java.sql.SQLException: Field \'category_id\' doesn\'t have a default value\r\n### The error may exist in com/yct/livm/web/front/mapper/FinanceRecordMapper.java (best guess)\r\n### The error may involve com.yct.livm.web.front.mapper.FinanceRecordMapper.insert-Inline\r\n### The error occurred while setting parameters\r\n### SQL: INSERT INTO finance_record ( user_id, account_id,  record_type, amount, record_date, remark,create_time, update_time ) VALUES ( ?, ?,  ?, ?, ?, ?,?, ? )\r\n### Cause: java.sql.SQLException: Field \'category_id\' doesn\'t have a default value\n; Field \'category_id\' doesn\'t have a default value', 114, '2026-03-05 10:33:49', '2026-03-05 10:33:49', 0);
INSERT INTO `operation_log` VALUES (2335, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:34:09', '2026-03-05 10:34:09', 0);
INSERT INTO `operation_log` VALUES (2336, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 10:34:39', '2026-03-05 10:34:39', 0);
INSERT INTO `operation_log` VALUES (2337, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:35:09', '2026-03-05 10:35:09', 0);
INSERT INTO `operation_log` VALUES (2338, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:35:39', '2026-03-05 10:35:39', 0);
INSERT INTO `operation_log` VALUES (2339, 1, NULL, 3, '财务管理', '财务管理新增', 'POST', '/api/front/finance/records', '[FinanceRecordCreateDTO(accountId=3, categoryId=null, recordType=2, amount=5, recordDate=2026-03-05, remark=早餐)]', '172.31.128.1', 1, NULL, 48, '2026-03-05 10:35:56', '2026-03-05 10:35:56', 0);
INSERT INTO `operation_log` VALUES (2340, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 10:36:02', '2026-03-05 10:36:02', 0);
INSERT INTO `operation_log` VALUES (2341, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 10:36:05', '2026-03-05 10:36:05', 0);
INSERT INTO `operation_log` VALUES (2342, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 16, '2026-03-05 10:36:05', '2026-03-05 10:36:05', 0);
INSERT INTO `operation_log` VALUES (2343, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '172.31.128.1', 1, NULL, 5, '2026-03-05 10:36:09', '2026-03-05 10:36:09', 0);
INSERT INTO `operation_log` VALUES (2344, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '172.31.128.1', 1, NULL, 6, '2026-03-05 10:36:09', '2026-03-05 10:36:09', 0);
INSERT INTO `operation_log` VALUES (2345, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 10:36:09', '2026-03-05 10:36:09', 0);
INSERT INTO `operation_log` VALUES (2346, 1, NULL, 3, '财务管理', '财务管理查询', 'POST', '/api/front/finance/records/page', '[1, 10, FinanceRecordQueryDTO(accountId=null, categoryId=null, recordType=null, startDate=null, endDate=null)]', '172.31.128.1', 1, NULL, 58, '2026-03-05 10:36:09', '2026-03-05 10:36:09', 0);
INSERT INTO `operation_log` VALUES (2347, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 5, '2026-03-05 10:36:09', '2026-03-05 10:36:09', 0);
INSERT INTO `operation_log` VALUES (2348, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:36:10', '2026-03-05 10:36:10', 0);
INSERT INTO `operation_log` VALUES (2349, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 0, 'element cannot be mapped to a null key', 4, '2026-03-05 10:36:10', '2026-03-05 10:36:10', 0);
INSERT INTO `operation_log` VALUES (2350, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 0, 'element cannot be mapped to a null key', 2, '2026-03-05 10:36:10', '2026-03-05 10:36:10', 0);
INSERT INTO `operation_log` VALUES (2351, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:36:35', '2026-03-05 10:36:35', 0);
INSERT INTO `operation_log` VALUES (2352, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:37:05', '2026-03-05 10:37:05', 0);
INSERT INTO `operation_log` VALUES (2353, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:37:35', '2026-03-05 10:37:35', 0);
INSERT INTO `operation_log` VALUES (2354, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 10:38:03', '2026-03-05 10:38:03', 0);
INSERT INTO `operation_log` VALUES (2355, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 13, '2026-03-05 10:38:05', '2026-03-05 10:38:05', 0);
INSERT INTO `operation_log` VALUES (2356, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:38:35', '2026-03-05 10:38:35', 0);
INSERT INTO `operation_log` VALUES (2357, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:39:06', '2026-03-05 10:39:06', 0);
INSERT INTO `operation_log` VALUES (2358, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:39:36', '2026-03-05 10:39:36', 0);
INSERT INTO `operation_log` VALUES (2359, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:40:06', '2026-03-05 10:40:06', 0);
INSERT INTO `operation_log` VALUES (2360, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:41:07', '2026-03-05 10:41:07', 0);
INSERT INTO `operation_log` VALUES (2361, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:41:36', '2026-03-05 10:41:36', 0);
INSERT INTO `operation_log` VALUES (2362, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:42:06', '2026-03-05 10:42:06', 0);
INSERT INTO `operation_log` VALUES (2363, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:43:07', '2026-03-05 10:43:07', 0);
INSERT INTO `operation_log` VALUES (2364, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:44:08', '2026-03-05 10:44:08', 0);
INSERT INTO `operation_log` VALUES (2365, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:44:48', '2026-03-05 10:44:48', 0);
INSERT INTO `operation_log` VALUES (2366, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:45:09', '2026-03-05 10:45:09', 0);
INSERT INTO `operation_log` VALUES (2367, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 10:46:06', '2026-03-05 10:46:06', 0);
INSERT INTO `operation_log` VALUES (2368, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 10:47:07', '2026-03-05 10:47:07', 0);
INSERT INTO `operation_log` VALUES (2369, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:48:08', '2026-03-05 10:48:08', 0);
INSERT INTO `operation_log` VALUES (2370, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:49:09', '2026-03-05 10:49:09', 0);
INSERT INTO `operation_log` VALUES (2371, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 10:49:55', '2026-03-05 10:49:55', 0);
INSERT INTO `operation_log` VALUES (2372, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:50:05', '2026-03-05 10:50:05', 0);
INSERT INTO `operation_log` VALUES (2373, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 10:50:06', '2026-03-05 10:50:06', 0);
INSERT INTO `operation_log` VALUES (2374, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 11, '2026-03-05 10:50:07', '2026-03-05 10:50:07', 0);
INSERT INTO `operation_log` VALUES (2375, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:50:36', '2026-03-05 10:50:36', 0);
INSERT INTO `operation_log` VALUES (2376, 1, NULL, 3, '财务管理', '财务管理新增', 'POST', '/api/front/finance/accounts', '[FinanceAccountCreateDTO(accountName=22, accountType=3, balance=0, remark=, sort=null)]', '172.31.128.1', 1, NULL, 56, '2026-03-05 10:50:54', '2026-03-05 10:50:54', 0);
INSERT INTO `operation_log` VALUES (2377, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 10:50:54', '2026-03-05 10:50:54', 0);
INSERT INTO `operation_log` VALUES (2378, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:51:07', '2026-03-05 10:51:07', 0);
INSERT INTO `operation_log` VALUES (2379, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 10:51:22', '2026-03-05 10:51:22', 0);
INSERT INTO `operation_log` VALUES (2380, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 10:52:07', '2026-03-05 10:52:07', 0);
INSERT INTO `operation_log` VALUES (2381, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:52:37', '2026-03-05 10:52:37', 0);
INSERT INTO `operation_log` VALUES (2382, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:53:07', '2026-03-05 10:53:07', 0);
INSERT INTO `operation_log` VALUES (2383, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:53:37', '2026-03-05 10:53:37', 0);
INSERT INTO `operation_log` VALUES (2384, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 10:53:52', '2026-03-05 10:53:52', 0);
INSERT INTO `operation_log` VALUES (2385, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 10:53:52', '2026-03-05 10:53:52', 0);
INSERT INTO `operation_log` VALUES (2386, 1, NULL, 5, '财务管理', '财务管理删除', 'DELETE', '/api/front/finance/accounts/9', '[9]', '172.31.128.1', 1, NULL, 76, '2026-03-05 10:54:03', '2026-03-05 10:54:03', 0);
INSERT INTO `operation_log` VALUES (2387, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 10:54:03', '2026-03-05 10:54:03', 0);
INSERT INTO `operation_log` VALUES (2388, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:54:23', '2026-03-05 10:54:23', 0);
INSERT INTO `operation_log` VALUES (2389, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:54:53', '2026-03-05 10:54:53', 0);
INSERT INTO `operation_log` VALUES (2390, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:55:23', '2026-03-05 10:55:23', 0);
INSERT INTO `operation_log` VALUES (2391, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:55:53', '2026-03-05 10:55:53', 0);
INSERT INTO `operation_log` VALUES (2392, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:56:23', '2026-03-05 10:56:23', 0);
INSERT INTO `operation_log` VALUES (2393, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:56:53', '2026-03-05 10:56:53', 0);
INSERT INTO `operation_log` VALUES (2394, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 10:57:23', '2026-03-05 10:57:23', 0);
INSERT INTO `operation_log` VALUES (2395, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 10:58:24', '2026-03-05 10:58:24', 0);
INSERT INTO `operation_log` VALUES (2396, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 10:59:25', '2026-03-05 10:59:25', 0);
INSERT INTO `operation_log` VALUES (2397, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:00:26', '2026-03-05 11:00:26', 0);
INSERT INTO `operation_log` VALUES (2398, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:01:27', '2026-03-05 11:01:27', 0);
INSERT INTO `operation_log` VALUES (2399, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:02:28', '2026-03-05 11:02:28', 0);
INSERT INTO `operation_log` VALUES (2400, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:03:29', '2026-03-05 11:03:29', 0);
INSERT INTO `operation_log` VALUES (2401, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:04:30', '2026-03-05 11:04:30', 0);
INSERT INTO `operation_log` VALUES (2402, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:05:31', '2026-03-05 11:05:31', 0);
INSERT INTO `operation_log` VALUES (2403, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:06:32', '2026-03-05 11:06:32', 0);
INSERT INTO `operation_log` VALUES (2404, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:07:32', '2026-03-05 11:07:32', 0);
INSERT INTO `operation_log` VALUES (2405, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 11:08:30', '2026-03-05 11:08:30', 0);
INSERT INTO `operation_log` VALUES (2406, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:08:31', '2026-03-05 11:08:31', 0);
INSERT INTO `operation_log` VALUES (2407, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 11:08:31', '2026-03-05 11:08:31', 0);
INSERT INTO `operation_log` VALUES (2408, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:08:51', '2026-03-05 11:08:51', 0);
INSERT INTO `operation_log` VALUES (2409, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:09:02', '2026-03-05 11:09:02', 0);
INSERT INTO `operation_log` VALUES (2410, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 11:09:13', '2026-03-05 11:09:13', 0);
INSERT INTO `operation_log` VALUES (2411, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 11:09:13', '2026-03-05 11:09:13', 0);
INSERT INTO `operation_log` VALUES (2412, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:09:44', '2026-03-05 11:09:44', 0);
INSERT INTO `operation_log` VALUES (2413, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 11:10:14', '2026-03-05 11:10:14', 0);
INSERT INTO `operation_log` VALUES (2414, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 11:10:44', '2026-03-05 11:10:44', 0);
INSERT INTO `operation_log` VALUES (2415, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 11:11:14', '2026-03-05 11:11:14', 0);
INSERT INTO `operation_log` VALUES (2416, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 11:11:27', '2026-03-05 11:11:27', 0);
INSERT INTO `operation_log` VALUES (2417, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 11:11:43', '2026-03-05 11:11:43', 0);
INSERT INTO `operation_log` VALUES (2418, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:11:44', '2026-03-05 11:11:44', 0);
INSERT INTO `operation_log` VALUES (2419, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:12:14', '2026-03-05 11:12:14', 0);
INSERT INTO `operation_log` VALUES (2420, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:12:44', '2026-03-05 11:12:44', 0);
INSERT INTO `operation_log` VALUES (2421, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 11:12:52', '2026-03-05 11:12:52', 0);
INSERT INTO `operation_log` VALUES (2422, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 9, '2026-03-05 11:12:52', '2026-03-05 11:12:52', 0);
INSERT INTO `operation_log` VALUES (2423, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:13:14', '2026-03-05 11:13:14', 0);
INSERT INTO `operation_log` VALUES (2424, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:13:44', '2026-03-05 11:13:44', 0);
INSERT INTO `operation_log` VALUES (2425, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:14:32', '2026-03-05 11:14:32', 0);
INSERT INTO `operation_log` VALUES (2426, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:14:44', '2026-03-05 11:14:44', 0);
INSERT INTO `operation_log` VALUES (2427, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:15:14', '2026-03-05 11:15:14', 0);
INSERT INTO `operation_log` VALUES (2428, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 11:16:14', '2026-03-05 11:16:14', 0);
INSERT INTO `operation_log` VALUES (2429, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:16:19', '2026-03-05 11:16:19', 0);
INSERT INTO `operation_log` VALUES (2430, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 0, '\r\n### Error querying database.  Cause: java.sql.SQLSyntaxErrorException: Unknown column \'is_defult\' in \'field list\'\r\n### The error may exist in com/yct/livm/web/front/mapper/FinanceAccountMapper.java (best guess)\r\n### The error may involve defaultParameterMap\r\n### The error occurred while setting parameters\r\n### SQL: SELECT id,user_id,account_name,account_type,balance,remark,sort,is_defult AS isDefault,create_time,update_time,del_flag FROM finance_account WHERE del_flag=0   AND (user_id = ? AND del_flag = ?) ORDER BY sort ASC,create_time DESC\r\n### Cause: java.sql.SQLSyntaxErrorException: Unknown column \'is_defult\' in \'field list\'\n; bad SQL grammar []', 167, '2026-03-05 11:16:19', '2026-03-05 11:16:19', 0);
INSERT INTO `operation_log` VALUES (2431, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 11:16:49', '2026-03-05 11:16:49', 0);
INSERT INTO `operation_log` VALUES (2432, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 11:16:50', '2026-03-05 11:16:50', 0);
INSERT INTO `operation_log` VALUES (2433, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 0, '\r\n### Error querying database.  Cause: java.sql.SQLSyntaxErrorException: Unknown column \'is_defult\' in \'field list\'\r\n### The error may exist in com/yct/livm/web/front/mapper/FinanceAccountMapper.java (best guess)\r\n### The error may involve defaultParameterMap\r\n### The error occurred while setting parameters\r\n### SQL: SELECT id,user_id,account_name,account_type,balance,remark,sort,is_defult AS isDefault,create_time,update_time,del_flag FROM finance_account WHERE del_flag=0   AND (user_id = ? AND del_flag = ?) ORDER BY sort ASC,create_time DESC\r\n### Cause: java.sql.SQLSyntaxErrorException: Unknown column \'is_defult\' in \'field list\'\n; bad SQL grammar []', 4, '2026-03-05 11:16:51', '2026-03-05 11:16:51', 0);
INSERT INTO `operation_log` VALUES (2434, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:17:00', '2026-03-05 11:17:00', 0);
INSERT INTO `operation_log` VALUES (2435, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 0, '\r\n### Error querying database.  Cause: java.sql.SQLSyntaxErrorException: Unknown column \'is_defult\' in \'field list\'\r\n### The error may exist in com/yct/livm/web/front/mapper/FinanceAccountMapper.java (best guess)\r\n### The error may involve defaultParameterMap\r\n### The error occurred while setting parameters\r\n### SQL: SELECT id,user_id,account_name,account_type,balance,remark,sort,is_defult AS isDefault,create_time,update_time,del_flag FROM finance_account WHERE del_flag=0   AND (user_id = ? AND del_flag = ?) ORDER BY sort ASC,create_time DESC\r\n### Cause: java.sql.SQLSyntaxErrorException: Unknown column \'is_defult\' in \'field list\'\n; bad SQL grammar []', 4, '2026-03-05 11:17:00', '2026-03-05 11:17:00', 0);
INSERT INTO `operation_log` VALUES (2436, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:17:31', '2026-03-05 11:17:31', 0);
INSERT INTO `operation_log` VALUES (2437, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 0, '\r\n### Error querying database.  Cause: java.sql.SQLSyntaxErrorException: Unknown column \'is_defult\' in \'field list\'\r\n### The error may exist in com/yct/livm/web/front/mapper/FinanceAccountMapper.java (best guess)\r\n### The error may involve defaultParameterMap\r\n### The error occurred while setting parameters\r\n### SQL: SELECT id,user_id,account_name,account_type,balance,remark,sort,is_defult AS isDefault,create_time,update_time,del_flag FROM finance_account WHERE del_flag=0   AND (user_id = ? AND del_flag = ?) ORDER BY sort ASC,create_time DESC\r\n### Cause: java.sql.SQLSyntaxErrorException: Unknown column \'is_defult\' in \'field list\'\n; bad SQL grammar []', 4, '2026-03-05 11:17:44', '2026-03-05 11:17:44', 0);
INSERT INTO `operation_log` VALUES (2438, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 0, '\r\n### Error querying database.  Cause: java.sql.SQLSyntaxErrorException: Unknown column \'is_defult\' in \'field list\'\r\n### The error may exist in com/yct/livm/web/front/mapper/FinanceAccountMapper.java (best guess)\r\n### The error may involve defaultParameterMap\r\n### The error occurred while setting parameters\r\n### SQL: SELECT id,user_id,account_name,account_type,balance,remark,sort,is_defult AS isDefault,create_time,update_time,del_flag FROM finance_account WHERE del_flag=0   AND (user_id = ? AND del_flag = ?) ORDER BY sort ASC,create_time DESC\r\n### Cause: java.sql.SQLSyntaxErrorException: Unknown column \'is_defult\' in \'field list\'\n; bad SQL grammar []', 4, '2026-03-05 11:17:51', '2026-03-05 11:17:51', 0);
INSERT INTO `operation_log` VALUES (2439, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 11:18:01', '2026-03-05 11:18:01', 0);
INSERT INTO `operation_log` VALUES (2440, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:18:31', '2026-03-05 11:18:31', 0);
INSERT INTO `operation_log` VALUES (2441, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:19:01', '2026-03-05 11:19:01', 0);
INSERT INTO `operation_log` VALUES (2442, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:19:31', '2026-03-05 11:19:31', 0);
INSERT INTO `operation_log` VALUES (2443, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 12, '2026-03-05 11:20:01', '2026-03-05 11:20:01', 0);
INSERT INTO `operation_log` VALUES (2444, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:20:31', '2026-03-05 11:20:31', 0);
INSERT INTO `operation_log` VALUES (2445, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 13, '2026-03-05 11:40:53', '2026-03-05 11:40:53', 0);
INSERT INTO `operation_log` VALUES (2446, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 11, '2026-03-05 11:40:53', '2026-03-05 11:40:53', 0);
INSERT INTO `operation_log` VALUES (2447, 1, NULL, 4, '财务管理', '财务管理修改', 'PUT', '/api/front/finance/accounts/1', '[1, FinanceAccountUpDateDTO(id=1, accountName=招商银行储蓄卡, accountType=1, balance=0, remark=工资卡, sort=0, isDefault=1)]', '172.31.128.1', 1, NULL, 103, '2026-03-05 11:41:00', '2026-03-05 11:41:00', 0);
INSERT INTO `operation_log` VALUES (2448, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:41:23', '2026-03-05 11:41:23', 0);
INSERT INTO `operation_log` VALUES (2449, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:41:53', '2026-03-05 11:41:53', 0);
INSERT INTO `operation_log` VALUES (2450, 1, NULL, 3, '财务管理', '财务管理新增', 'POST', '/api/front/finance/records', '[FinanceRecordCreateDTO(accountId=3, categoryId=null, recordType=2, amount=19.8, recordDate=2026-03-05, remark=午饭)]', '172.31.128.1', 1, NULL, 55, '2026-03-05 11:41:54', '2026-03-05 11:41:54', 0);
INSERT INTO `operation_log` VALUES (2451, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '172.31.128.1', 1, NULL, 3, '2026-03-05 11:42:00', '2026-03-05 11:42:00', 0);
INSERT INTO `operation_log` VALUES (2452, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '172.31.128.1', 1, NULL, 3, '2026-03-05 11:42:00', '2026-03-05 11:42:00', 0);
INSERT INTO `operation_log` VALUES (2453, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 11:42:00', '2026-03-05 11:42:00', 0);
INSERT INTO `operation_log` VALUES (2454, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 4, '2026-03-05 11:42:00', '2026-03-05 11:42:00', 0);
INSERT INTO `operation_log` VALUES (2455, 1, NULL, 3, '财务管理', '财务管理查询', 'POST', '/api/front/finance/records/page', '[1, 10, FinanceRecordQueryDTO(accountId=null, categoryId=null, recordType=null, startDate=null, endDate=null)]', '172.31.128.1', 1, NULL, 69, '2026-03-05 11:42:00', '2026-03-05 11:42:00', 0);
INSERT INTO `operation_log` VALUES (2456, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 0, 'element cannot be mapped to a null key', 5, '2026-03-05 11:42:01', '2026-03-05 11:42:01', 0);
INSERT INTO `operation_log` VALUES (2457, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 3, '2026-03-05 11:42:01', '2026-03-05 11:42:01', 0);
INSERT INTO `operation_log` VALUES (2458, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 0, 'element cannot be mapped to a null key', 2, '2026-03-05 11:42:01', '2026-03-05 11:42:01', 0);
INSERT INTO `operation_log` VALUES (2459, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:42:04', '2026-03-05 11:42:04', 0);
INSERT INTO `operation_log` VALUES (2460, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:42:04', '2026-03-05 11:42:04', 0);
INSERT INTO `operation_log` VALUES (2461, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '172.31.128.1', 1, NULL, 3, '2026-03-05 11:42:04', '2026-03-05 11:42:04', 0);
INSERT INTO `operation_log` VALUES (2462, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:42:05', '2026-03-05 11:42:05', 0);
INSERT INTO `operation_log` VALUES (2463, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:42:05', '2026-03-05 11:42:05', 0);
INSERT INTO `operation_log` VALUES (2464, 1, NULL, 3, '财务管理', '财务管理查询', 'POST', '/api/front/finance/records/page', '[1, 10, FinanceRecordQueryDTO(accountId=null, categoryId=null, recordType=null, startDate=null, endDate=null)]', '172.31.128.1', 1, NULL, 15, '2026-03-05 11:42:05', '2026-03-05 11:42:05', 0);
INSERT INTO `operation_log` VALUES (2465, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 0, 'element cannot be mapped to a null key', 2, '2026-03-05 11:42:05', '2026-03-05 11:42:05', 0);
INSERT INTO `operation_log` VALUES (2466, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:42:05', '2026-03-05 11:42:05', 0);
INSERT INTO `operation_log` VALUES (2467, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 0, 'element cannot be mapped to a null key', 2, '2026-03-05 11:42:06', '2026-03-05 11:42:06', 0);
INSERT INTO `operation_log` VALUES (2468, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 11:42:21', '2026-03-05 11:42:21', 0);
INSERT INTO `operation_log` VALUES (2469, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '172.31.128.1', 1, NULL, 3, '2026-03-05 11:42:22', '2026-03-05 11:42:22', 0);
INSERT INTO `operation_log` VALUES (2470, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 11:42:22', '2026-03-05 11:42:22', 0);
INSERT INTO `operation_log` VALUES (2471, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '172.31.128.1', 1, NULL, 14, '2026-03-05 11:42:22', '2026-03-05 11:42:22', 0);
INSERT INTO `operation_log` VALUES (2472, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 3, '2026-03-05 11:42:22', '2026-03-05 11:42:22', 0);
INSERT INTO `operation_log` VALUES (2473, 1, NULL, 3, '财务管理', '财务管理查询', 'POST', '/api/front/finance/records/page', '[1, 10, FinanceRecordQueryDTO(accountId=null, categoryId=null, recordType=null, startDate=null, endDate=null)]', '172.31.128.1', 1, NULL, 4, '2026-03-05 11:42:22', '2026-03-05 11:42:22', 0);
INSERT INTO `operation_log` VALUES (2474, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 0, 'element cannot be mapped to a null key', 1, '2026-03-05 11:42:23', '2026-03-05 11:42:23', 0);
INSERT INTO `operation_log` VALUES (2475, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:42:23', '2026-03-05 11:42:23', 0);
INSERT INTO `operation_log` VALUES (2476, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 0, 'element cannot be mapped to a null key', 3, '2026-03-05 11:42:23', '2026-03-05 11:42:23', 0);
INSERT INTO `operation_log` VALUES (2477, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 11:42:52', '2026-03-05 11:42:52', 0);
INSERT INTO `operation_log` VALUES (2478, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:43:22', '2026-03-05 11:43:22', 0);
INSERT INTO `operation_log` VALUES (2479, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:43:52', '2026-03-05 11:43:52', 0);
INSERT INTO `operation_log` VALUES (2480, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:44:22', '2026-03-05 11:44:22', 0);
INSERT INTO `operation_log` VALUES (2481, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 11:44:52', '2026-03-05 11:44:52', 0);
INSERT INTO `operation_log` VALUES (2482, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:45:22', '2026-03-05 11:45:22', 0);
INSERT INTO `operation_log` VALUES (2483, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 7, '2026-03-05 11:45:43', '2026-03-05 11:45:43', 0);
INSERT INTO `operation_log` VALUES (2484, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:45:43', '2026-03-05 11:45:43', 0);
INSERT INTO `operation_log` VALUES (2485, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:45:43', '2026-03-05 11:45:43', 0);
INSERT INTO `operation_log` VALUES (2486, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '172.31.128.1', 1, NULL, 5, '2026-03-05 11:45:43', '2026-03-05 11:45:43', 0);
INSERT INTO `operation_log` VALUES (2487, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 4, '2026-03-05 11:45:44', '2026-03-05 11:45:44', 0);
INSERT INTO `operation_log` VALUES (2488, 1, NULL, 3, '财务管理', '财务管理查询', 'POST', '/api/front/finance/records/page', '[1, 10, FinanceRecordQueryDTO(accountId=null, categoryId=null, recordType=null, startDate=null, endDate=null)]', '172.31.128.1', 1, NULL, 10, '2026-03-05 11:45:44', '2026-03-05 11:45:44', 0);
INSERT INTO `operation_log` VALUES (2489, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 0, 'element cannot be mapped to a null key', 6, '2026-03-05 11:45:44', '2026-03-05 11:45:44', 0);
INSERT INTO `operation_log` VALUES (2490, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:45:44', '2026-03-05 11:45:44', 0);
INSERT INTO `operation_log` VALUES (2491, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 0, 'element cannot be mapped to a null key', 2, '2026-03-05 11:45:44', '2026-03-05 11:45:44', 0);
INSERT INTO `operation_log` VALUES (2492, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 11:46:05', '2026-03-05 11:46:05', 0);
INSERT INTO `operation_log` VALUES (2493, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '172.31.128.1', 1, NULL, 4, '2026-03-05 11:46:05', '2026-03-05 11:46:05', 0);
INSERT INTO `operation_log` VALUES (2494, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 11:46:05', '2026-03-05 11:46:05', 0);
INSERT INTO `operation_log` VALUES (2495, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '172.31.128.1', 1, NULL, 3, '2026-03-05 11:46:05', '2026-03-05 11:46:05', 0);
INSERT INTO `operation_log` VALUES (2496, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:46:05', '2026-03-05 11:46:05', 0);
INSERT INTO `operation_log` VALUES (2497, 1, NULL, 3, '财务管理', '财务管理查询', 'POST', '/api/front/finance/records/page', '[1, 10, FinanceRecordQueryDTO(accountId=null, categoryId=null, recordType=null, startDate=null, endDate=null)]', '172.31.128.1', 1, NULL, 4, '2026-03-05 11:46:05', '2026-03-05 11:46:05', 0);
INSERT INTO `operation_log` VALUES (2498, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 0, 'element cannot be mapped to a null key', 1, '2026-03-05 11:46:05', '2026-03-05 11:46:05', 0);
INSERT INTO `operation_log` VALUES (2499, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:46:05', '2026-03-05 11:46:05', 0);
INSERT INTO `operation_log` VALUES (2500, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 0, 'element cannot be mapped to a null key', 1, '2026-03-05 11:46:06', '2026-03-05 11:46:06', 0);
INSERT INTO `operation_log` VALUES (2501, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:46:35', '2026-03-05 11:46:35', 0);
INSERT INTO `operation_log` VALUES (2502, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:47:05', '2026-03-05 11:47:05', 0);
INSERT INTO `operation_log` VALUES (2503, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:47:35', '2026-03-05 11:47:35', 0);
INSERT INTO `operation_log` VALUES (2504, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:48:05', '2026-03-05 11:48:05', 0);
INSERT INTO `operation_log` VALUES (2505, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:48:35', '2026-03-05 11:48:35', 0);
INSERT INTO `operation_log` VALUES (2506, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:49:05', '2026-03-05 11:49:05', 0);
INSERT INTO `operation_log` VALUES (2507, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:49:35', '2026-03-05 11:49:35', 0);
INSERT INTO `operation_log` VALUES (2508, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:50:32', '2026-03-05 11:50:32', 0);
INSERT INTO `operation_log` VALUES (2509, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:51:32', '2026-03-05 11:51:32', 0);
INSERT INTO `operation_log` VALUES (2510, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:52:31', '2026-03-05 11:52:31', 0);
INSERT INTO `operation_log` VALUES (2511, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 11:52:33', '2026-03-05 11:52:33', 0);
INSERT INTO `operation_log` VALUES (2512, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '172.31.128.1', 1, NULL, 5, '2026-03-05 11:52:33', '2026-03-05 11:52:33', 0);
INSERT INTO `operation_log` VALUES (2513, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '172.31.128.1', 1, NULL, 6, '2026-03-05 11:52:33', '2026-03-05 11:52:33', 0);
INSERT INTO `operation_log` VALUES (2514, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 11:52:33', '2026-03-05 11:52:33', 0);
INSERT INTO `operation_log` VALUES (2515, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 2, '2026-03-05 11:52:33', '2026-03-05 11:52:33', 0);
INSERT INTO `operation_log` VALUES (2516, 1, NULL, 3, '财务管理', '财务管理查询', 'POST', '/api/front/finance/records/page', '[1, 10, FinanceRecordQueryDTO(accountId=null, categoryId=null, recordType=null, startDate=null, endDate=null)]', '172.31.128.1', 1, NULL, 9, '2026-03-05 11:52:33', '2026-03-05 11:52:33', 0);
INSERT INTO `operation_log` VALUES (2517, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 0, 'element cannot be mapped to a null key', 1, '2026-03-05 11:52:33', '2026-03-05 11:52:33', 0);
INSERT INTO `operation_log` VALUES (2518, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 3, '2026-03-05 11:52:34', '2026-03-05 11:52:34', 0);
INSERT INTO `operation_log` VALUES (2519, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 0, 'element cannot be mapped to a null key', 5, '2026-03-05 11:52:34', '2026-03-05 11:52:34', 0);
INSERT INTO `operation_log` VALUES (2520, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 12:00:17', '2026-03-05 12:00:17', 0);
INSERT INTO `operation_log` VALUES (2521, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 12:00:36', '2026-03-05 12:00:36', 0);
INSERT INTO `operation_log` VALUES (2522, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 12:00:36', '2026-03-05 12:00:36', 0);
INSERT INTO `operation_log` VALUES (2523, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '172.31.128.1', 1, NULL, 5, '2026-03-05 12:00:42', '2026-03-05 12:00:42', 0);
INSERT INTO `operation_log` VALUES (2524, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '172.31.128.1', 1, NULL, 2, '2026-03-05 12:00:46', '2026-03-05 12:00:46', 0);
INSERT INTO `operation_log` VALUES (2525, 1, NULL, 3, '财务管理', '财务管理查询', 'POST', '/api/front/finance/records/page', '[1, 10, FinanceRecordQueryDTO(accountId=null, categoryId=null, recordType=null, startDate=null, endDate=null)]', '172.31.128.1', 1, NULL, 67, '2026-03-05 12:00:47', '2026-03-05 12:00:47', 0);
INSERT INTO `operation_log` VALUES (2526, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 5, '2026-03-05 12:00:47', '2026-03-05 12:00:47', 0);
INSERT INTO `operation_log` VALUES (2527, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '172.31.128.1', 1, NULL, 46, '2026-03-05 12:01:04', '2026-03-05 12:01:04', 0);
INSERT INTO `operation_log` VALUES (2528, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 12:01:06', '2026-03-05 12:01:06', 0);
INSERT INTO `operation_log` VALUES (2529, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 60, '2026-03-05 12:01:10', '2026-03-05 12:01:10', 0);
INSERT INTO `operation_log` VALUES (2530, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 61, '2026-03-05 12:01:29', '2026-03-05 12:01:29', 0);
INSERT INTO `operation_log` VALUES (2531, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 12:01:36', '2026-03-05 12:01:36', 0);
INSERT INTO `operation_log` VALUES (2532, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 12:02:07', '2026-03-05 12:02:07', 0);
INSERT INTO `operation_log` VALUES (2533, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 12:02:37', '2026-03-05 12:02:37', 0);
INSERT INTO `operation_log` VALUES (2534, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 12:03:07', '2026-03-05 12:03:07', 0);
INSERT INTO `operation_log` VALUES (2535, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 12:03:37', '2026-03-05 12:03:37', 0);
INSERT INTO `operation_log` VALUES (2536, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 12:04:04', '2026-03-05 12:04:04', 0);
INSERT INTO `operation_log` VALUES (2537, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 12:04:06', '2026-03-05 12:04:06', 0);
INSERT INTO `operation_log` VALUES (2538, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-05]', '172.31.128.1', 1, NULL, 21, '2026-03-05 12:04:09', '2026-03-05 12:04:09', 0);
INSERT INTO `operation_log` VALUES (2539, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 12:04:09', '2026-03-05 12:04:09', 0);
INSERT INTO `operation_log` VALUES (2540, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '172.31.128.1', 1, NULL, 97, '2026-03-05 12:04:09', '2026-03-05 12:04:09', 0);
INSERT INTO `operation_log` VALUES (2541, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 5, '2026-03-05 12:04:09', '2026-03-05 12:04:09', 0);
INSERT INTO `operation_log` VALUES (2542, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 1, NULL, 8, '2026-03-05 12:04:09', '2026-03-05 12:04:09', 0);
INSERT INTO `operation_log` VALUES (2543, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 2, '2026-03-05 12:04:10', '2026-03-05 12:04:10', 0);
INSERT INTO `operation_log` VALUES (2544, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 7, '2026-03-05 12:04:10', '2026-03-05 12:04:10', 0);
INSERT INTO `operation_log` VALUES (2545, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '172.31.128.1', 1, NULL, 5, '2026-03-05 12:04:11', '2026-03-05 12:04:11', 0);
INSERT INTO `operation_log` VALUES (2546, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '172.31.128.1', 1, NULL, 13, '2026-03-05 12:04:12', '2026-03-05 12:04:12', 0);
INSERT INTO `operation_log` VALUES (2547, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 12:04:16', '2026-03-05 12:04:16', 0);
INSERT INTO `operation_log` VALUES (2548, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 7, '2026-03-05 12:04:20', '2026-03-05 12:04:20', 0);
INSERT INTO `operation_log` VALUES (2549, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '172.31.128.1', 1, NULL, 2, '2026-03-05 12:04:21', '2026-03-05 12:04:21', 0);
INSERT INTO `operation_log` VALUES (2550, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '172.31.128.1', 1, NULL, 2, '2026-03-05 12:04:21', '2026-03-05 12:04:21', 0);
INSERT INTO `operation_log` VALUES (2551, 1, NULL, 3, '财务管理', '财务管理查询', 'POST', '/api/front/finance/records/page', '[1, 10, FinanceRecordQueryDTO(accountId=null, categoryId=null, recordType=null, startDate=null, endDate=null)]', '172.31.128.1', 1, NULL, 16, '2026-03-05 12:04:22', '2026-03-05 12:04:22', 0);
INSERT INTO `operation_log` VALUES (2552, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 1, '2026-03-05 12:04:22', '2026-03-05 12:04:22', 0);
INSERT INTO `operation_log` VALUES (2553, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 4, '2026-03-05 12:04:22', '2026-03-05 12:04:22', 0);
INSERT INTO `operation_log` VALUES (2554, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 1, NULL, 1, '2026-03-05 12:04:23', '2026-03-05 12:04:23', 0);
INSERT INTO `operation_log` VALUES (2555, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 1, NULL, 1, '2026-03-05 12:04:23', '2026-03-05 12:04:23', 0);
INSERT INTO `operation_log` VALUES (2556, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 12:04:34', '2026-03-05 12:04:34', 0);
INSERT INTO `operation_log` VALUES (2557, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 12:08:32', '2026-03-05 12:08:32', 0);
INSERT INTO `operation_log` VALUES (2558, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 12:09:50', '2026-03-05 12:09:50', 0);
INSERT INTO `operation_log` VALUES (2559, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 12:10:50', '2026-03-05 12:10:50', 0);
INSERT INTO `operation_log` VALUES (2560, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 12:11:50', '2026-03-05 12:11:50', 0);
INSERT INTO `operation_log` VALUES (2561, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 12:13:50', '2026-03-05 12:13:50', 0);
INSERT INTO `operation_log` VALUES (2562, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 12:14:50', '2026-03-05 12:14:50', 0);
INSERT INTO `operation_log` VALUES (2563, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 12:15:50', '2026-03-05 12:15:50', 0);
INSERT INTO `operation_log` VALUES (2564, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 12:16:50', '2026-03-05 12:16:50', 0);
INSERT INTO `operation_log` VALUES (2565, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 12:17:50', '2026-03-05 12:17:50', 0);
INSERT INTO `operation_log` VALUES (2566, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 12:19:50', '2026-03-05 12:19:50', 0);
INSERT INTO `operation_log` VALUES (2567, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 12:20:50', '2026-03-05 12:20:50', 0);
INSERT INTO `operation_log` VALUES (2568, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 12:37:50', '2026-03-05 12:37:50', 0);
INSERT INTO `operation_log` VALUES (2569, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 12:52:50', '2026-03-05 12:52:50', 0);
INSERT INTO `operation_log` VALUES (2570, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 13:08:50', '2026-03-05 13:08:50', 0);
INSERT INTO `operation_log` VALUES (2571, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 13:14:50', '2026-03-05 13:14:50', 0);
INSERT INTO `operation_log` VALUES (2572, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 13:28:50', '2026-03-05 13:28:50', 0);
INSERT INTO `operation_log` VALUES (2573, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 13:39:26', '2026-03-05 13:39:26', 0);
INSERT INTO `operation_log` VALUES (2574, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 14:21:39', '2026-03-05 14:21:39', 0);
INSERT INTO `operation_log` VALUES (2575, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 464, '2026-03-05 14:21:40', '2026-03-05 14:21:40', 0);
INSERT INTO `operation_log` VALUES (2576, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 14:22:09', '2026-03-05 14:22:09', 0);
INSERT INTO `operation_log` VALUES (2577, 1, NULL, 3, '财务管理', '财务管理新增', 'POST', '/api/front/finance/records', '[FinanceRecordCreateDTO(accountId=3, categoryId=null, recordType=2, amount=22, recordDate=2026-03-05, remark=午饭)]', '172.31.128.1', 1, NULL, 86, '2026-03-05 14:22:25', '2026-03-05 14:22:25', 0);
INSERT INTO `operation_log` VALUES (2578, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '172.31.128.1', 1, NULL, 110, '2026-03-05 14:22:31', '2026-03-05 14:22:31', 0);
INSERT INTO `operation_log` VALUES (2579, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 14:38:41', '2026-03-05 14:38:41', 0);
INSERT INTO `operation_log` VALUES (2580, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 14:39:13', '2026-03-05 14:39:13', 0);
INSERT INTO `operation_log` VALUES (2581, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 9, '2026-03-05 14:42:08', '2026-03-05 14:42:08', 0);
INSERT INTO `operation_log` VALUES (2582, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '172.31.128.1', 1, NULL, 15, '2026-03-05 14:42:08', '2026-03-05 14:42:08', 0);
INSERT INTO `operation_log` VALUES (2583, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-05]', '172.31.128.1', 1, NULL, 23, '2026-03-05 14:42:08', '2026-03-05 14:42:08', 0);
INSERT INTO `operation_log` VALUES (2584, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '172.31.128.1', 1, NULL, 50, '2026-03-05 14:42:09', '2026-03-05 14:42:09', 0);
INSERT INTO `operation_log` VALUES (2585, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 4, '2026-03-05 14:42:10', '2026-03-05 14:42:10', 0);
INSERT INTO `operation_log` VALUES (2586, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 1, NULL, 28, '2026-03-05 14:42:10', '2026-03-05 14:42:10', 0);
INSERT INTO `operation_log` VALUES (2587, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 52, '2026-03-05 14:42:11', '2026-03-05 14:42:11', 0);
INSERT INTO `operation_log` VALUES (2588, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 52, '2026-03-05 14:42:11', '2026-03-05 14:42:11', 0);
INSERT INTO `operation_log` VALUES (2589, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '172.31.128.1', 1, NULL, 57, '2026-03-05 14:42:16', '2026-03-05 14:42:16', 0);
INSERT INTO `operation_log` VALUES (2590, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 14:42:20', '2026-03-05 14:42:20', 0);
INSERT INTO `operation_log` VALUES (2591, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 14:42:24', '2026-03-05 14:42:24', 0);
INSERT INTO `operation_log` VALUES (2592, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '172.31.128.1', 1, NULL, 7, '2026-03-05 14:42:24', '2026-03-05 14:42:24', 0);
INSERT INTO `operation_log` VALUES (2593, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '172.31.128.1', 1, NULL, 2, '2026-03-05 14:42:28', '2026-03-05 14:42:28', 0);
INSERT INTO `operation_log` VALUES (2594, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 14:42:28', '2026-03-05 14:42:28', 0);
INSERT INTO `operation_log` VALUES (2595, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 14:42:29', '2026-03-05 14:42:29', 0);
INSERT INTO `operation_log` VALUES (2596, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '172.31.128.1', 1, NULL, 2, '2026-03-05 14:42:29', '2026-03-05 14:42:29', 0);
INSERT INTO `operation_log` VALUES (2597, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '172.31.128.1', 1, NULL, 2, '2026-03-05 14:42:35', '2026-03-05 14:42:35', 0);
INSERT INTO `operation_log` VALUES (2598, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 14:42:36', '2026-03-05 14:42:36', 0);
INSERT INTO `operation_log` VALUES (2599, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 14:42:36', '2026-03-05 14:42:36', 0);
INSERT INTO `operation_log` VALUES (2600, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '172.31.128.1', 1, NULL, 1, '2026-03-05 14:42:36', '2026-03-05 14:42:36', 0);
INSERT INTO `operation_log` VALUES (2601, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '172.31.128.1', 1, NULL, 2, '2026-03-05 14:42:50', '2026-03-05 14:42:50', 0);
INSERT INTO `operation_log` VALUES (2602, 1, NULL, 3, '财务管理', '财务管理查询', 'POST', '/api/front/finance/records/page', '[1, 10, FinanceRecordQueryDTO(accountId=null, categoryId=null, recordType=null, startDate=null, endDate=null)]', '172.31.128.1', 1, NULL, 6, '2026-03-05 14:42:51', '2026-03-05 14:42:51', 0);
INSERT INTO `operation_log` VALUES (2603, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 1, '2026-03-05 14:42:51', '2026-03-05 14:42:51', 0);
INSERT INTO `operation_log` VALUES (2604, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 2, '2026-03-05 14:42:51', '2026-03-05 14:42:51', 0);
INSERT INTO `operation_log` VALUES (2605, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 14:43:37', '2026-03-05 14:43:37', 0);
INSERT INTO `operation_log` VALUES (2606, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 5, '2026-03-05 14:43:58', '2026-03-05 14:43:58', 0);
INSERT INTO `operation_log` VALUES (2607, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 2, '2026-03-05 14:43:58', '2026-03-05 14:43:58', 0);
INSERT INTO `operation_log` VALUES (2608, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '172.31.128.1', 1, NULL, 7, '2026-03-05 14:44:00', '2026-03-05 14:44:00', 0);
INSERT INTO `operation_log` VALUES (2609, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 14:44:06', '2026-03-05 14:44:06', 0);
INSERT INTO `operation_log` VALUES (2610, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 14:44:37', '2026-03-05 14:44:37', 0);
INSERT INTO `operation_log` VALUES (2611, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 14:45:07', '2026-03-05 14:45:07', 0);
INSERT INTO `operation_log` VALUES (2612, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 14:46:07', '2026-03-05 14:46:07', 0);
INSERT INTO `operation_log` VALUES (2613, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 14:46:37', '2026-03-05 14:46:37', 0);
INSERT INTO `operation_log` VALUES (2614, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 14:47:07', '2026-03-05 14:47:07', 0);
INSERT INTO `operation_log` VALUES (2615, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 14:47:36', '2026-03-05 14:47:36', 0);
INSERT INTO `operation_log` VALUES (2616, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 14:47:37', '2026-03-05 14:47:37', 0);
INSERT INTO `operation_log` VALUES (2617, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '172.31.128.1', 1, NULL, 12, '2026-03-05 14:47:37', '2026-03-05 14:47:37', 0);
INSERT INTO `operation_log` VALUES (2618, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 14:47:39', '2026-03-05 14:47:39', 0);
INSERT INTO `operation_log` VALUES (2619, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 14:49:38', '2026-03-05 14:49:38', 0);
INSERT INTO `operation_log` VALUES (2620, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 14:51:45', '2026-03-05 14:51:45', 0);
INSERT INTO `operation_log` VALUES (2621, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 14:51:57', '2026-03-05 14:51:57', 0);
INSERT INTO `operation_log` VALUES (2622, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 14:53:42', '2026-03-05 14:53:42', 0);
INSERT INTO `operation_log` VALUES (2623, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 11, '2026-03-05 14:57:03', '2026-03-05 14:57:03', 0);
INSERT INTO `operation_log` VALUES (2624, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 15:07:06', '2026-03-05 15:07:06', 0);
INSERT INTO `operation_log` VALUES (2625, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 17, '2026-03-05 15:07:07', '2026-03-05 15:07:07', 0);
INSERT INTO `operation_log` VALUES (2626, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 15, '2026-03-05 15:07:10', '2026-03-05 15:07:10', 0);
INSERT INTO `operation_log` VALUES (2627, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 15:07:19', '2026-03-05 15:07:19', 0);
INSERT INTO `operation_log` VALUES (2628, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '172.31.128.1', 1, NULL, 8, '2026-03-05 15:07:22', '2026-03-05 15:07:22', 0);
INSERT INTO `operation_log` VALUES (2629, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 15:07:25', '2026-03-05 15:07:25', 0);
INSERT INTO `operation_log` VALUES (2630, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:07:37', '2026-03-05 15:07:37', 0);
INSERT INTO `operation_log` VALUES (2631, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 15:11:50', '2026-03-05 15:11:50', 0);
INSERT INTO `operation_log` VALUES (2632, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 15:12:32', '2026-03-05 15:12:32', 0);
INSERT INTO `operation_log` VALUES (2633, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 7, '2026-03-05 15:12:33', '2026-03-05 15:12:33', 0);
INSERT INTO `operation_log` VALUES (2634, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:16:40', '2026-03-05 15:16:40', 0);
INSERT INTO `operation_log` VALUES (2635, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:16:50', '2026-03-05 15:16:50', 0);
INSERT INTO `operation_log` VALUES (2636, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:17:41', '2026-03-05 15:17:41', 0);
INSERT INTO `operation_log` VALUES (2637, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:17:50', '2026-03-05 15:17:50', 0);
INSERT INTO `operation_log` VALUES (2638, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:18:42', '2026-03-05 15:18:42', 0);
INSERT INTO `operation_log` VALUES (2639, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:18:50', '2026-03-05 15:18:50', 0);
INSERT INTO `operation_log` VALUES (2640, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 15:19:43', '2026-03-05 15:19:43', 0);
INSERT INTO `operation_log` VALUES (2641, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:19:50', '2026-03-05 15:19:50', 0);
INSERT INTO `operation_log` VALUES (2642, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:20:03', '2026-03-05 15:20:03', 0);
INSERT INTO `operation_log` VALUES (2643, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 15:21:03', '2026-03-05 15:21:03', 0);
INSERT INTO `operation_log` VALUES (2644, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:25:00', '2026-03-05 15:25:00', 0);
INSERT INTO `operation_log` VALUES (2645, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '172.31.128.1', 1, NULL, 3, '2026-03-05 15:25:10', '2026-03-05 15:25:10', 0);
INSERT INTO `operation_log` VALUES (2646, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 15:25:11', '2026-03-05 15:25:11', 0);
INSERT INTO `operation_log` VALUES (2647, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 17, '2026-03-05 15:25:15', '2026-03-05 15:25:15', 0);
INSERT INTO `operation_log` VALUES (2648, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 17, '2026-03-05 15:25:15', '2026-03-05 15:25:15', 0);
INSERT INTO `operation_log` VALUES (2649, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 15:25:16', '2026-03-05 15:25:16', 0);
INSERT INTO `operation_log` VALUES (2650, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '172.31.128.1', 1, NULL, 44, '2026-03-05 15:25:16', '2026-03-05 15:25:16', 0);
INSERT INTO `operation_log` VALUES (2651, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 9, '2026-03-05 15:25:16', '2026-03-05 15:25:16', 0);
INSERT INTO `operation_log` VALUES (2652, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-05]', '172.31.128.1', 1, NULL, 12, '2026-03-05 15:25:16', '2026-03-05 15:25:16', 0);
INSERT INTO `operation_log` VALUES (2653, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 1, NULL, 31, '2026-03-05 15:25:16', '2026-03-05 15:25:16', 0);
INSERT INTO `operation_log` VALUES (2654, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 15:25:30', '2026-03-05 15:25:30', 0);
INSERT INTO `operation_log` VALUES (2655, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 9, '2026-03-05 15:25:31', '2026-03-05 15:25:31', 0);
INSERT INTO `operation_log` VALUES (2656, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 15:25:39', '2026-03-05 15:25:39', 0);
INSERT INTO `operation_log` VALUES (2657, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:25:42', '2026-03-05 15:25:42', 0);
INSERT INTO `operation_log` VALUES (2658, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '172.31.128.1', 1, NULL, 9, '2026-03-05 15:25:54', '2026-03-05 15:25:54', 0);
INSERT INTO `operation_log` VALUES (2659, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:27:37', '2026-03-05 15:27:37', 0);
INSERT INTO `operation_log` VALUES (2660, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 15:27:41', '2026-03-05 15:27:41', 0);
INSERT INTO `operation_log` VALUES (2661, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:27:45', '2026-03-05 15:27:45', 0);
INSERT INTO `operation_log` VALUES (2662, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:27:45', '2026-03-05 15:27:45', 0);
INSERT INTO `operation_log` VALUES (2663, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:27:45', '2026-03-05 15:27:45', 0);
INSERT INTO `operation_log` VALUES (2664, 1, NULL, 3, '财务管理', '财务管理查询', 'POST', '/api/front/finance/records/page', '[1, 10, FinanceRecordQueryDTO(accountId=null, categoryId=null, recordType=null, startDate=null, endDate=null)]', '172.31.128.1', 1, NULL, 4, '2026-03-05 15:27:45', '2026-03-05 15:27:45', 0);
INSERT INTO `operation_log` VALUES (2665, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:27:45', '2026-03-05 15:27:45', 0);
INSERT INTO `operation_log` VALUES (2666, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:27:46', '2026-03-05 15:27:46', 0);
INSERT INTO `operation_log` VALUES (2667, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 1, NULL, 3, '2026-03-05 15:27:46', '2026-03-05 15:27:46', 0);
INSERT INTO `operation_log` VALUES (2668, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:27:46', '2026-03-05 15:27:46', 0);
INSERT INTO `operation_log` VALUES (2669, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:28:07', '2026-03-05 15:28:07', 0);
INSERT INTO `operation_log` VALUES (2670, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 15:28:14', '2026-03-05 15:28:14', 0);
INSERT INTO `operation_log` VALUES (2671, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[null, null]', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:28:15', '2026-03-05 15:28:15', 0);
INSERT INTO `operation_log` VALUES (2672, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 1, NULL, 13, '2026-03-05 15:28:15', '2026-03-05 15:28:15', 0);
INSERT INTO `operation_log` VALUES (2673, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:29:08', '2026-03-05 15:29:08', 0);
INSERT INTO `operation_log` VALUES (2674, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 15:29:37', '2026-03-05 15:29:37', 0);
INSERT INTO `operation_log` VALUES (2675, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:30:38', '2026-03-05 15:30:38', 0);
INSERT INTO `operation_log` VALUES (2676, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:31:08', '2026-03-05 15:31:08', 0);
INSERT INTO `operation_log` VALUES (2677, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:31:50', '2026-03-05 15:31:50', 0);
INSERT INTO `operation_log` VALUES (2678, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:32:50', '2026-03-05 15:32:50', 0);
INSERT INTO `operation_log` VALUES (2679, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:33:50', '2026-03-05 15:33:50', 0);
INSERT INTO `operation_log` VALUES (2680, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:34:50', '2026-03-05 15:34:50', 0);
INSERT INTO `operation_log` VALUES (2681, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:35:50', '2026-03-05 15:35:50', 0);
INSERT INTO `operation_log` VALUES (2682, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:36:50', '2026-03-05 15:36:50', 0);
INSERT INTO `operation_log` VALUES (2683, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:37:50', '2026-03-05 15:37:50', 0);
INSERT INTO `operation_log` VALUES (2684, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 15:38:50', '2026-03-05 15:38:50', 0);
INSERT INTO `operation_log` VALUES (2685, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 15:39:24', '2026-03-05 15:39:24', 0);
INSERT INTO `operation_log` VALUES (2686, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:39:38', '2026-03-05 15:39:38', 0);
INSERT INTO `operation_log` VALUES (2687, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:40:08', '2026-03-05 15:40:08', 0);
INSERT INTO `operation_log` VALUES (2688, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 15:40:38', '2026-03-05 15:40:38', 0);
INSERT INTO `operation_log` VALUES (2689, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:41:39', '2026-03-05 15:41:39', 0);
INSERT INTO `operation_log` VALUES (2690, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:42:40', '2026-03-05 15:42:40', 0);
INSERT INTO `operation_log` VALUES (2691, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:43:41', '2026-03-05 15:43:41', 0);
INSERT INTO `operation_log` VALUES (2692, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:44:42', '2026-03-05 15:44:42', 0);
INSERT INTO `operation_log` VALUES (2693, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:45:43', '2026-03-05 15:45:43', 0);
INSERT INTO `operation_log` VALUES (2694, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 15:46:16', '2026-03-05 15:46:16', 0);
INSERT INTO `operation_log` VALUES (2695, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 15:46:38', '2026-03-05 15:46:38', 0);
INSERT INTO `operation_log` VALUES (2696, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 11, '2026-03-05 15:47:08', '2026-03-05 15:47:08', 0);
INSERT INTO `operation_log` VALUES (2697, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:47:50', '2026-03-05 15:47:50', 0);
INSERT INTO `operation_log` VALUES (2698, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 10, '2026-03-05 15:48:08', '2026-03-05 15:48:08', 0);
INSERT INTO `operation_log` VALUES (2699, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:48:38', '2026-03-05 15:48:38', 0);
INSERT INTO `operation_log` VALUES (2700, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:49:08', '2026-03-05 15:49:08', 0);
INSERT INTO `operation_log` VALUES (2701, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:49:50', '2026-03-05 15:49:50', 0);
INSERT INTO `operation_log` VALUES (2702, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:50:08', '2026-03-05 15:50:08', 0);
INSERT INTO `operation_log` VALUES (2703, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:50:38', '2026-03-05 15:50:38', 0);
INSERT INTO `operation_log` VALUES (2704, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:51:08', '2026-03-05 15:51:08', 0);
INSERT INTO `operation_log` VALUES (2705, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:51:48', '2026-03-05 15:51:48', 0);
INSERT INTO `operation_log` VALUES (2706, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '172.31.128.1', 1, NULL, 6, '2026-03-05 15:51:50', '2026-03-05 15:51:50', 0);
INSERT INTO `operation_log` VALUES (2707, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 4, '2026-03-05 15:51:53', '2026-03-05 15:51:53', 0);
INSERT INTO `operation_log` VALUES (2708, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 3, '2026-03-05 15:51:53', '2026-03-05 15:51:53', 0);
INSERT INTO `operation_log` VALUES (2709, 1, NULL, 4, '任务管理', '任务管理修改', 'PUT', '/api/front/task/7/status', '[7, 0]', '172.31.128.1', 1, NULL, 119, '2026-03-05 15:52:00', '2026-03-05 15:52:00', 0);
INSERT INTO `operation_log` VALUES (2710, 1, NULL, 3, '任务管理', '任务管理查询', 'POST', '/api/front/task/list', '[1, 10, TaskQueryDTO(taskName=, taskType=null, priority=null, status=null, userId=null, startTimeBegin=null, startTimeEnd=null, endTimeBegin=null, endTimeEnd=null)]', '172.31.128.1', 1, NULL, 3, '2026-03-05 15:52:00', '2026-03-05 15:52:00', 0);
INSERT INTO `operation_log` VALUES (2711, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 15:52:01', '2026-03-05 15:52:01', 0);
INSERT INTO `operation_log` VALUES (2712, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:52:03', '2026-03-05 15:52:03', 0);
INSERT INTO `operation_log` VALUES (2713, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 15:52:03', '2026-03-05 15:52:03', 0);
INSERT INTO `operation_log` VALUES (2714, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:52:34', '2026-03-05 15:52:34', 0);
INSERT INTO `operation_log` VALUES (2715, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 15:53:04', '2026-03-05 15:53:04', 0);
INSERT INTO `operation_log` VALUES (2716, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:53:34', '2026-03-05 15:53:34', 0);
INSERT INTO `operation_log` VALUES (2717, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:54:04', '2026-03-05 15:54:04', 0);
INSERT INTO `operation_log` VALUES (2718, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 15:54:34', '2026-03-05 15:54:34', 0);
INSERT INTO `operation_log` VALUES (2719, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 15:55:04', '2026-03-05 15:55:04', 0);
INSERT INTO `operation_log` VALUES (2720, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:55:34', '2026-03-05 15:55:34', 0);
INSERT INTO `operation_log` VALUES (2721, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 15:56:35', '2026-03-05 15:56:35', 0);
INSERT INTO `operation_log` VALUES (2722, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 22, '2026-03-05 15:57:37', '2026-03-05 15:57:37', 0);
INSERT INTO `operation_log` VALUES (2723, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 15:58:37', '2026-03-05 15:58:37', 0);
INSERT INTO `operation_log` VALUES (2724, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 15:59:38', '2026-03-05 15:59:38', 0);
INSERT INTO `operation_log` VALUES (2725, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 16:00:39', '2026-03-05 16:00:39', 0);
INSERT INTO `operation_log` VALUES (2726, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 16:01:40', '2026-03-05 16:01:40', 0);
INSERT INTO `operation_log` VALUES (2727, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 7, '2026-03-05 16:02:41', '2026-03-05 16:02:41', 0);
INSERT INTO `operation_log` VALUES (2728, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 16:03:42', '2026-03-05 16:03:42', 0);
INSERT INTO `operation_log` VALUES (2729, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 7, '2026-03-05 16:04:29', '2026-03-05 16:04:29', 0);
INSERT INTO `operation_log` VALUES (2730, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:04:34', '2026-03-05 16:04:34', 0);
INSERT INTO `operation_log` VALUES (2731, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 16:05:04', '2026-03-05 16:05:04', 0);
INSERT INTO `operation_log` VALUES (2732, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 16:05:33', '2026-03-05 16:05:33', 0);
INSERT INTO `operation_log` VALUES (2733, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:06:03', '2026-03-05 16:06:03', 0);
INSERT INTO `operation_log` VALUES (2734, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:06:34', '2026-03-05 16:06:34', 0);
INSERT INTO `operation_log` VALUES (2735, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 16:07:04', '2026-03-05 16:07:04', 0);
INSERT INTO `operation_log` VALUES (2736, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 16:07:50', '2026-03-05 16:07:50', 0);
INSERT INTO `operation_log` VALUES (2737, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:08:50', '2026-03-05 16:08:50', 0);
INSERT INTO `operation_log` VALUES (2738, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 16:09:04', '2026-03-05 16:09:04', 0);
INSERT INTO `operation_log` VALUES (2739, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 16:09:34', '2026-03-05 16:09:34', 0);
INSERT INTO `operation_log` VALUES (2740, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 16:10:35', '2026-03-05 16:10:35', 0);
INSERT INTO `operation_log` VALUES (2741, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:11:36', '2026-03-05 16:11:36', 0);
INSERT INTO `operation_log` VALUES (2742, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 16:12:37', '2026-03-05 16:12:37', 0);
INSERT INTO `operation_log` VALUES (2743, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:13:38', '2026-03-05 16:13:38', 0);
INSERT INTO `operation_log` VALUES (2744, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 7, '2026-03-05 16:14:39', '2026-03-05 16:14:39', 0);
INSERT INTO `operation_log` VALUES (2745, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:15:40', '2026-03-05 16:15:40', 0);
INSERT INTO `operation_log` VALUES (2746, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:16:41', '2026-03-05 16:16:41', 0);
INSERT INTO `operation_log` VALUES (2747, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 16:17:42', '2026-03-05 16:17:42', 0);
INSERT INTO `operation_log` VALUES (2748, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 12, '2026-03-05 16:18:14', '2026-03-05 16:18:14', 0);
INSERT INTO `operation_log` VALUES (2749, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:18:33', '2026-03-05 16:18:33', 0);
INSERT INTO `operation_log` VALUES (2750, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 16:19:04', '2026-03-05 16:19:04', 0);
INSERT INTO `operation_log` VALUES (2751, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 16:19:34', '2026-03-05 16:19:34', 0);
INSERT INTO `operation_log` VALUES (2752, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 16:20:35', '2026-03-05 16:20:35', 0);
INSERT INTO `operation_log` VALUES (2753, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:21:36', '2026-03-05 16:21:36', 0);
INSERT INTO `operation_log` VALUES (2754, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:22:37', '2026-03-05 16:22:37', 0);
INSERT INTO `operation_log` VALUES (2755, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:23:38', '2026-03-05 16:23:38', 0);
INSERT INTO `operation_log` VALUES (2756, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 16:24:39', '2026-03-05 16:24:39', 0);
INSERT INTO `operation_log` VALUES (2757, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 16:25:33', '2026-03-05 16:25:33', 0);
INSERT INTO `operation_log` VALUES (2758, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:26:03', '2026-03-05 16:26:03', 0);
INSERT INTO `operation_log` VALUES (2759, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 16:26:34', '2026-03-05 16:26:34', 0);
INSERT INTO `operation_log` VALUES (2760, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 16:27:04', '2026-03-05 16:27:04', 0);
INSERT INTO `operation_log` VALUES (2761, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:27:34', '2026-03-05 16:27:34', 0);
INSERT INTO `operation_log` VALUES (2762, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 9, '2026-03-05 16:28:24', '2026-03-05 16:28:24', 0);
INSERT INTO `operation_log` VALUES (2763, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 16:28:34', '2026-03-05 16:28:34', 0);
INSERT INTO `operation_log` VALUES (2764, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:29:04', '2026-03-05 16:29:04', 0);
INSERT INTO `operation_log` VALUES (2765, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 16:29:34', '2026-03-05 16:29:34', 0);
INSERT INTO `operation_log` VALUES (2766, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:30:35', '2026-03-05 16:30:35', 0);
INSERT INTO `operation_log` VALUES (2767, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:31:36', '2026-03-05 16:31:36', 0);
INSERT INTO `operation_log` VALUES (2768, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 16:32:37', '2026-03-05 16:32:37', 0);
INSERT INTO `operation_log` VALUES (2769, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:33:38', '2026-03-05 16:33:38', 0);
INSERT INTO `operation_log` VALUES (2770, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 16:34:39', '2026-03-05 16:34:39', 0);
INSERT INTO `operation_log` VALUES (2771, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:35:40', '2026-03-05 16:35:40', 0);
INSERT INTO `operation_log` VALUES (2772, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:36:41', '2026-03-05 16:36:41', 0);
INSERT INTO `operation_log` VALUES (2773, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 16:37:42', '2026-03-05 16:37:42', 0);
INSERT INTO `operation_log` VALUES (2774, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:38:43', '2026-03-05 16:38:43', 0);
INSERT INTO `operation_log` VALUES (2775, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 16:39:44', '2026-03-05 16:39:44', 0);
INSERT INTO `operation_log` VALUES (2776, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:40:45', '2026-03-05 16:40:45', 0);
INSERT INTO `operation_log` VALUES (2777, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 16:41:46', '2026-03-05 16:41:46', 0);
INSERT INTO `operation_log` VALUES (2778, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:42:47', '2026-03-05 16:42:47', 0);
INSERT INTO `operation_log` VALUES (2779, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:43:48', '2026-03-05 16:43:48', 0);
INSERT INTO `operation_log` VALUES (2780, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 16:44:49', '2026-03-05 16:44:49', 0);
INSERT INTO `operation_log` VALUES (2781, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:45:50', '2026-03-05 16:45:50', 0);
INSERT INTO `operation_log` VALUES (2782, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 16:46:50', '2026-03-05 16:46:50', 0);
INSERT INTO `operation_log` VALUES (2783, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 16:47:50', '2026-03-05 16:47:50', 0);
INSERT INTO `operation_log` VALUES (2784, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 16:48:50', '2026-03-05 16:48:50', 0);
INSERT INTO `operation_log` VALUES (2785, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:49:50', '2026-03-05 16:49:50', 0);
INSERT INTO `operation_log` VALUES (2786, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 16:50:41', '2026-03-05 16:50:41', 0);
INSERT INTO `operation_log` VALUES (2787, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 693, '2026-03-05 16:50:42', '2026-03-05 16:50:42', 0);
INSERT INTO `operation_log` VALUES (2788, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 7, '2026-03-05 16:51:12', '2026-03-05 16:51:12', 0);
INSERT INTO `operation_log` VALUES (2789, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:52:12', '2026-03-05 16:52:12', 0);
INSERT INTO `operation_log` VALUES (2790, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:52:42', '2026-03-05 16:52:42', 0);
INSERT INTO `operation_log` VALUES (2791, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:54:12', '2026-03-05 16:54:12', 0);
INSERT INTO `operation_log` VALUES (2792, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 16:54:42', '2026-03-05 16:54:42', 0);
INSERT INTO `operation_log` VALUES (2793, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 16:55:12', '2026-03-05 16:55:12', 0);
INSERT INTO `operation_log` VALUES (2794, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 16:55:42', '2026-03-05 16:55:42', 0);
INSERT INTO `operation_log` VALUES (2795, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:57:44', '2026-03-05 16:57:44', 0);
INSERT INTO `operation_log` VALUES (2796, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 16:58:45', '2026-03-05 16:58:45', 0);
INSERT INTO `operation_log` VALUES (2797, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:03:50', '2026-03-05 17:03:50', 0);
INSERT INTO `operation_log` VALUES (2798, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 17:05:50', '2026-03-05 17:05:50', 0);
INSERT INTO `operation_log` VALUES (2799, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:06:50', '2026-03-05 17:06:50', 0);
INSERT INTO `operation_log` VALUES (2800, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 17:08:50', '2026-03-05 17:08:50', 0);
INSERT INTO `operation_log` VALUES (2801, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:09:50', '2026-03-05 17:09:50', 0);
INSERT INTO `operation_log` VALUES (2802, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 17:10:50', '2026-03-05 17:10:50', 0);
INSERT INTO `operation_log` VALUES (2803, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:11:50', '2026-03-05 17:11:50', 0);
INSERT INTO `operation_log` VALUES (2804, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:13:50', '2026-03-05 17:13:50', 0);
INSERT INTO `operation_log` VALUES (2805, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:17:50', '2026-03-05 17:17:50', 0);
INSERT INTO `operation_log` VALUES (2806, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:18:50', '2026-03-05 17:18:50', 0);
INSERT INTO `operation_log` VALUES (2807, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:19:50', '2026-03-05 17:19:50', 0);
INSERT INTO `operation_log` VALUES (2808, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:20:13', '2026-03-05 17:20:13', 0);
INSERT INTO `operation_log` VALUES (2809, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:23:13', '2026-03-05 17:23:13', 0);
INSERT INTO `operation_log` VALUES (2810, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:25:13', '2026-03-05 17:25:13', 0);
INSERT INTO `operation_log` VALUES (2811, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 17:25:55', '2026-03-05 17:25:55', 0);
INSERT INTO `operation_log` VALUES (2812, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-05]', '172.31.128.1', 1, NULL, 28, '2026-03-05 17:26:01', '2026-03-05 17:26:01', 0);
INSERT INTO `operation_log` VALUES (2813, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 17:29:49', '2026-03-05 17:29:49', 0);
INSERT INTO `operation_log` VALUES (2814, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 17:30:49', '2026-03-05 17:30:49', 0);
INSERT INTO `operation_log` VALUES (2815, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 35, '2026-03-05 17:39:19', '2026-03-05 17:39:19', 0);
INSERT INTO `operation_log` VALUES (2816, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/today/overview', '', '172.31.128.1', 1, NULL, 82, '2026-03-05 17:39:20', '2026-03-05 17:39:20', 0);
INSERT INTO `operation_log` VALUES (2817, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:39:48', '2026-03-05 17:39:48', 0);
INSERT INTO `operation_log` VALUES (2818, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 17:40:19', '2026-03-05 17:40:19', 0);
INSERT INTO `operation_log` VALUES (2819, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:40:49', '2026-03-05 17:40:49', 0);
INSERT INTO `operation_log` VALUES (2820, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 17:41:19', '2026-03-05 17:41:19', 0);
INSERT INTO `operation_log` VALUES (2821, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 17:41:48', '2026-03-05 17:41:48', 0);
INSERT INTO `operation_log` VALUES (2822, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 17:42:19', '2026-03-05 17:42:19', 0);
INSERT INTO `operation_log` VALUES (2823, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:42:48', '2026-03-05 17:42:48', 0);
INSERT INTO `operation_log` VALUES (2824, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:43:19', '2026-03-05 17:43:19', 0);
INSERT INTO `operation_log` VALUES (2825, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 17:43:49', '2026-03-05 17:43:49', 0);
INSERT INTO `operation_log` VALUES (2826, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:44:18', '2026-03-05 17:44:18', 0);
INSERT INTO `operation_log` VALUES (2827, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:44:48', '2026-03-05 17:44:48', 0);
INSERT INTO `operation_log` VALUES (2828, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:45:19', '2026-03-05 17:45:19', 0);
INSERT INTO `operation_log` VALUES (2829, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:45:49', '2026-03-05 17:45:49', 0);
INSERT INTO `operation_log` VALUES (2830, 1, NULL, 3, '财务管理', '财务管理新增', 'POST', '/api/front/finance/records', '[FinanceRecordCreateDTO(accountId=1, categoryId=null, recordType=2, amount=22, recordDate=2026-03-05, remark=晚饭)]', '172.31.128.1', 1, NULL, 118, '2026-03-05 17:46:04', '2026-03-05 17:46:04', 0);
INSERT INTO `operation_log` VALUES (2831, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:46:18', '2026-03-05 17:46:18', 0);
INSERT INTO `operation_log` VALUES (2832, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:46:49', '2026-03-05 17:46:49', 0);
INSERT INTO `operation_log` VALUES (2833, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 17:47:19', '2026-03-05 17:47:19', 0);
INSERT INTO `operation_log` VALUES (2834, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 17:47:49', '2026-03-05 17:47:49', 0);
INSERT INTO `operation_log` VALUES (2835, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 17:48:19', '2026-03-05 17:48:19', 0);
INSERT INTO `operation_log` VALUES (2836, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 17:48:49', '2026-03-05 17:48:49', 0);
INSERT INTO `operation_log` VALUES (2837, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:49:19', '2026-03-05 17:49:19', 0);
INSERT INTO `operation_log` VALUES (2838, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:49:49', '2026-03-05 17:49:49', 0);
INSERT INTO `operation_log` VALUES (2839, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 17:50:48', '2026-03-05 17:50:48', 0);
INSERT INTO `operation_log` VALUES (2840, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 17:51:19', '2026-03-05 17:51:19', 0);
INSERT INTO `operation_log` VALUES (2841, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:51:49', '2026-03-05 17:51:49', 0);
INSERT INTO `operation_log` VALUES (2842, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 17:52:19', '2026-03-05 17:52:19', 0);
INSERT INTO `operation_log` VALUES (2843, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:52:50', '2026-03-05 17:52:50', 0);
INSERT INTO `operation_log` VALUES (2844, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 17:53:50', '2026-03-05 17:53:50', 0);
INSERT INTO `operation_log` VALUES (2845, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:54:50', '2026-03-05 17:54:50', 0);
INSERT INTO `operation_log` VALUES (2846, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:55:50', '2026-03-05 17:55:50', 0);
INSERT INTO `operation_log` VALUES (2847, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 17:56:50', '2026-03-05 17:56:50', 0);
INSERT INTO `operation_log` VALUES (2848, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 17:57:50', '2026-03-05 17:57:50', 0);
INSERT INTO `operation_log` VALUES (2849, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 17:58:50', '2026-03-05 17:58:50', 0);
INSERT INTO `operation_log` VALUES (2850, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 17:59:37', '2026-03-05 17:59:37', 0);
INSERT INTO `operation_log` VALUES (2851, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 17:59:49', '2026-03-05 17:59:49', 0);
INSERT INTO `operation_log` VALUES (2852, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:00:19', '2026-03-05 18:00:19', 0);
INSERT INTO `operation_log` VALUES (2853, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:00:50', '2026-03-05 18:00:50', 0);
INSERT INTO `operation_log` VALUES (2854, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:01:50', '2026-03-05 18:01:50', 0);
INSERT INTO `operation_log` VALUES (2855, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:02:50', '2026-03-05 18:02:50', 0);
INSERT INTO `operation_log` VALUES (2856, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 18:03:50', '2026-03-05 18:03:50', 0);
INSERT INTO `operation_log` VALUES (2857, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:04:50', '2026-03-05 18:04:50', 0);
INSERT INTO `operation_log` VALUES (2858, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:05:50', '2026-03-05 18:05:50', 0);
INSERT INTO `operation_log` VALUES (2859, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 18:06:24', '2026-03-05 18:06:24', 0);
INSERT INTO `operation_log` VALUES (2860, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:06:49', '2026-03-05 18:06:49', 0);
INSERT INTO `operation_log` VALUES (2861, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 11, '2026-03-05 18:07:19', '2026-03-05 18:07:19', 0);
INSERT INTO `operation_log` VALUES (2862, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:07:49', '2026-03-05 18:07:49', 0);
INSERT INTO `operation_log` VALUES (2863, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:08:50', '2026-03-05 18:08:50', 0);
INSERT INTO `operation_log` VALUES (2864, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:09:19', '2026-03-05 18:09:19', 0);
INSERT INTO `operation_log` VALUES (2865, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:09:49', '2026-03-05 18:09:49', 0);
INSERT INTO `operation_log` VALUES (2866, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:10:19', '2026-03-05 18:10:19', 0);
INSERT INTO `operation_log` VALUES (2867, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:10:49', '2026-03-05 18:10:49', 0);
INSERT INTO `operation_log` VALUES (2868, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:11:19', '2026-03-05 18:11:19', 0);
INSERT INTO `operation_log` VALUES (2869, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:11:50', '2026-03-05 18:11:50', 0);
INSERT INTO `operation_log` VALUES (2870, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 8, '2026-03-05 18:12:23', '2026-03-05 18:12:23', 0);
INSERT INTO `operation_log` VALUES (2871, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:12:49', '2026-03-05 18:12:49', 0);
INSERT INTO `operation_log` VALUES (2872, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:13:19', '2026-03-05 18:13:19', 0);
INSERT INTO `operation_log` VALUES (2873, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:13:49', '2026-03-05 18:13:49', 0);
INSERT INTO `operation_log` VALUES (2874, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:14:50', '2026-03-05 18:14:50', 0);
INSERT INTO `operation_log` VALUES (2875, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:15:50', '2026-03-05 18:15:50', 0);
INSERT INTO `operation_log` VALUES (2876, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 18:16:22', '2026-03-05 18:16:22', 0);
INSERT INTO `operation_log` VALUES (2877, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 18:16:35', '2026-03-05 18:16:35', 0);
INSERT INTO `operation_log` VALUES (2878, 1, NULL, 6, '任务管理', '任务管理查询', 'GET', '/api/front/task/today', '', '172.31.128.1', 1, NULL, 6, '2026-03-05 18:16:53', '2026-03-05 18:16:53', 0);
INSERT INTO `operation_log` VALUES (2879, 1, NULL, 6, '日程管理', '日程管理查询', 'GET', '/api/front/schedule/date', '[2026-03-05]', '172.31.128.1', 1, NULL, 6, '2026-03-05 18:16:53', '2026-03-05 18:16:53', 0);
INSERT INTO `operation_log` VALUES (2880, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/dashboard/summary', '', '172.31.128.1', 1, NULL, 249, '2026-03-05 18:16:53', '2026-03-05 18:16:53', 0);
INSERT INTO `operation_log` VALUES (2881, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 9, '2026-03-05 18:16:54', '2026-03-05 18:16:54', 0);
INSERT INTO `operation_log` VALUES (2882, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 1, NULL, 16, '2026-03-05 18:16:54', '2026-03-05 18:16:54', 0);
INSERT INTO `operation_log` VALUES (2883, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 16, '2026-03-05 18:16:54', '2026-03-05 18:16:54', 0);
INSERT INTO `operation_log` VALUES (2884, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/folders/children', '[0]', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:16:54', '2026-03-05 18:16:54', 0);
INSERT INTO `operation_log` VALUES (2885, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:17:04', '2026-03-05 18:17:04', 0);
INSERT INTO `operation_log` VALUES (2886, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:17:34', '2026-03-05 18:17:34', 0);
INSERT INTO `operation_log` VALUES (2887, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:18:04', '2026-03-05 18:18:04', 0);
INSERT INTO `operation_log` VALUES (2888, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:18:34', '2026-03-05 18:18:34', 0);
INSERT INTO `operation_log` VALUES (2889, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 18:19:04', '2026-03-05 18:19:04', 0);
INSERT INTO `operation_log` VALUES (2890, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:19:34', '2026-03-05 18:19:34', 0);
INSERT INTO `operation_log` VALUES (2891, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:20:04', '2026-03-05 18:20:04', 0);
INSERT INTO `operation_log` VALUES (2892, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:20:34', '2026-03-05 18:20:34', 0);
INSERT INTO `operation_log` VALUES (2893, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:21:05', '2026-03-05 18:21:05', 0);
INSERT INTO `operation_log` VALUES (2894, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:21:35', '2026-03-05 18:21:35', 0);
INSERT INTO `operation_log` VALUES (2895, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:22:36', '2026-03-05 18:22:36', 0);
INSERT INTO `operation_log` VALUES (2896, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:23:37', '2026-03-05 18:23:37', 0);
INSERT INTO `operation_log` VALUES (2897, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:24:38', '2026-03-05 18:24:38', 0);
INSERT INTO `operation_log` VALUES (2898, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '172.31.128.1', 1, NULL, 9, '2026-03-05 18:24:56', '2026-03-05 18:24:56', 0);
INSERT INTO `operation_log` VALUES (2899, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:24:56', '2026-03-05 18:24:56', 0);
INSERT INTO `operation_log` VALUES (2900, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 7, '2026-03-05 18:24:56', '2026-03-05 18:24:56', 0);
INSERT INTO `operation_log` VALUES (2901, 1, NULL, 3, '财务管理', '财务管理查询', 'POST', '/api/front/finance/records/page', '[1, 10, FinanceRecordQueryDTO(accountId=null, categoryId=null, recordType=null, startDate=null, endDate=null)]', '172.31.128.1', 1, NULL, 184, '2026-03-05 18:24:56', '2026-03-05 18:24:56', 0);
INSERT INTO `operation_log` VALUES (2902, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 4, '2026-03-05 18:24:56', '2026-03-05 18:24:56', 0);
INSERT INTO `operation_log` VALUES (2903, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:24:56', '2026-03-05 18:24:56', 0);
INSERT INTO `operation_log` VALUES (2904, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 1, NULL, 0, '2026-03-05 18:24:57', '2026-03-05 18:24:57', 0);
INSERT INTO `operation_log` VALUES (2905, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:24:57', '2026-03-05 18:24:57', 0);
INSERT INTO `operation_log` VALUES (2906, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:25:04', '2026-03-05 18:25:04', 0);
INSERT INTO `operation_log` VALUES (2907, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 18:25:08', '2026-03-05 18:25:08', 0);
INSERT INTO `operation_log` VALUES (2908, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:25:35', '2026-03-05 18:25:35', 0);
INSERT INTO `operation_log` VALUES (2909, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[2]', '172.31.128.1', 1, NULL, 3, '2026-03-05 18:26:02', '2026-03-05 18:26:02', 0);
INSERT INTO `operation_log` VALUES (2910, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/categories/by-type', '[1]', '172.31.128.1', 1, NULL, 3, '2026-03-05 18:26:02', '2026-03-05 18:26:02', 0);
INSERT INTO `operation_log` VALUES (2911, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/accounts', '', '172.31.128.1', 1, NULL, 5, '2026-03-05 18:26:02', '2026-03-05 18:26:02', 0);
INSERT INTO `operation_log` VALUES (2912, 1, NULL, 3, '财务管理', '财务管理查询', 'POST', '/api/front/finance/records/page', '[1, 10, FinanceRecordQueryDTO(accountId=null, categoryId=null, recordType=null, startDate=null, endDate=null)]', '172.31.128.1', 1, NULL, 9, '2026-03-05 18:26:02', '2026-03-05 18:26:02', 0);
INSERT INTO `operation_log` VALUES (2913, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:26:03', '2026-03-05 18:26:03', 0);
INSERT INTO `operation_log` VALUES (2914, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:26:03', '2026-03-05 18:26:03', 0);
INSERT INTO `operation_log` VALUES (2915, 1, NULL, 6, '财务管理', '财务管理查询', 'GET', '/api/front/finance/budgets', '[2026, 3]', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:26:03', '2026-03-05 18:26:03', 0);
INSERT INTO `operation_log` VALUES (2916, 1, NULL, 6, '财务管理', '财务管理操作', 'GET', '/api/front/finance/records/sum-by-category', '[2, 2026-03-01, 2026-03-30]', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:26:03', '2026-03-05 18:26:03', 0);
INSERT INTO `operation_log` VALUES (2917, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:26:04', '2026-03-05 18:26:04', 0);
INSERT INTO `operation_log` VALUES (2918, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:26:35', '2026-03-05 18:26:35', 0);
INSERT INTO `operation_log` VALUES (2919, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:27:05', '2026-03-05 18:27:05', 0);
INSERT INTO `operation_log` VALUES (2920, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:27:50', '2026-03-05 18:27:50', 0);
INSERT INTO `operation_log` VALUES (2921, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:28:50', '2026-03-05 18:28:50', 0);
INSERT INTO `operation_log` VALUES (2922, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:29:50', '2026-03-05 18:29:50', 0);
INSERT INTO `operation_log` VALUES (2923, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:30:50', '2026-03-05 18:30:50', 0);
INSERT INTO `operation_log` VALUES (2924, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 3, '2026-03-05 18:31:50', '2026-03-05 18:31:50', 0);
INSERT INTO `operation_log` VALUES (2925, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 4, '2026-03-05 18:32:50', '2026-03-05 18:32:50', 0);
INSERT INTO `operation_log` VALUES (2926, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 2, '2026-03-05 18:33:50', '2026-03-05 18:33:50', 0);
INSERT INTO `operation_log` VALUES (2927, 1, NULL, 6, '系统', '系统查询', 'GET', '/api/front/notifications/unread-count', '', '172.31.128.1', 1, NULL, 1, '2026-03-05 18:34:50', '2026-03-05 18:34:50', 0);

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
  `task_id` bigint NULL DEFAULT NULL COMMENT '关联的待办ID',
  `event_type` tinyint NULL DEFAULT 1 COMMENT '事件类型：1-独立事件，2-待办执行',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint(1) NOT NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  `start_time` datetime NOT NULL COMMENT '开始时间',
  `end_time` datetime NOT NULL COMMENT '结束时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_start_time`(`start_time` ASC) USING BTREE,
  INDEX `idx_task_id`(`task_id` ASC) USING BTREE,
  INDEX `idx_event_type`(`event_type` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 10 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '日程表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of schedule
-- ----------------------------
INSERT INTO `schedule` VALUES (4, '日程和任务的区别是什么', '我也不知道', '', 0, NULL, 1, 1, '2026-01-26 11:04:19', '2026-02-09 13:59:30', 0, '2026-01-26 03:04:16', '2026-01-28 16:00:00');
INSERT INTO `schedule` VALUES (5, '测试拖拽日程', '', '', 0, NULL, 1, 1, '2026-02-09 13:54:34', '2026-02-09 14:27:24', 0, '2026-02-09 13:54:27', '2026-02-14 13:54:29');
INSERT INTO `schedule` VALUES (6, '力量训练', '', '', 0, NULL, 1, 1, '2026-03-04 01:35:18', '2026-03-04 01:35:18', 0, '2026-03-05 15:00:00', '2026-03-05 16:00:00');
INSERT INTO `schedule` VALUES (7, '力量训练', '', '', 0, NULL, 1, 1, '2026-03-04 01:36:50', '2026-03-04 01:36:50', 0, '2026-03-05 15:00:00', '2026-03-05 16:00:00');
INSERT INTO `schedule` VALUES (8, '力量训练', '', '', 0, NULL, 1, 1, '2026-03-04 01:53:10', '2026-03-04 01:53:10', 0, '2026-03-05 15:00:00', '2026-03-05 16:00:00');
INSERT INTO `schedule` VALUES (9, '背 100 个单词', '', '', 0, NULL, 1, 1, '2026-03-04 02:25:57', '2026-03-04 02:25:57', 0, '2026-03-05 09:00:00', '2026-03-05 10:00:00');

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
  `biz_module` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'ASSET_LIB' COMMENT '业务模块：ASSET_LIB(资产库), KB_NOTE(知识库笔记), TASK(任务), FINANCE(财务), AI_KNOWLEDGE(大模型知识库), ...',
  `biz_id` bigint NULL DEFAULT NULL COMMENT '关联业务ID（如任务ID、笔记ID等，知识库文件可为空）',
  `thumbnail_path` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '缩略图路径（仅图片）',
  `url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '访问URL',
  `thumbnail_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '缩略图URL（仅图片）',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint NOT NULL DEFAULT 0 COMMENT '逻辑删除：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_file_type`(`file_type` ASC) USING BTREE,
  INDEX `idx_create_time`(`create_time` ASC) USING BTREE,
  INDEX `idx_biz_module`(`biz_module` ASC) USING BTREE,
  INDEX `idx_user_biz_module`(`user_id` ASC, `biz_module` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 36 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '文件表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_file
-- ----------------------------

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
) ENGINE = InnoDB AUTO_INCREMENT = 10 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '知识库文件夹表' ROW_FORMAT = DYNAMIC;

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
INSERT INTO `sys_folder` VALUES (9, 1, 0, '优化方向', 0, '2026-02-05 14:58:39', NULL, 0);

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
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '菜单表' ROW_FORMAT = DYNAMIC;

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
) ENGINE = InnoDB AUTO_INCREMENT = 10 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '知识库笔记表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_note
-- ----------------------------
INSERT INTO `sys_note` VALUES (1, 1, 2, '更新后的标题', '新的内容', '2026-01-22 15:45:04', '2026-01-22 16:12:51', 1);
INSERT INTO `sys_note` VALUES (2, 1, 1, '第一次会议纪要', '## 讨论要点\n- ...', '2026-01-22 16:07:46', '2026-01-22 17:47:57', 1);
INSERT INTO `sys_note` VALUES (3, 1, 2, '测试笔记', '你好\n---\n我是谁\n好问题', '2026-01-22 17:47:30', '2026-02-03 12:28:16', 1);
INSERT INTO `sys_note` VALUES (4, 1, 3, '仪表盘汇总', '获取仪表盘汇总数据', '2026-01-23 17:54:54', '2026-02-03 12:28:25', 1);
INSERT INTO `sys_note` VALUES (5, 1, 6, '运行异常', '## 运行异常\n意义\n\n## 不知道\n\n\n\n\n\n![image.png](/api/files/2026/02/08/471bfaf541de40ad89d692f6afd64ca3.png)\n![image.png](/api/files/2026/02/08/8512439c10ec4b34a5a089d78c54433c.png)\n\n{title: \"运行异常\",…}\ncontent\n: \n\"## 运行异常\\n意义\\n\\n## 不知道\\n\\n\\n\\n\\n\\n![image.png](/api/files/2026/02/08/471bfaf541de40ad89d692f6afd64ca3.png)\\n![image.png](/api/files/2026/02/08/8512439c10ec4b34a5a089d78c54433c.png)\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n\\n## 一盒\"\nfolderId\n: \n6\ntitle\n: \n\"运行异常\"\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n## 一盒', '2026-02-02 14:45:11', '2026-02-08 18:07:57', 0);
INSERT INTO `sys_note` VALUES (6, 1, 7, 'day1', '# Array\n---\n## 是否存在元素\n![image.png](/api/files/2026/02/05/bf25a3ad710b46c6980ca28dbde425de.png)\n\n\n### 1.1 .asList(List list)\n ```\n@SafeVarargs\n@SuppressWarnings(\"varargs\")\npublic static <T> List<T> asList(T... a) {\n    return new ArrayList<>(a);\n}\n```\n![image.png](/api/files/2026/02/05/1c6ec1dd0a3a443983519a6b52e7cbc9.png)\n', '2026-02-03 13:26:11', '2026-02-05 14:25:13', 0);
INSERT INTO `sys_note` VALUES (7, 1, 8, '新建笔记', '![image.png](/api/files/2026/02/08/d97118a42d6b4df7a7391826c46bfcc0.png)\n', '2026-02-04 11:22:49', '2026-02-08 18:08:49', 0);
INSERT INTO `sys_note` VALUES (8, 1, 7, '与git仓库同步代码Update', '', '2026-02-05 10:02:46', '2026-02-05 14:13:57', 0);
INSERT INTO `sys_note` VALUES (9, 1, 9, '个人资产库', '## 规划分类好是哪个模块上传的文件', '2026-02-05 14:59:24', NULL, 0);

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
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '角色表' ROW_FORMAT = DYNAMIC;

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
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '角色菜单关联表' ROW_FORMAT = DYNAMIC;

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
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户表' ROW_FORMAT = DYNAMIC;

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
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户角色关联表' ROW_FORMAT = DYNAMIC;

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
  `schedule_id` bigint NULL DEFAULT NULL COMMENT '关联的日程ID（单个）',
  `schedule_ids` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '关联的日程ID列表（JSON数组）',
  `start_time` datetime NULL DEFAULT NULL COMMENT '开始时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT '结束时间',
  `deadline` datetime NULL DEFAULT NULL COMMENT '截止时间（GTD概念）',
  `user_id` bigint NOT NULL COMMENT '创建用户ID',
  `repeat_type` int NULL DEFAULT NULL COMMENT '重复类型：1-每日，2-每周，3-每月，null或0-不重复',
  `repeat_end_type` int NULL DEFAULT NULL COMMENT '重复结束类型：1-永不结束，2-指定日期，3-重复次数',
  `repeat_end_date` datetime NULL DEFAULT NULL COMMENT '重复结束日期',
  `repeat_count` int NULL DEFAULT NULL COMMENT '重复次数',
  `parent_task_id` bigint NULL DEFAULT NULL COMMENT '父任务ID（如果是周期性任务生成的实例，指向父任务）',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint(1) NULL DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_create_time`(`create_time` ASC) USING BTREE,
  INDEX `idx_parent_task_id`(`parent_task_id` ASC) USING BTREE,
  INDEX `idx_repeat_type`(`repeat_type` ASC) USING BTREE,
  INDEX `idx_schedule_id`(`schedule_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '任务表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of task
-- ----------------------------
INSERT INTO `task` VALUES (1, '做作业', '安静的做作业', 0, 0, 0, NULL, NULL, '2026-01-28 14:35:48', '2026-01-30 14:35:52', '2026-01-30 14:35:52', 0, NULL, NULL, NULL, NULL, NULL, '2026-01-13 18:29:21', '2026-03-04 23:29:51', 0);
INSERT INTO `task` VALUES (2, '毕设', '自己走的路', 1, 2, 2, NULL, NULL, NULL, NULL, NULL, 1, NULL, NULL, NULL, NULL, NULL, '2026-01-16 14:48:03', '2026-01-19 14:53:56', 1);
INSERT INTO `task` VALUES (3, '今天睡觉前打怪兽', '快跑啊，怪兽来了', 1, 2, 0, NULL, NULL, '2026-01-23 04:00:16', '2026-02-03 15:59:59', '2026-02-03 15:59:59', 1, NULL, NULL, NULL, NULL, NULL, '2026-01-23 18:01:20', '2026-03-04 23:29:51', 1);
INSERT INTO `task` VALUES (4, '今日初步完成ppt', '完成主体选取和框架搭建\n', 1, 2, 0, NULL, NULL, '2026-01-26 01:50:52', '2026-02-05 15:50:55', '2026-02-05 15:50:55', 1, NULL, NULL, NULL, NULL, NULL, '2026-01-26 09:51:06', '2026-03-04 23:29:51', 1);
INSERT INTO `task` VALUES (5, '下一步开发', '', 1, 2, 2, NULL, NULL, '2026-01-29 10:53:25', '2026-02-05 05:37:48', '2026-02-05 05:37:48', 1, NULL, NULL, NULL, NULL, NULL, '2026-01-29 18:53:44', '2026-03-04 23:29:51', 0);
INSERT INTO `task` VALUES (6, '7点早起', '', 1, 2, 0, NULL, NULL, '2026-02-08 12:50:22', NULL, NULL, 1, 2, 1, NULL, NULL, NULL, '2026-02-08 20:50:25', NULL, 0);
INSERT INTO `task` VALUES (7, '测试通知', '', 1, 1, 0, NULL, NULL, '2026-02-08 13:50:15', '2026-02-08 13:59:25', '2026-02-08 13:59:25', 1, NULL, NULL, NULL, NULL, NULL, '2026-02-08 21:48:32', '2026-03-04 23:29:51', 0);
INSERT INTO `task` VALUES (8, '论文初稿1', '', 1, 2, 0, NULL, NULL, NULL, NULL, '2026-03-05 15:31:51', 1, NULL, NULL, NULL, NULL, NULL, '2026-03-05 00:04:52', '2026-03-05 09:32:04', 0);

SET FOREIGN_KEY_CHECKS = 1;

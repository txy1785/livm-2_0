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

 Date: 02/02/2026 18:36:13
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
) ENGINE = InnoDB AUTO_INCREMENT = 8 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '财务账户表' ROW_FORMAT = DYNAMIC;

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
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NOT NULL DEFAULT 0 COMMENT '逻辑删除：0-未删除，1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_file_type`(`file_type` ASC) USING BTREE,
  INDEX `idx_create_time`(`create_time` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '文件表' ROW_FORMAT = Dynamic;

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
) ENGINE = InnoDB AUTO_INCREMENT = 7 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '知识库文件夹表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_folder
-- ----------------------------
INSERT INTO `sys_folder` VALUES (1, 1, 0, '一级目录', 0, '2026-01-22 14:39:59', '2026-01-22 14:50:14', 0);
INSERT INTO `sys_folder` VALUES (2, 1, 0, '一级目录222', 0, '2026-01-22 14:41:33', '2026-01-22 16:11:07', 0);
INSERT INTO `sys_folder` VALUES (3, 1, 1, '二级目录111', 0, '2026-01-22 14:41:46', NULL, 0);
INSERT INTO `sys_folder` VALUES (4, 1, 2, '你好', 0, '2026-01-22 17:33:44', NULL, 0);
INSERT INTO `sys_folder` VALUES (5, 1, 2, '学习', 0, '2026-01-29 18:19:53', NULL, 0);
INSERT INTO `sys_folder` VALUES (6, 1, 0, '开发异常积累', 0, '2026-02-02 14:44:42', NULL, 0);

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
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '知识库笔记表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sys_note
-- ----------------------------
INSERT INTO `sys_note` VALUES (1, 1, 2, '更新后的标题', '新的内容', '2026-01-22 15:45:04', '2026-01-22 16:12:51', 1);
INSERT INTO `sys_note` VALUES (2, 1, 1, '第一次会议纪要', '## 讨论要点\n- ...', '2026-01-22 16:07:46', '2026-01-22 17:47:57', 1);
INSERT INTO `sys_note` VALUES (3, 1, 2, '测试笔记', '你好\n---\n我是谁\n好问题', '2026-01-22 17:47:30', '2026-01-29 18:29:59', 0);
INSERT INTO `sys_note` VALUES (4, 1, 3, '仪表盘汇总', '获取仪表盘汇总数据', '2026-01-23 17:54:54', NULL, 0);
INSERT INTO `sys_note` VALUES (5, 1, 6, '运行异常', '运行异常', '2026-02-02 14:45:11', '2026-02-02 14:45:50', 0);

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
INSERT INTO `task` VALUES (3, '今天睡觉前打怪兽', '快跑啊，怪兽来了', 1, 2, 0, '2026-01-23 04:00:16', '2026-01-23 15:59:59', NULL, 1, '2026-01-23 18:01:20', '2026-01-30 14:05:07', 0);
INSERT INTO `task` VALUES (4, '今日初步完成ppt', '完成主体选取和框架搭建\n', 1, 2, 0, '2026-01-26 01:50:52', '2026-01-26 15:50:55', NULL, 1, '2026-01-26 09:51:06', '2026-01-26 09:52:30', 0);
INSERT INTO `task` VALUES (5, '下一步开发', '', 1, 2, 0, '2026-01-29 10:53:25', '2026-01-30 16:00:00', NULL, 1, '2026-01-29 18:53:44', '2026-01-30 15:29:14', 0);

SET FOREIGN_KEY_CHECKS = 1;

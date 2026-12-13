/*
 Navicat Premium Dump SQL

 Source Server         : 192.168.104.199
 Source Server Type    : MySQL
 Source Server Version : 80407 (8.4.7)
 Source Host           : 192.168.104.199:30645
 Source Schema         : langwell_notes_db

 Target Server Type    : MySQL
 Target Server Version : 80407 (8.4.7)
 File Encoding         : 65001

 Date: 09/07/2026 17:22:56
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for note_group
-- ----------------------------
DROP TABLE IF EXISTS `note_group`;
CREATE TABLE `note_group`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '便签组名称',
  `description` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '描述',
  `parent_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '父级ID，默认为0表示顶级便签组',
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `del_flag` tinyint NOT NULL DEFAULT 0 COMMENT '删除标志（0-正常，1-已删除）',
  `arrange` int NULL DEFAULT 0 COMMENT '排序号',
  `hidden` tinyint(1) NULL DEFAULT 0 COMMENT '是否隐藏（0-显示，1-隐藏）',
  `level_num` int NULL DEFAULT 0 COMMENT '层级，0表示顶级',
  `node_path` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '物化路径，存储从根节点到当前节点的完整路径ID，使用/分隔，例如 \"0/1234567890/9876543210\"',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_create_by`(`create_by` ASC) USING BTREE,
  INDEX `idx_name`(`name` ASC) USING BTREE,
  INDEX `idx_parent`(`parent_id` ASC) USING BTREE,
  INDEX `idx_level`(`level_num` ASC) USING BTREE,
  INDEX `idx_node_path`(`node_path` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '便签组表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of note_group
-- ----------------------------
INSERT INTO `note_group` VALUES ('2037107728283729921', 'vue_prod', NULL, '0', '596173209083939840', '2026-03-26 18:01:45', '596173209083939840', '2026-03-26 18:01:45', 0, 1, 0, 0, '/2037107728283729921');

-- ----------------------------
-- Table structure for note_group_rela
-- ----------------------------
DROP TABLE IF EXISTS `note_group_rela`;
CREATE TABLE `note_group_rela`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键',
  `note_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '便签ID',
  `group_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '便签组ID',
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `del_flag` tinyint NOT NULL DEFAULT 0 COMMENT '删除标志（0-正常，1-已删除）',
  `arrange` int NULL DEFAULT 0 COMMENT '在组内的排序号',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_note_group`(`note_id` ASC, `group_id` ASC) USING BTREE,
  INDEX `idx_group_arrange`(`group_id` ASC, `arrange` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '便签-便签组关联表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of note_group_rela
-- ----------------------------

-- ----------------------------
-- Table structure for note_info
-- ----------------------------
DROP TABLE IF EXISTS `note_info`;
CREATE TABLE `note_info`  (
  `id` bigint NOT NULL COMMENT '主键id',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '便签标题',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '便签内容',
  `type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '便签类型：PLAIN-普通，QUOTE-引入，AI-指令',
  `url` varchar(1024) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '便签关联网页地址',
  `url_process` varchar(1024) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '便签处理过的网页地址',
  `cooperation_flag` tinyint NULL DEFAULT NULL COMMENT '是否协作：0-否；1-是',
  `display_flag` tinyint NULL DEFAULT NULL COMMENT '便签是否显示: 0-否；1-是',
  `color` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '便签颜色',
  `belong_user_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '所属人id',
  `tag` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '标签',
  `quote_content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '划词内容',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `tenant_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '租户id',
  `del_flag` tinyint NULL DEFAULT NULL COMMENT '删除标识',
  `es_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'es_id',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '便签信息详情' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of note_info
-- ----------------------------

-- ----------------------------
-- Table structure for note_obj_rela
-- ----------------------------
DROP TABLE IF EXISTS `note_obj_rela`;
CREATE TABLE `note_obj_rela`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键id',
  `note_id` bigint NOT NULL COMMENT '便签id',
  `obj_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '对象id',
  `obj_desc` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '对象描述',
  `rel_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '关联类型',
  `tenant_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '租户id',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `del_flag` tinyint NOT NULL COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2005917080429178883 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '便签与对象关联信息（人、便签、文件。。。）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of note_obj_rela
-- ----------------------------

-- ----------------------------
-- Table structure for note_prompt_rel
-- ----------------------------
DROP TABLE IF EXISTS `note_prompt_rel`;
CREATE TABLE `note_prompt_rel`  (
  `note_id` bigint NOT NULL COMMENT '便签id',
  `prompt_id` bigint NULL DEFAULT NULL COMMENT '提示词id',
  `prompt_title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '提示词主题',
  `prompt_content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '提示词内容',
  `tenant_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '租户id',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `del_flag` tinyint NULL DEFAULT NULL COMMENT '删除标识'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of note_prompt_rel
-- ----------------------------

-- ----------------------------
-- Table structure for note_share_info
-- ----------------------------
DROP TABLE IF EXISTS `note_share_info`;
CREATE TABLE `note_share_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键id',
  `note_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '便签id',
  `url` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '网站链接',
  `short_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '短链',
  `expire_time` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '过期时间',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `tenant_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '租户id',
  `del_flag` bigint NULL DEFAULT NULL COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2005841190122815490 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of note_share_info
-- ----------------------------

-- ----------------------------
-- Table structure for note_style_info
-- ----------------------------
DROP TABLE IF EXISTS `note_style_info`;
CREATE TABLE `note_style_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键id',
  `note_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '便签id',
  `note_width` double(8, 2) NULL DEFAULT NULL COMMENT '便签宽度',
  `note_height` double(8, 2) NULL DEFAULT NULL COMMENT '便签高度',
  `note_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '定位方式：fixed、absolute',
  `note_top` double(8, 2) NULL DEFAULT NULL COMMENT '定位top距离',
  `note_left` double(8, 2) NULL DEFAULT NULL COMMENT '定位left距离',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `tenant_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '租户id',
  `del_flag` tinyint NOT NULL COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2008830518558109698 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '便签样式信息' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of note_style_info
-- ----------------------------

-- ----------------------------
-- Table structure for note_url_cfg
-- ----------------------------
DROP TABLE IF EXISTS `note_url_cfg`;
CREATE TABLE `note_url_cfg`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键id',
  `domain` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '域名',
  `path` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '路径',
  `param` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '参数',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `tenant_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '租户id',
  `del_flag` tinyint NOT NULL COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2061283754647113731 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of note_url_cfg
-- ----------------------------
INSERT INTO `note_url_cfg` VALUES (1976210578282070018, 'https://copilot.sino-bridge.com', '', '', '596173209083939840', '2025-10-09 16:58:13', '596173209083939840', '2026-01-09 09:43:12', '1', 1);
INSERT INTO `note_url_cfg` VALUES (2026112862787731458, 'http://192.168.104.199:30640/', '', '', '596173209083939840', '2026-02-24 09:52:05', '596173209083939840', '2026-06-26 05:34:27', '1', 1);
INSERT INTO `note_url_cfg` VALUES (2059934350866092034, '2463576879', '3657468579', '43657468576', '757902208364898649', '2026-05-28 17:46:36', '757902208364898649', '2026-05-28 17:47:10', '1', 1);
INSERT INTO `note_url_cfg` VALUES (2061283754647113730, '测试', '1', '1', '757902208364898662', '2026-06-01 11:08:39', '757902208364898662', '2026-06-01 11:08:43', '1', 1);

-- ----------------------------
-- Table structure for undo_log
-- ----------------------------
DROP TABLE IF EXISTS `undo_log`;
CREATE TABLE `undo_log`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `branch_id` bigint NOT NULL,
  `xid` varchar(100) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL,
  `context` varchar(128) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL,
  `rollback_info` longblob NOT NULL,
  `log_status` int NOT NULL,
  `log_created` datetime NOT NULL,
  `log_modified` datetime NOT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `ux_undo_log`(`xid` ASC, `branch_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of undo_log
-- ----------------------------

SET FOREIGN_KEY_CHECKS = 1;

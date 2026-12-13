/*
 Navicat Premium Dump SQL

 Source Server         : 192.168.104.199
 Source Server Type    : MySQL
 Source Server Version : 80407 (8.4.7)
 Source Host           : 192.168.104.199:30645
 Source Schema         : langwell_pub_db

 Target Server Type    : MySQL
 Target Server Version : 80407 (8.4.7)
 File Encoding         : 65001

 Date: 09/07/2026 17:23:06
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for baidu_ocr_config
-- ----------------------------
DROP TABLE IF EXISTS `baidu_ocr_config`;
CREATE TABLE `baidu_ocr_config`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `app_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT 'appid',
  `app_key` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT 'appkey',
  `app_secret` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT 'appsecret',
  `base_url` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'baseURL',
  `tenant_id` bigint NULL DEFAULT NULL COMMENT '租户id',
  `del_flag` tinyint NULL DEFAULT NULL COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '百度ocr配置表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of baidu_ocr_config
-- ----------------------------
INSERT INTO `baidu_ocr_config` VALUES (1, '44946729', 'U9sSWEDC5UiT40PeGOhedHMj', '69jVp2fiAwMOFjyYMGxNMoRwYQOPhSf2', 'https://aip.baidubce.com', 680180, 0);

-- ----------------------------
-- Table structure for license_certificate_history
-- ----------------------------
DROP TABLE IF EXISTS `license_certificate_history`;
CREATE TABLE `license_certificate_history`  (
  `id` bigint NOT NULL COMMENT '主键id',
  `original_filename` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '上传文件原名',
  `target_path` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '证书目标路径',
  `backup_path` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '旧证书备份路径',
  `file_size` bigint NULL DEFAULT NULL COMMENT '上传文件大小',
  `file_md5` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '上传文件MD5',
  `old_file_md5` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '旧证书MD5',
  `status` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '替换状态',
  `failure_reason` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '失败原因',
  `operator_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '操作人ID',
  `operator_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '操作人名称',
  `client_ip` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '客户端IP',
  `start_time` datetime NULL DEFAULT NULL COMMENT '证书生效时间',
  `expire_time` datetime NULL DEFAULT NULL COMMENT '证书过期时间',
  `tenant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '租户ID',
  `replaced_time` datetime NULL DEFAULT NULL COMMENT '替换时间',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_replaced_time`(`replaced_time` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '证书替换记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of license_certificate_history
-- ----------------------------
INSERT INTO `license_certificate_history` VALUES (2072979235356348417, 'license.lic', '/licenses/license.lic', '/licenses/license.lic.20260703094218.bak', 760, '884300ba56a0ab0b00c4b3e3cbbcabce', '7d31c477bf6a6cb6bfcb23a47f2828c2', 'RELOAD_FAILED_ROLLED_BACK', '证书安装或校验失败', '596173209083939840', 'admin', '192.168.104.199,192.168.104.199', NULL, NULL, '1', '2026-07-03 09:42:18', '596173209083939840', '2026-07-03 09:42:18');
INSERT INTO `license_certificate_history` VALUES (2072979378524721154, 'license.lic', '/licenses/license.lic', '/licenses/license.lic.20260703094252.bak', 760, '884300ba56a0ab0b00c4b3e3cbbcabce', '7d31c477bf6a6cb6bfcb23a47f2828c2', 'RELOAD_FAILED_ROLLED_BACK', '证书安装或校验失败', '596173209083939840', 'admin', '192.168.104.199,192.168.104.199', NULL, NULL, '1', '2026-07-03 09:42:53', '596173209083939840', '2026-07-03 09:42:53');
INSERT INTO `license_certificate_history` VALUES (2072979676320305154, 'license.lic', '/licenses/license.lic', '/licenses/license.lic.20260703094403.bak', 760, 'f589a443499cf62eeb90f41c5b0f54e0', '7d31c477bf6a6cb6bfcb23a47f2828c2', 'SUCCESS', NULL, '596173209083939840', 'admin', '192.168.104.199,192.168.104.199', '2026-07-03 17:43:57', '2026-10-01 23:59:59', '1', '2026-07-03 09:44:04', '596173209083939840', '2026-07-03 09:44:04');
INSERT INTO `license_certificate_history` VALUES (2073971699752423426, 'license.lic', '/licenses/license.lic', '/licenses/license.lic.20260706032600.bak', 760, 'aca1038fe8784cd777dd5fa19104dbff', 'f589a443499cf62eeb90f41c5b0f54e0', 'SUCCESS', NULL, '596173209083939840', 'admin', '192.168.104.199,192.168.104.199', '2026-07-06 11:12:21', '2026-09-04 23:59:59', '1', '2026-07-06 03:26:00', '596173209083939840', '2026-07-06 03:26:00');
INSERT INTO `license_certificate_history` VALUES (2074039357814394882, 'license.lic', '/licenses/license.lic', '/licenses/license.lic.20260706075451.bak', 752, 'a438bb9f2763c64c5bed0756ece4a30e', 'aca1038fe8784cd777dd5fa19104dbff', 'RELOAD_FAILED_ROLLED_BACK', '证书安装或校验失败', '596173209083939840', 'admin', '192.168.104.199,192.168.104.199', NULL, NULL, '1', '2026-07-06 07:54:51', '596173209083939840', '2026-07-06 07:54:51');
INSERT INTO `license_certificate_history` VALUES (2074039474457989121, 'license.lic', '/licenses/license.lic', '/licenses/license.lic.20260706075519.bak', 648, '01284f95dd364a24cd1687a205e33f72', 'aca1038fe8784cd777dd5fa19104dbff', 'SUCCESS', NULL, '596173209083939840', 'admin', '192.168.104.199,192.168.104.199', '2026-07-02 16:45:06', '2026-07-09 23:59:59', '1', '2026-07-06 07:55:19', '596173209083939840', '2026-07-06 07:55:19');

-- ----------------------------
-- Table structure for notice_msg_info
-- ----------------------------
DROP TABLE IF EXISTS `notice_msg_info`;
CREATE TABLE `notice_msg_info`  (
  `id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT 'ID主键',
  `notice_tmpl_id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '消息模板ID',
  `busi_id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '业务ID',
  `msg_title` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '消息标题',
  `msg_content` longtext CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL COMMENT '消息内容',
  `skip_path` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '跳转路径',
  `skip_para` varchar(900) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '跳转参数',
  `busi_para` varchar(5000) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '业务参数',
  `msg_time` datetime NULL DEFAULT NULL COMMENT '消息生成时间',
  `sender_id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '首次发送人ID',
  `busi_type` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '业务类型 note-便签；',
  `channel_type` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '渠道类型',
  `parameter` text CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL COMMENT '参数',
  `tenant_id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '租户号',
  `create_by` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `del_flag` varchar(1) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT '0' COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci COMMENT = '消息信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of notice_msg_info
-- ----------------------------
INSERT INTO `notice_msg_info` VALUES ('2060977426346475521', '1907257698429247491', '2060977426157731842', '公文助手2.1 报告', '@宋健', 'http://192.168.104.199:30640/copilot/login?pathName=scene', NULL, NULL, '2026-05-31 14:51:24', '757902208364898651', 'busi_type_knowledge', 'channel_type_station', NULL, NULL, '757902208364898651', '2026-05-31 14:51:24', '757902208364898651', '2026-05-31 14:51:24', '0');

-- ----------------------------
-- Table structure for notice_msg_send_rec
-- ----------------------------
DROP TABLE IF EXISTS `notice_msg_send_rec`;
CREATE TABLE `notice_msg_send_rec`  (
  `id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT 'ID',
  `notice_msg_id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '消息ID',
  `sender_id` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '发送人ID',
  `recipient_id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '接收人ID',
  `send_time` datetime NULL DEFAULT NULL COMMENT '发送时间',
  `read_flag` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '已读标识：read_flag_false-未读；read_flag_true-已读',
  `read_time` datetime NULL DEFAULT NULL COMMENT '读取时间',
  `send_result` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '发送结果：send_result_fail-失败；send_result_success-成功',
  `notice_flag` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '面窗口通知标识 notice_flag_false-未通知；notice_flag_true-通知',
  `tenant_id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '租户ID',
  `create_by` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '修改人',
  `update_time` datetime NOT NULL COMMENT '修改时间',
  `del_flag` varchar(1) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT '0' COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci COMMENT = '消息发送记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of notice_msg_send_rec
-- ----------------------------
INSERT INTO `notice_msg_send_rec` VALUES ('2060977426531024898', '2060977426346475521', '757902208364898651', '757902208364898651', '2026-05-31 14:51:24', 'read_flag_true', NULL, 'send_result_success', 'notice_flag_false', NULL, '757902208364898651', '2026-05-31 14:51:24', '757902208364898649', '2026-06-01 16:21:13', '0');

-- ----------------------------
-- Table structure for notice_msg_tmpl_cfg
-- ----------------------------
DROP TABLE IF EXISTS `notice_msg_tmpl_cfg`;
CREATE TABLE `notice_msg_tmpl_cfg`  (
  `id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT 'ID主键',
  `msg_title` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '消息标题模板',
  `msg_content` longtext CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL COMMENT '消息内容模板',
  `skip_path` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '跳转路径模板',
  `skip_para` varchar(900) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '跳转参数(多个以，号分隔)',
  `busi_type` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '业务类型',
  `channel_type` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '渠道类型',
  `tenant_id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '租户号',
  `create_by` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `del_flag` varchar(1) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT '0' COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci COMMENT = '消息模板配置表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of notice_msg_tmpl_cfg
-- ----------------------------
INSERT INTO `notice_msg_tmpl_cfg` VALUES ('1', '便签通知', '{{test}}通知', 'noteAdd', 'busiId', 'busi_type_note', 'channel_type_station', '1', 'zhanghaoh', '2024-08-07 16:46:26', 'zhanghaoh', '2024-08-07 16:46:26', '0');
INSERT INTO `notice_msg_tmpl_cfg` VALUES ('1836646410967363586', '测试消息1', '撒打算的回家啊啥的', NULL, NULL, 'busi_type_note', 'channel_type_station', '680180', '2160', '2024-09-19 14:00:02', '2160', '2024-09-19 14:19:28', '1');
INSERT INTO `notice_msg_tmpl_cfg` VALUES ('1836651406920298497', '消息模版1', '撒大大{{asd}}都是粉色的222', NULL, NULL, 'busi_type_note', 'channel_type_station', '680180', '2160', '2024-09-19 14:19:53', '2160', '2024-09-19 14:24:59', '1');
INSERT INTO `notice_msg_tmpl_cfg` VALUES ('1836652451218108418', '消息模版', '撒大大{{asd}}都是', NULL, NULL, 'busi_type_note', 'channel_type_station', '680180', '2160', '2024-09-19 14:24:02', '2160', '2024-09-19 14:24:02', '1');
INSERT INTO `notice_msg_tmpl_cfg` VALUES ('1836652809105485825', 'asd', 'sadasd', NULL, NULL, 'busi_type_note', 'channel_type_station', '680180', '2160', '2024-09-19 14:25:28', '2160', '2024-10-12 17:24:25', '1');
INSERT INTO `notice_msg_tmpl_cfg` VALUES ('1836652850243219457', '和发动机是卡霍夫尽快送达后发生口角回复可见的', '和发动机是卡霍夫尽快送达后发生口角回复可见的撒回复可见的撒和飞机喀什的话回复可见的撒回复科技大厦客服', 'noteAdd', NULL, 'busi_type_note', 'channel_type_station', '680180', '2160', '2024-09-19 14:25:38', '2160', '2024-10-17 15:42:30', '1');
INSERT INTO `notice_msg_tmpl_cfg` VALUES ('1864867672164962305', '模版8', '看几何级数的888', NULL, NULL, 'busi_type_note', 'channel_type_station', '680180', '2160', '2024-12-06 11:01:15', '2160', '2024-12-06 11:01:33', '1');
INSERT INTO `notice_msg_tmpl_cfg` VALUES ('1864867785163706369', '就卡', '啥地方', NULL, NULL, 'busi_type_note', 'channel_type_station', '680180', '2160', '2024-12-06 11:01:42', '2160', '2024-12-06 11:01:56', '1');
INSERT INTO `notice_msg_tmpl_cfg` VALUES ('1864867814804852738', '啥地方', '啥地方', NULL, NULL, 'busi_type_note', 'channel_type_station', '680180', '2160', '2024-12-06 11:01:49', '2160', '2024-12-06 11:01:56', '1');
INSERT INTO `notice_msg_tmpl_cfg` VALUES ('1964654220353126402', '邮件', '您的邮件采集任务\"{{taskName}}\"检测到匹配邮件：\\n主题：{{emailSubject}}\\n发件人：{{emailFrom}}\\n校验结果：{{validationResult}}', NULL, NULL, 'busi_type_email_validation', 'channel_type_station', NULL, '649328686412180538', '2025-09-07 19:37:22', '649328686412180538', '2025-09-07 19:37:22', '0');
INSERT INTO `notice_msg_tmpl_cfg` VALUES ('2046065811585064962', '555', '555', NULL, NULL, 'busi_type_note', 'channel_type_station', '1', '596173209083939840', '2026-04-20 11:17:58', '596173209083939840', '2026-04-20 11:18:26', '1');
INSERT INTO `notice_msg_tmpl_cfg` VALUES ('2046065843797319681', '666', '666', NULL, NULL, 'busi_type_note', 'channel_type_station', '1', '596173209083939840', '2026-04-20 11:18:06', '596173209083939840', '2026-04-20 11:18:24', '1');
INSERT INTO `notice_msg_tmpl_cfg` VALUES ('2046065889620090882', '777', '777', NULL, NULL, 'busi_type_note', 'channel_type_station', '1', '596173209083939840', '2026-04-20 11:18:17', '596173209083939840', '2026-04-20 11:18:21', '1');
INSERT INTO `notice_msg_tmpl_cfg` VALUES ('2049731575229272066', '测试一下新增模版', '哈哈哈哈{{ test }}', NULL, NULL, 'busi_type_note', 'channel_type_station', NULL, '757902208364898649', '2026-04-30 14:04:24', '757902208364898662', '2026-06-01 11:12:37', '1');
INSERT INTO `notice_msg_tmpl_cfg` VALUES ('2049731647027367937', '1111111', '1', NULL, NULL, 'busi_type_email_validation', 'channel_type_station', NULL, '757902208364898649', '2026-04-30 14:04:41', '757902208364898649', '2026-04-30 14:04:48', '1');

-- ----------------------------
-- Table structure for pub_comment_info
-- ----------------------------
DROP TABLE IF EXISTS `pub_comment_info`;
CREATE TABLE `pub_comment_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键id',
  `busi_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '业务id',
  `cmt_person` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '提问人',
  `cmt_content` varchar(2048) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '评论内容',
  `cmt_time` datetime NULL DEFAULT NULL COMMENT '评论时间',
  `reply_user` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '回复人',
  `reply_cmt_id` bigint NULL DEFAULT NULL COMMENT '回复评论id',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '最近更新人',
  `update_time` datetime NOT NULL COMMENT '最近更新时间',
  `tenant_id` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '租户编号',
  `del_flag` tinyint NULL DEFAULT NULL COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 87 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pub_comment_info
-- ----------------------------

-- ----------------------------
-- Table structure for pub_dict_info
-- ----------------------------
DROP TABLE IF EXISTS `pub_dict_info`;
CREATE TABLE `pub_dict_info`  (
  `id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `dict_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '字典名称',
  `dict_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '字典编码',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '描述',
  `del_flag` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '删除状态',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `type` tinyint(1) NULL DEFAULT NULL COMMENT '字典类型0为string,1为number',
  `tenant_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '租户编号',
  `status` tinyint(1) NULL DEFAULT NULL COMMENT '状态',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pub_dict_info
-- ----------------------------
INSERT INTO `pub_dict_info` VALUES ('0b5d19e1fce4b2e6647e6b4a17760c14', '通告类型', 'msg_category', '消息类型1:通知公告2:系统消息', '0', 'admin', '2019-04-22 18:01:35', NULL, NULL, 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1', '系统是否', 'sys_yes_no', NULL, '0', 'edwiin', '2023-12-13 09:37:52', NULL, '2024-01-08 14:27:53', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('10', '自定义模型状态', 'cms_extend_status', NULL, '0', NULL, '2024-03-12 15:31:16', NULL, '2024-03-12 15:34:57', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1174511106530525185', '机构类型', 'org_category', '机构类型 1公司，2部门 3岗位', '0', 'admin', '2019-09-19 10:30:43', NULL, NULL, 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1178295274528845826', '表单权限策略', 'form_perms_type', NULL, '0', 'admin', '2019-09-29 21:07:39', 'admin', '2019-09-29 21:08:26', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1199517671259906049', '紧急程度', 'urgent_level', '日程计划紧急程度', '0', 'admin', '2019-11-27 10:37:53', NULL, NULL, 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('12', '自定义模型字段类型', 'cms_field_type', NULL, '0', NULL, '2024-03-14 17:34:01', NULL, '2024-03-15 09:23:41', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1209733563293962241', '数据库类型', 'database_type', NULL, '0', 'admin', '2019-12-25 15:12:12', NULL, NULL, 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1250687930947620866', '定时任务状态', 'quartz_status', NULL, '0', 'admin', '2020-04-16 15:30:14', NULL, NULL, NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1280401766745718786', '租户状态', 'tenant_status', '租户状态', '0', 'admin', '2020-07-07 15:22:25', NULL, NULL, 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1356445645198135298', '开关', 'is_open', NULL, '0', 'admin', '2021-02-02 11:33:38', 'admin', '2021-02-02 15:28:12', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1415509679443711117', '知识共享公开方式', 'dict_doc_public_flag', '知识共享公开方式', '0', 'admin', '2023-07-14 22:13:01', 'admin', '2023-06-01 13:22:40', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1415574243599777794', '知识分类', 'km_dict_category', '知识分类', '0', 'admin', '2021-07-15 02:29:34', 'admin', '2023-11-16 13:39:17', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1418495479619317761', '入库状态', 'dict_fti_flag', NULL, '0', 'admin', '2021-07-23 03:57:31', 'admin', '2021-07-23 04:04:33', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1420563456950808577', '操作类型', 'dict_doc_visit_type', '操作日志-操作类型', '0', 'admin', '2021-07-29 09:54:56', 'admin', '2021-07-29 10:06:39', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1435461054779015169', '文档状态', 'doc_dict_status', NULL, '0', 'admin', '2021-09-08 12:32:40', 'admin', '2021-09-08 12:46:04', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1435763999777144834', '统计维度', 'dict_statisticsType', NULL, '0', 'admin', '2021-09-09 08:36:27', NULL, NULL, 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1446749054125019137', '是否公开', 'dict_is_open', NULL, '0', 'admin', '2021-10-09 16:07:08', NULL, NULL, 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1450412344901677057', '公开范围', 'dict_public_remark', '公开范围', '0', 'ceshi', '2021-10-19 18:43:45', 'admin', '2022-06-01 13:20:33', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('15', '性别', 'cms_sex_type', NULL, '0', NULL, '2024-03-19 11:24:36', NULL, '2024-03-19 11:29:53', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('16', '爱好', 'cms_hobby_type', NULL, '0', NULL, '2024-03-19 11:26:54', NULL, '2024-03-19 12:24:46', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('17', '籍贯', 'cms_province_type', NULL, '0', NULL, '2024-03-19 11:31:07', NULL, '2024-03-19 11:33:17', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('18', '读书', 'cms_book_type', NULL, '0', NULL, '2024-03-19 15:08:24', NULL, '2024-03-19 15:08:24', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1889572377962913793', '团队知识库-成员角色', 'team_knowledge_role', NULL, '0', NULL, '2025-02-12 15:08:56', NULL, NULL, NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1892018357129998338', '知识库类型', 'dataType', '知识库类型', '0', '超级管理员', '2025-02-19 09:08:23', '668648252468492335', '2025-11-08 16:17:14', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1892089440948482050', '分段方式', 'chunkCfgType', '知识库文本库分段方式', '0', '超级管理员', '2025-02-19 13:50:51', NULL, NULL, NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1892091320105725954', '嵌入模型', 'embeddingModel', '知识库文本库嵌入模型', '0', '超级管理员', '2025-02-19 13:58:19', '605785217043729409', '2025-06-06 11:33:56', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1892102240588558337', '检索方式', 'searchMethodT', '文本库检索方式', '0', '超级管理员', '2025-02-19 14:41:42', '668648252468492335', '2026-01-15 17:53:07', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1892103999721598978', '检索方式', 'searchMethodQ', '定量库检索方式', '0', '超级管理员', '2025-02-19 14:48:42', NULL, NULL, NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1892116600887209985', '处理状态', 'analyzeStat', '知识库定量库文件处理状态', '0', '超级管理员', '2025-02-19 15:38:46', NULL, '2025-02-20 10:21:44', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('19', '评论是否可见', 'cms_comment_visible', NULL, '0', NULL, '2024-03-25 09:57:40', NULL, '2024-03-25 09:57:40', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1901814345751453697', '数据库类型', 'databaseType', '知识库-数据库配置-数据类型', '1', '597341719361377838', '2025-03-18 09:54:09', '597341719361377838', '2025-03-18 09:54:09', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1901815145982713858', '数据库类型', 'databaseType', '知识库-数据库配置-数据库类型', '1', '597341719361377838', '2025-03-18 09:57:19', '597341719361377838', '2025-03-18 09:57:19', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1901815403928215554', '444', 'ssasd', '阿斯顿', '1', '597341719361377838', '2025-03-18 09:58:21', '597341719361377838', '2025-03-18 09:58:21', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1901815644354109441', '水电费是', 'sdds', '水电费', '1', '597341719361377838', '2025-03-18 09:59:18', '597341719361377838', '2025-03-18 09:59:18', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1901933461433417730', '水电费是', 'sdds', '水电费', '1', '597341719361377838', '2025-03-18 17:47:28', '597341719361377838', '2025-03-18 17:47:28', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1901936017968062465', '水电费是', 'sdds', '水电费', '1', '597341719361377838', '2025-03-18 17:57:38', '597341719361377838', '2025-03-18 17:57:38', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1901936040817131521', '水电费是', 'sdds', '水电费', '1', '597341719361377838', '2025-03-18 17:57:43', '597341719361377838', '2025-03-18 17:57:43', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1901936755653861377', '撒打算大', 'aasd', '阿萨德', '1', '605785217043729542', '2025-03-18 18:00:33', '605785217043729542', '2025-03-18 18:00:33', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1902168233243369473', '数据库类型', 'databaseType', '知识库-数据库连接配置', '0', '605785217043729542', '2025-03-19 09:20:22', '596173209083939840', '2025-07-14 11:35:16', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1906974364847403010', '消息业务类型', 'messageBusiType', '消息管理业务类型', '0', '605785217043729409', '2025-04-01 15:38:13', '649328686412180538', '2025-09-07 19:36:39', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1906975862163599362', '消息模版渠道', 'msgChannelType', '消息管理中心-消息模版渠道', '0', '605785217043729409', '2025-04-01 15:44:10', '605785217043729409', '2025-04-01 15:44:10', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1907244490939244545', '客户端类型', 'clientType', '', '0', '597341719361377838', '2025-04-02 09:31:36', '597341719361377838', '2025-04-02 09:31:36', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1909065159133949953', '是否是https', 'isHttps', 'OSS配置-是否是https', '0', '605785217043729409', '2025-04-07 10:06:17', '605785217043729409', '2025-04-07 10:06:17', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1909065483756302338', '桶权限类型', 'accessPolicy', 'OSS配置-桶权限类型', '0', '605785217043729409', '2025-04-07 10:07:35', '605785217043729409', '2025-04-07 10:07:35', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1909065663972962305', '是否默认', 'defaultFlag', 'OSS配置-是否默认', '0', '605785217043729409', '2025-04-07 10:08:18', '605785217043729409', '2025-04-07 10:08:18', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1930545775004106754', '模型类型', 'analyzeModel', '向量服务配置-解析模型', '0', '605785217043729409', '2025-06-05 16:42:35', '596173209083939840', '2025-11-17 18:27:34', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1930802865085890561', '分段参数', 'splitType', '知识库新增-文本库分段参数配置', '0', '605785217043729409', '2025-06-06 09:44:10', '610345484469484592', '2026-04-02 11:38:27', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1930822964102578178', '解析方式', 'analyzeType', '长安汽车金融-知识库-文本库解析方式', '0', '605785217043729409', '2025-06-06 11:04:02', '596173209083939840', '2025-06-10 10:44:39', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1937388358535786497', 'AI输入模版分类', 'aiTemplateType', 'AI输入模版-分类', '0', '605785217043729409', '2025-06-24 13:52:34', '652884335218503680', '2025-08-20 09:52:33', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1952552304731906049', '检索方式', 'searchMethodM', '多模态库检索方式', '0', '596173209083939840', '2025-08-05 10:08:41', '596173209083939840', '2025-08-05 10:08:41', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('1993963196685197314', '打标方式', 'tagType', '知识打标方式', '0', '668648252468492335', '2025-11-27 16:40:47', '596173209083939840', '2026-01-07 15:34:27', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2', '系统状态', 'sys_normal_disable', NULL, '0', 'edwiin', '2023-12-13 09:39:16', NULL, '2024-01-08 14:27:53', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('20', '自定义表单字段类型', 'cms_formField_type', NULL, '0', NULL, '2024-03-25 14:29:13', NULL, '2024-03-25 14:29:30', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('2004021688678686722', '打标过滤方式', 'tsFilterType', '打标过滤方式：（0不过滤；1按第一层过滤；2按前两层过滤）', '0', '596173209083939840', '2025-12-25 10:49:38', '596173209083939840', '2026-01-07 15:35:02', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2004038223375835138', '场景开发-工具详情', 'tool_info_libId', '每个工具的详细信息', '0', '668647208791438803', '2025-12-25 11:55:20', '668647208791438803', '2025-12-25 14:16:57', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2004073687818379265', '场景开发-工具概述-知识', 'tool_list_knId', '完整工具清单描述的知识Id', '0', '668647208791438803', '2025-12-25 14:16:16', '668647208791438803', '2025-12-25 14:36:50', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2004075420372115458', '场景辅助-知识目录id', 'menu_dirId', '保存场景知识的目录Id', '0', '668647208791438803', '2025-12-25 14:23:09', '668647208791438803', '2025-12-25 14:23:09', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2004079052714876929', '场景开发-工具概述-库', 'tool_list_libId', '工具概述的库的id', '0', '668647208791438803', '2025-12-25 14:37:35', '668647208791438803', '2025-12-25 14:37:35', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2004363314450079746', '场景开发-知识查询', 'knowledge_knId', '知识库记录清单的知识id', '0', '668647208791438803', '2025-12-26 09:27:08', '668647208791438803', '2025-12-26 09:27:08', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2005483636444307457', '招投标-通用废标项', 'rejected_knId', '招投标的通用废标项保存的库', '0', '668647208791438803', '2025-12-29 11:38:54', '668647208791438803', '2025-12-29 15:28:51', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2018848084095692801', '文本向量模型模型字典', 'text_embedding', '向量模型配置-文本向量模型模型字典', '0', 'admin', '2026-02-04 08:44:26', '668648252468492335', '2026-05-12 14:14:26', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('2018848286617661441', '多模态向量模型模型字典', 'multi_embedding', '向量模型配置-多模态向量模型模型字典', '0', 'admin', '2026-02-04 08:45:15', '668648252468492340', '2026-03-31 15:52:57', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('2018848576410513410', '重排序模型模型字典', 'rerank', '向量模型配置-重排序模型模型字典', '0', '669963831016963546', '2026-02-04 08:46:24', '668648252468492335', '2026-05-12 14:14:55', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2020680422035320833', '指标类型', 'metricType', '指标类型：1-基础聚合，2-组合运算', '0', '693478132717492237', '2026-02-09 10:05:30', '693478132717492237', '2026-02-09 10:05:30', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2020680788386803714', '语义类型', 'termType', '知识库-定量库-知识新增-语义类型', '0', '704172455255666845', '2026-02-09 10:06:57', '596173209083939840', '2026-04-20 19:34:30', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2020681129115283457', '语义子类型', 'termSubType', '知识库-定量库-知识新增-语义子类型', '0', '704172455255666845', '2026-02-09 10:08:18', '704172455255666845', '2026-03-19 16:47:12', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2020683435055542273', '扩展配置-时间维度', 'extendedTime', '知识库-定量库-知识新增-扩张配置-维度-时间', '0', '704172455255666845', '2026-02-09 10:17:28', '704172455255666845', '2026-02-09 10:17:28', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2020684576090779650', '扩展配置-聚合方式', 'extendedAggrega', '知识库-定量库-知识新增-指标-聚合方式', '0', '704172455255666845', '2026-02-09 10:22:00', '704172455255666845', '2026-02-09 10:22:00', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2021044288678293506', '相似度分数字典', 'similarity', '主体工单管理', '0', '669963831016963546', '2026-02-10 10:11:22', '596173209083939840', '2026-06-02 11:38:05', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2021044658074841090', '工单处理状态', 'handleStatus', '', '0', '669963831016963546', '2026-02-10 10:12:50', '669963831016963546', '2026-03-03 10:26:53', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2029771156883423234', '聊天问答反馈字典', 'qaFeedback', '', '0', '668648252468492335', '2026-03-06 12:08:50', '668648252468492335', '2026-03-06 12:10:11', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2034109071079964673', '是否为当前版本', 'current_flag', '', '0', '649316712043355719', '2026-03-18 11:26:09', '668648252468492340', '2026-04-20 19:32:46', 0, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2034109382368624641', 'skill来源', 'skill_source', '', '0', '649316712043355719', '2026-03-18 11:27:23', '668648252468492340', '2026-04-20 19:33:51', 0, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2038920408515674113', '模型协议类型', 'apiProviderType', '', '0', '610279874549069824', '2026-03-31 18:04:41', '668648252468492340', '2026-04-20 19:33:54', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2039168784379469825', '指标单位', 'metricUnit', '', '0', '693478132717492237', '2026-04-01 10:31:39', '693478132717492237', '2026-04-03 17:03:56', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2056230930063699969', '平台类型', 'platformType', 'agent平台管理-平台类型', '0', '668648252468492335', '2026-05-18 12:30:31', '668648252468492335', '2026-05-18 12:31:19', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('2056231518612631554', '认证方式', 'authType', 'agent管理平台-认证方式', '0', '668648252468492335', '2026-05-18 12:32:52', '668648252468492335', '2026-05-18 12:33:07', NULL, NULL, 1);
INSERT INTO `pub_dict_info` VALUES ('21', '租户状态', 'tenant_tenant_status', NULL, '0', NULL, '2024-03-25 16:56:17', NULL, '2024-03-25 16:56:17', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('22', '触发敏感词策略', 'wocom_patternWords', NULL, '0', 'ad', '2024-03-27 14:55:06', 'ad', '2024-03-27 14:55:06', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('23', '租户套餐状态', 'tenant_tenantPackage_status', NULL, '0', NULL, '2024-03-27 15:57:15', NULL, '2024-03-27 15:57:15', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('236e8a4baff0db8c62c00dd95632834f', '同步工作流引擎', 'activiti_sync', '同步工作流引擎', '0', 'admin', '2019-05-15 15:27:33', NULL, NULL, 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('24', '权限类型', 'permissions_type', NULL, '0', 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('25', '嵌入模型类别', 'embedding_model_type', NULL, '0', 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('26', '分块方法', 'chunk_method_type', NULL, '0', 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('27', '语言类型', 'language_type', NULL, '0', 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('28', '检索方法', 'search_method_type', NULL, '0', 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('29', '文件来源', 'file_source_type', NULL, '0', 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('2e02df51611a4b9632828ab7e5338f00', '权限策略', 'perms_type', '权限策略', '0', 'admin', '2019-04-26 18:26:55', NULL, NULL, 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('2f0320997ade5dd147c90130f7218c3e', '推送类别', 'msg_type', NULL, '0', 'admin', '2019-03-17 21:21:32', 'admin', '2019-03-26 19:57:45', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('3', '菜单类型', 'sys_menu_type', NULL, '0', 'edwiin', '2023-12-13 10:18:45', NULL, '2024-01-08 14:27:53', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('30', '启用状态', 'enable_stat', NULL, '0', 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('31', '解析状态', 'analyze_stat', NULL, '0', 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('32', '文档拆份模式', 'file_splid_model', NULL, '0', 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('33', '标题级别', 'title_level_type', NULL, '0', 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('34', '拆分状态', 'split_stat', NULL, '0', 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('3486f32803bb953e7155dab3513dc68b', '删除状态', 'del_flag', NULL, '0', 'admin', '2019-01-18 21:46:26', 'admin', '2019-03-30 11:17:11', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('3d9a351be3436fbefb1307d4cfb49bf2', '性别', 'sex', NULL, '0', NULL, '2019-01-04 14:56:32', 'admin', '2019-03-30 11:28:27', 1, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('4', '显示隐藏', 'sys_show_hide', NULL, '0', 'edwiin', '2023-12-13 10:32:17', NULL, '2024-01-08 14:27:53', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('4274efc2292239b6f000b153f50823ff', '全局权限策略', 'global_perms_type', '全局权限策略', '0', 'admin', '2019-05-10 17:54:05', NULL, NULL, 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('4c753b5293304e7a445fd2741b46529d', '字典状态', 'dict_item_status', NULL, '0', 'admin', '2020-06-18 23:18:42', 'admin', '2019-03-30 19:33:52', 1, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('4d7fec1a7799a436d26d02325eff295e', '优先级', 'priority', '优先级', '0', 'admin', '2019-03-16 17:03:34', 'admin', '2019-04-16 17:39:23', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('4e4602b3e3686f0911384e188dc7efb4', '条件规则', 'rule_conditions', NULL, '0', 'admin', '2019-04-01 10:15:03', 'admin', '2019-04-01 10:30:47', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('4f69be5f507accea8d5df5f11346181a', '发送消息类型', 'msgType', NULL, '0', 'admin', '2019-04-11 14:27:09', NULL, NULL, 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('5', '系统用户状态', 'sys_user_state', NULL, '0', 'edwiin', '2023-12-14 13:42:18', NULL, '2024-01-08 14:27:53', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('55', '解析方式', 'chunk_analyze_method', NULL, '0', 'admin', '2024-08-16 17:09:36', NULL, '2024-08-16 17:09:38', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('56', '分块配置类型', 'chunk_cfg_type', NULL, '0', 'admin', '2024-08-16 17:25:09', NULL, '2024-08-16 17:25:12', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('6', '系统数据权限范围', 'sys_data_scope', NULL, '0', 'edwiin', '2023-12-14 14:39:22', NULL, '2024-01-08 14:27:53', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('63', '反馈类型', 'contact_type', NULL, '0', '2160', '2024-11-12 10:03:26', '2160', '2024-11-12 10:03:26', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('68168534ff5065a152bfab275c2136f8', '有效无效状态', 'valid_status', '有效无效状态', '0', 'admin', '2020-09-26 19:21:14', 'admin', '2019-04-26 19:21:23', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('6b78e3f59faec1a4750acff08030a79b', '用户类型', 'user_type', NULL, '0', NULL, '2019-01-04 14:59:01', 'admin', '2019-03-18 23:28:18', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('7', '系统操作日志操作类型', 'sys_operation_type', NULL, '0', 'edwiin', '2023-12-28 13:56:24', NULL, '2024-01-08 14:27:53', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('8', '系统参数类型', 'sys_setting_type', NULL, '0', NULL, '2024-01-08 14:27:53', NULL, '2024-01-08 14:27:53', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('83bfb33147013cc81640d5fd9eda030c', '日志类型', 'log_type', NULL, '0', 'admin', '2019-03-18 23:22:19', NULL, NULL, 1, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('845da5006c97754728bf48b6a10f79cc', '状态', 'status', NULL, '0', 'admin', '2019-03-18 21:45:25', 'admin', '2019-03-18 21:58:25', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('880a895c98afeca9d9ac39f29e67c13e', '操作类型', 'operate_type', '操作类型', '0', 'admin', '2019-07-22 10:54:29', NULL, NULL, 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('8dfe32e2d29ea9430a988b3b558bf233', '发布状态', 'send_status', '发布状态', '0', 'admin', '2019-04-16 17:40:42', NULL, NULL, 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('9', '素材发布状态', 'cms_material_status', NULL, '0', 'ad', '2024-03-11 15:23:19', NULL, '2024-03-15 10:09:27', NULL, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('a7adbcd86c37f7dbc9b66945c82ef9e6', '1是0否', 'yn', NULL, '0', 'admin', '2019-05-22 19:29:29', NULL, NULL, 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('a9d9942bd0eccb6e89de92d130ec4c4a', '消息发送状态', 'msgSendStatus', NULL, '0', 'admin', '2019-04-12 18:18:17', NULL, NULL, 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('ac2f7c0c5c5775fcea7e2387bcb22f01', '菜单类型', 'menu_type', NULL, '0', 'admin', '2020-12-18 23:24:32', 'admin', '2019-04-01 15:27:06', 1, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('c36169beb12de8a71c8683ee7c28a503', '部门状态', 'depart_status', NULL, '0', 'admin', '2019-03-18 21:59:51', NULL, NULL, 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('df693b4a95a411ed9cf6525400d7be69', '预设正则表达式规则', 'km_sensitive_off_match_regular', '知识库文件脱敏匹配预设正则表达式规则', '0', 'admin', '2023-01-14 22:13:01', 'admin', '2023-01-15 13:22:40', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('ed9b533094f911ed9cf6525400d7be69', '脱敏匹配规则类型', 'km_sensitive_off_match_type', '知识库文件脱敏匹配规则类型', '0', 'admin', '2023-01-14 22:13:01', 'admin', '2023-01-15 13:22:40', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('ed9ec0a094f911ed9cf6525400d7be69', '脱敏替换方法', 'km_sensitive_off_replace_type', '知识库文件脱敏替换方法', '0', 'admin', '2023-01-14 22:13:01', 'admin', '2023-01-15 13:22:40', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('eda1457a94f911ed9cf6525400d7be69', '脱敏替换内容类型', 'km_sensitive_off_replace_content_type', '知识库文件脱敏替换内容类型', '0', 'admin', '2023-01-14 22:13:01', 'admin', '2023-01-15 13:22:40', 0, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('fc6cd58fde2e8481db10d3a1e68ce70c', '用户状态', 'user_status', NULL, '0', 'admin', '2019-03-18 21:57:25', 'admin', '2019-03-18 23:11:58', 1, '1', 1);
INSERT INTO `pub_dict_info` VALUES ('fc6cd58fde2e8481db10d3a1e68ce70d', '知识产生来源', 'sys_doc_source_type', NULL, '0', 'admin', '2023-03-18 21:57:25', 'admin', '2023-03-18 23:11:58', 1, '1', 1);

-- ----------------------------
-- Table structure for pub_dict_item_info
-- ----------------------------
DROP TABLE IF EXISTS `pub_dict_item_info`;
CREATE TABLE `pub_dict_item_info`  (
  `id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键ID(存在ID重复)',
  `dict_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '字典id',
  `item_text` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '字典项文本',
  `item_value` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '字典项值',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '描述',
  `sort_no` decimal(11, 0) NULL DEFAULT NULL COMMENT '排序',
  `status` tinyint(1) NULL DEFAULT 1 COMMENT '状态（1启用 0不启用）',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT NULL,
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `update_time` datetime NULL DEFAULT NULL,
  `tenant_id` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '租户编号',
  `default_flag` tinyint NULL DEFAULT NULL COMMENT '默认值标签',
  `del_flag` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '删除标志'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pub_dict_item_info
-- ----------------------------
INSERT INTO `pub_dict_item_info` VALUES ('41d7aaa40c9b61756ffb1f28da5ead8e', '0b5d19e1fce4b2e6647e6b4a17760c14', '通知公告', '1', NULL, 1, 1, 'admin', '2019-04-22 18:01:57', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('b029a41a851465332ee4ee69dcf0a4c2', '0b5d19e1fce4b2e6647e6b4a17760c14', '系统消息', '2', NULL, 1, 1, 'admin', '2019-02-22 18:02:08', 'admin', '2019-04-22 18:02:13', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1174509082208395266', '1174511106530525185', '岗位', '3', '岗位', 1, 1, 'admin', '2019-09-19 10:31:16', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1174511197735665665', '1174511106530525185', '公司', '1', '公司', 1, 1, 'admin', '2019-09-19 10:31:05', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1174511244036587521', '1174511106530525185', '部门', '2', '部门', 1, 1, 'admin', '2019-09-19 10:31:16', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1178295553450061826', '1178295274528845826', '可编辑(未授权禁用)', '2', NULL, 2, 1, 'admin', '2019-09-29 21:08:46', 'admin', '2019-09-29 21:09:18', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1178295639554928641', '1178295274528845826', '可见(未授权不可见)', '1', NULL, 1, 1, 'admin', '2019-09-29 21:09:06', 'admin', '2019-09-29 21:09:24', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1199517884758368257', '1199517671259906049', '一般', '1', NULL, 1, 1, 'admin', '2019-11-27 10:38:44', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1199517914017832962', '1199517671259906049', '重要', '2', NULL, 1, 1, 'admin', '2019-11-27 10:38:51', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1199517941339529217', '1199517671259906049', '紧急', '3', NULL, 1, 1, 'admin', '2019-11-27 10:38:58', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1209733775114702850', '1209733563293962241', 'MySQL5.5', '1', NULL, 1, 1, 'admin', '2019-12-25 15:13:02', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1209733839933476865', '1209733563293962241', 'Oracle', '2', NULL, 3, 1, 'admin', '2019-12-25 15:13:18', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1209733903020003330', '1209733563293962241', 'SQLServer', '3', NULL, 4, 1, 'admin', '2019-12-25 15:13:33', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1334440962954936321', '1209733563293962241', 'MYSQL5.7', '4', NULL, 1, 1, 'admin', '2020-12-03 18:16:02', 'admin', '2020-12-03 18:16:02', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1250688147579228161', '1250687930947620866', '正常', '0', NULL, 1, 1, 'admin', '2020-04-16 15:31:05', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1250688201064992770', '1250687930947620866', '停止', '-1', NULL, 1, 1, 'admin', '2020-04-16 15:31:18', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1280401815068295170', '1280401766745718786', '正常', '1', NULL, 1, 1, 'admin', '2020-07-07 15:22:36', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1280401847607705602', '1280401766745718786', '冻结', '0', NULL, 1, 1, 'admin', '2020-07-07 15:22:44', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1356445705549975553', '1356445645198135298', '是', 'Y', NULL, 1, 1, 'admin', '2021-02-02 11:33:52', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1356445754212290561', '1356445645198135298', '否', 'N', NULL, 1, 1, 'admin', '2021-02-02 11:34:04', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('15ef0126974111ed9cf6525400d7ba69', '1415509679443711117', '凭密码访问', '0', '凭密码访问', 14, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('15ef0126974111ed9cf6525400d7ba19', '1415509679443711117', '可公开访问', '1', '可公开访问', 14, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('15ef0126974111ed9cf6525400d7ba29', '1415509679443711117', '站内访问', '2', '站内特定用户访问', 14, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1625843814290513922', '1415574243599777794', '样例分类', '1', 'test123242345345345', 1, 1, 'admin', '2023-02-15 21:05:47', 'admin', '2024-11-21 18:48:15', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1418496971277398018', '1418495479619317761', '入库失败', '-1', NULL, 1, 1, 'admin', '2021-07-23 04:03:27', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1418497014818467842', '1418495479619317761', '等待入库', '0', NULL, 1, 1, 'admin', '2021-07-23 04:03:37', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1418497058619584514', '1418495479619317761', '已入库', '1', NULL, 1, 1, 'admin', '2021-07-23 04:03:48', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1418497118333890561', '1418495479619317761', '不需要入库', '2', NULL, 1, 1, 'admin', '2021-07-23 04:04:02', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1420564005536411661', '1420563456950808577', '修改', '6', '修改', 6, 1, 'admin', '2021-07-29 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1420564005536411664', '1420563456950808577', '删除', '7', '删除', 7, 1, 'admin', '2021-07-29 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1420563600144347137', '1420563456950808577', '上传', '0', '上传', 0, 1, 'admin', '2021-07-29 09:55:30', 'admin', '2021-07-29 09:55:57', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1420563852746305538', '1420563456950808577', '修改预览文档', '3', '修改预览文档', 3, 1, 'admin', '2021-07-29 09:56:30', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1420563930554839041', '1420563456950808577', '下载', '4', '下载', 4, 1, 'admin', '2021-07-29 09:56:49', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1420564005536411650', '1420563456950808577', '预览', '5', '预览', 5, 1, 'admin', '2021-07-29 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1420564005536411665', '1420563456950808577', '编辑文件', '8', '编辑文件', 8, 1, 'admin', '2022-10-29 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1420563682348511233', '1420563456950808577', '审核通过', '1', '审核通过', 1, 1, 'admin', '2021-07-29 09:55:49', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1420563785893294082', '1420563456950808577', '审核拒绝', '2', '审核拒绝', 2, 1, 'admin', '2021-07-29 09:56:14', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1435461449668542466', '1435461054779015169', '草稿', '0', NULL, 1, 1, 'admin', '2021-09-08 12:34:14', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1435461470677811202', '1435461054779015169', '待审核', '1', NULL, 1, 1, 'admin', '2021-09-08 12:34:19', 'admin', '2021-09-08 12:35:03', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1435461526139092994', '1435461054779015169', '审核通过', '2', NULL, 1, 1, 'admin', '2021-09-08 12:34:32', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1435461599442944002', '1435461054779015169', '审核驳回', '3', NULL, 1, 1, 'admin', '2021-09-08 12:34:50', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1435764110502576129', '1435763999777144834', '分类', '1', NULL, 1, 1, 'admin', '2021-09-09 08:36:54', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1435764144711319554', '1435763999777144834', '状态', '2', NULL, 1, 1, 'admin', '2021-09-09 08:37:02', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1435764240131735554', '1435763999777144834', '标签', '4', NULL, 1, 1, 'admin', '2021-09-09 08:37:25', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1435764293730746370', '1435763999777144834', '知识专题', '5', NULL, 1, 1, 'admin', '2021-09-09 08:37:37', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1446749165269880833', '1446749054125019137', '公开', '0', NULL, 1, 1, 'admin', '2021-10-09 16:07:35', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1446749218503987201', '1446749054125019137', '不公开', '1', NULL, 1, 1, 'admin', '2021-10-09 16:07:48', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1450412465588580354', '1450412344901677057', '部门内公开', '1', '', 2, 1, NULL, '2021-10-19 18:44:14', 'admin', '2022-06-01 13:48:44', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1450412578524409857', '1450412344901677057', '全局公开', '0', '', 1, 1, NULL, '2021-10-19 18:44:41', 'admin', '2022-06-01 13:48:38', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1450412465588582134', '1450412344901677057', '默认不公开', '-1', '', 2, 1, NULL, '2021-10-19 18:44:14', 'admin', '2022-06-01 13:48:44', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('ba27737829c6e0e582e334832703d75e', '236e8a4baff0db8c62c00dd95632834f', '同步', '1', '同步', 1, 1, 'admin', '2019-05-15 15:28:15', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('e94eb7af89f1dbfa0d823580a7a6e66a', '236e8a4baff0db8c62c00dd95632834f', '不同步', '0', '不同步', 2, 1, 'admin', '2019-05-15 15:28:28', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1030a2652608f5eac3b49d70458b8532', '2e02df51611a4b9632828ab7e5338f00', '禁用', '2', '禁用', 2, 1, 'admin', '2021-03-26 18:27:28', 'admin', '2019-04-26 18:39:11', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('538fca35afe004972c5f3947c039e766', '2e02df51611a4b9632828ab7e5338f00', '显示', '1', '显示', 1, 1, 'admin', '2025-03-26 18:27:13', 'admin', '2019-04-26 18:39:07', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('0c9532916f5cd722017b46bc4d953e41', '2f0320997ade5dd147c90130f7218c3e', '指定用户', 'USER', NULL, NULL, 1, 'admin', '2019-03-17 21:22:19', 'admin', '2019-03-17 21:22:28', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('5b65a88f076b32e8e69d19bbaadb52d5', '2f0320997ade5dd147c90130f7218c3e', '全体用户', 'ALL', NULL, NULL, 1, 'admin', '2020-10-17 21:22:43', 'admin', '2019-03-28 22:17:09', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('05a2e732ce7b00aa52141ecc3e330b4e', '3486f32803bb953e7155dab3513dc68b', '已删除', '1', NULL, NULL, 1, 'admin', '2025-10-18 21:46:56', 'admin', '2019-03-28 22:23:20', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('b2a8b4bb2c8e66c2c4b1bb086337f393', '3486f32803bb953e7155dab3513dc68b', '正常', '0', NULL, NULL, 1, 'admin', '2022-10-18 21:46:48', 'admin', '2019-03-28 22:22:20', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('5d84a8634c8fdfe96275385075b105c9', '3d9a351be3436fbefb1307d4cfb49bf2', '女', '2', NULL, 2, 1, NULL, '2019-01-04 14:56:56', NULL, '2019-01-04 17:38:12', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('df168368dcef46cade2aadd80100d8aa', '3d9a351be3436fbefb1307d4cfb49bf2', '男', '1', NULL, 1, 1, NULL, '2027-08-04 14:56:49', 'admin', '2019-03-23 22:44:44', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('83250269359855501ec4e9c0b7e21596', '4274efc2292239b6f000b153f50823ff', '可见/可访问(授权后可见/可访问)', '1', NULL, 1, 1, 'admin', '2019-05-10 17:54:51', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('8cdf08045056671efd10677b8456c999', '4274efc2292239b6f000b153f50823ff', '可编辑(未授权时禁用)', '2', NULL, 2, 1, 'admin', '2019-05-10 17:55:38', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('8c618902365ca681ebbbe1e28f11a548', '4c753b5293304e7a445fd2741b46529d', '启用', '1', NULL, 0, 1, 'admin', '2020-07-18 23:19:27', 'admin', '2019-05-17 14:51:18', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('9a96c4a4e4c5c9b4e4d0cbf6eb3243cc', '4c753b5293304e7a445fd2741b46529d', '不启用', '0', NULL, 1, 1, 'admin', '2019-03-18 23:19:53', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('0072d115e07c875d76c9b022e2179128', '4d7fec1a7799a436d26d02325eff295e', '低', 'L', '低', 3, 1, 'admin', '2019-04-16 17:04:59', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('6d4e26e78e1a09699182e08516c49fc4', '4d7fec1a7799a436d26d02325eff295e', '高', 'H', '高', 1, 1, 'admin', '2019-04-16 17:04:24', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('8ff48e657a7c5090d4f2a59b37d1b878', '4d7fec1a7799a436d26d02325eff295e', '中', 'M', '中', 2, 1, 'admin', '2019-04-16 17:04:40', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1234371726545010689', '4e4602b3e3686f0911384e188dc7efb4', '左模糊', 'LEFT_LIKE', '左模糊', 7, 1, 'admin', '2020-03-02 14:55:27', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1234371809495760898', '4e4602b3e3686f0911384e188dc7efb4', '右模糊', 'RIGHT_LIKE', '右模糊', 7, 1, 'admin', '2020-03-02 14:55:47', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('23a5bb76004ed0e39414e928c4cde155', '4e4602b3e3686f0911384e188dc7efb4', '不等于', '!=', '不等于', 3, 1, 'admin', '2019-04-01 16:46:15', 'admin', '2019-04-01 17:48:40', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('25847e9cb661a7c711f9998452dc09e6', '4e4602b3e3686f0911384e188dc7efb4', '小于等于', '<=', '小于等于', 6, 1, 'admin', '2019-04-01 16:44:34', 'admin', '2019-04-01 17:49:10', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('41fa1e9571505d643aea87aeb83d4d76', '4e4602b3e3686f0911384e188dc7efb4', '等于', '=', '等于', 4, 1, 'admin', '2019-04-01 16:45:24', 'admin', '2019-04-01 17:49:00', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('5584c21993bde231bbde2b966f2633ac', '4e4602b3e3686f0911384e188dc7efb4', '自定义SQL表达式', 'USE_SQL_RULES', '自定义SQL表达式', 9, 1, 'admin', '2019-04-01 10:45:24', 'admin', '2019-04-01 17:49:27', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('66c952ae2c3701a993e7db58f3baf55e', '4e4602b3e3686f0911384e188dc7efb4', '大于', '>', '大于', 1, 1, 'admin', '2019-04-01 10:45:46', 'admin', '2019-04-01 17:48:29', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('6d404fd2d82311fbc87722cd302a28bc', '4e4602b3e3686f0911384e188dc7efb4', '模糊', 'LIKE', '模糊', 7, 1, 'admin', '2019-04-01 16:46:02', 'admin', '2019-04-01 17:49:20', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('84778d7e928bc843ad4756db1322301f', '4e4602b3e3686f0911384e188dc7efb4', '大于等于', '>=', '大于等于', 5, 1, 'admin', '2019-04-01 10:46:02', 'admin', '2019-04-01 17:49:05', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('adcf2a1fe93bb99a84833043f475fe0b', '4e4602b3e3686f0911384e188dc7efb4', '包含', 'IN', '包含', 8, 1, 'admin', '2019-04-01 16:45:47', 'admin', '2019-04-01 17:49:24', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('e6329e3a66a003819e2eb830b0ca2ea0', '4e4602b3e3686f0911384e188dc7efb4', '小于', '<', '小于', 2, 1, 'admin', '2019-04-01 16:44:15', 'admin', '2019-04-01 17:48:34', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1199607547704647681', '4f69be5f507accea8d5df5f11346181a', '系统', '4', NULL, 1, 1, 'admin', '2019-11-27 16:35:02', 'admin', '2019-11-27 19:37:46', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('222705e11ef0264d4214affff1fb4ff9', '4f69be5f507accea8d5df5f11346181a', '短信', '1', NULL, 1, 1, 'admin', '2023-02-28 10:50:36', 'admin', '2019-04-28 10:58:11', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('6a7a9e1403a7943aba69e54ebeff9762', '4f69be5f507accea8d5df5f11346181a', '邮件', '2', NULL, 2, 1, 'admin', '2031-02-28 10:50:44', 'admin', '2019-04-28 10:59:03', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('8bccb963e1cd9e8d42482c54cc609ca2', '4f69be5f507accea8d5df5f11346181a', '微信', '3', NULL, 3, 1, 'admin', '2021-05-11 14:29:12', 'admin', '2019-04-11 14:29:31', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2d51376643f220afdeb6d216a8ac2c01', '68168534ff5065a152bfab275c2136f8', '有效', '1', '有效', 2, 1, 'admin', '2019-04-26 19:22:01', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('b5f3bd5f66bb9a83fecd89228c0d93d1', '68168534ff5065a152bfab275c2136f8', '无效', '0', '无效', 1, 1, 'admin', '2019-04-26 19:21:49', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('f37f90c496ec9841c4c326b065e00bb2', '83bfb33147013cc81640d5fd9eda030c', '登录日志', '1', NULL, NULL, 1, 'admin', '2019-03-18 23:22:37', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('4f05fb5376f4c61502c5105f52e4dd2b', '83bfb33147013cc81640d5fd9eda030c', '操作日志', '2', NULL, NULL, 1, 'admin', '2019-03-18 23:22:49', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('f2a7920421f3335afdf6ad2b342f6b5d', '845da5006c97754728bf48b6a10f79cc', '冻结', '2', NULL, NULL, 1, 'admin', '2019-03-18 21:46:02', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('43d2295b8610adce9510ff196a49c6e9', '845da5006c97754728bf48b6a10f79cc', '正常', '1', NULL, NULL, 1, 'admin', '2019-03-18 21:45:51', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('f80a8f6838215753b05e1a5ba3346d22', '880a895c98afeca9d9ac39f29e67c13e', '删除', '4', NULL, 4, 1, 'admin', '2019-07-22 10:55:14', 'admin', '2019-07-22 10:55:30', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('5d833f69296f691843ccdd0c91212b6b', '880a895c98afeca9d9ac39f29e67c13e', '修改', '3', NULL, 3, 1, 'admin', '2019-07-22 10:55:07', 'admin', '2019-07-22 10:55:41', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('948923658baa330319e59b2213cda97c', '880a895c98afeca9d9ac39f29e67c13e', '添加', '2', NULL, 2, 1, 'admin', '2019-07-22 10:54:59', 'admin', '2019-07-22 10:55:36', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('a1e7d1ca507cff4a480c8caba7c1339e', '880a895c98afeca9d9ac39f29e67c13e', '导出', '6', NULL, 6, 1, 'admin', '2019-07-22 12:06:50', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('bcec04526b04307e24a005d6dcd27fd6', '880a895c98afeca9d9ac39f29e67c13e', '导入', '5', NULL, 5, 1, 'admin', '2019-07-22 12:06:41', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('c53da022b9912e0aed691bbec3c78473', '880a895c98afeca9d9ac39f29e67c13e', '查询', '1', NULL, 1, 1, 'admin', '2019-07-22 10:54:51', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('308c8aadf0c37ecdde188b97ca9833f5', '8dfe32e2d29ea9430a988b3b558bf233', '已发布', '1', '已发布', 2, 1, 'admin', '2019-04-16 17:41:24', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('333e6b2196e01ef9a5f76d74e86a6e33', '8dfe32e2d29ea9430a988b3b558bf233', '未发布', '0', '未发布', 1, 1, 'admin', '2019-04-16 17:41:12', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('a2be752dd4ec980afaec1efd1fb589af', '8dfe32e2d29ea9430a988b3b558bf233', '已撤销', '2', '已撤销', 3, 1, 'admin', '2019-04-16 17:41:39', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('51222413e5906cdaf160bb5c86fb827c', 'a7adbcd86c37f7dbc9b66945c82ef9e6', '是', '1', NULL, 1, 1, 'admin', '2019-05-22 19:29:45', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('c5700a71ad08994d18ad1dacc37a71a9', 'a7adbcd86c37f7dbc9b66945c82ef9e6', '否', '0', NULL, 1, 1, 'admin', '2019-05-22 19:29:55', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('f16c5706f3ae05c57a53850c64ce7c45', 'a9d9942bd0eccb6e89de92d130ec4c4a', '发送成功', '1', NULL, 2, 1, 'admin', '2019-04-12 18:19:43', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('33bc9d9f753cf7dc40e70461e50fdc54', 'a9d9942bd0eccb6e89de92d130ec4c4a', '发送失败', '2', NULL, 3, 1, 'admin', '2019-04-12 18:20:02', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('69cacf64e244100289ddd4aa9fa3b915', 'a9d9942bd0eccb6e89de92d130ec4c4a', '未发送', '0', NULL, 1, 1, 'admin', '2019-04-12 18:19:23', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('7ccf7b80c70ee002eceb3116854b75cb', 'ac2f7c0c5c5775fcea7e2387bcb22f01', '按钮权限', '2', NULL, NULL, 1, 'admin', '2019-03-18 23:25:40', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('86f19c7e0a73a0bae451021ac05b99dd', 'ac2f7c0c5c5775fcea7e2387bcb22f01', '子菜单', '1', NULL, NULL, 1, 'admin', '2019-03-18 23:25:27', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('aa0d8a8042a18715a17f0a888d360aa4', 'ac2f7c0c5c5775fcea7e2387bcb22f01', '一级菜单', '0', NULL, NULL, 1, 'admin', '2019-03-18 23:24:52', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('75b260d7db45a39fc7f21badeabdb0ed', 'c36169beb12de8a71c8683ee7c28a503', '不启用', '0', NULL, NULL, 1, 'admin', '2019-03-18 23:29:41', 'admin', '2019-03-18 23:29:54', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('7688469db4a3eba61e6e35578dc7c2e5', 'c36169beb12de8a71c8683ee7c28a503', '启用', '1', NULL, NULL, 1, 'admin', '2019-03-18 23:29:28', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('bcce1c8a974011ed9cf6525400d7be69', 'df693b4a95a411ed9cf6525400d7be69', '电子邮件', '1', '\\w[-\\w.+]*@([A-Za-z0-9][-A-Za-z0-9]+\\.)+[A-Za-z]{2,14}', 1, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('15c99630974111ed9cf6525400d7be69', 'df693b4a95a411ed9cf6525400d7be69', '身份证(18位)', '2', '[1-9]\\d{5}[1-9]\\d{3}((0\\d)|(1[0-2]))(([0|1|2]\\d)|3[0-1])\\d{3}([0-9]|X)', 2, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('15ccc92c974111ed9cf6525400d7be69', 'df693b4a95a411ed9cf6525400d7be69', '手机号', '3', '(13[0-9]|14[5|7]|15[0|1|2|3|5|6|7|8|9]|18[0|1|2|3|5|6|7|8|9])\\d{8}', 3, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('15cf9aa5974111ed9cf6525400d7be69', 'df693b4a95a411ed9cf6525400d7be69', '国内固定电话号码', '4', '(\\d{3,4}-)?\\d{7,8}', 4, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('15d33b99974111ed9cf6525400d7be69', 'df693b4a95a411ed9cf6525400d7be69', '车牌号', '5', '[京津沪渝冀豫云辽黑湘皖鲁新苏浙赣鄂桂甘晋蒙陕吉闽贵粤青藏川宁琼使领][A-HJ-NP-Z][A-HJ-NP-Z0-9]{4,5}[A-HJ-NP-Z0-9挂学警港澳]', 5, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('15d6be3b974111ed9cf6525400d7be69', 'df693b4a95a411ed9cf6525400d7be69', '日期', '6', '[1-2]\\d{3}(-|/|年)(0?[1-9]|1[0-2])(-|/|月)(30|31|((1|2)[0-9])|0?[1-9])日?', 6, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('15da19ad974111ed9cf6525400d7be69', 'df693b4a95a411ed9cf6525400d7be69', '带千分位金额', '7', '\\d+(,\\d{3})*(\\.\\d{1,2})', 7, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('15dcf828974111ed9cf6525400d7be69', 'df693b4a95a411ed9cf6525400d7be69', '带元的金额', '8', '[0-9]+(\\.\\d{1,2})?[亿|万|千|百]?元', 8, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('15dfda85974111ed9cf6525400d7be69', 'df693b4a95a411ed9cf6525400d7be69', '中文大写金额', '9', '([壹贰叁肆伍陆柒捌玖]+(万|仟|佰|拾)?(圆|角|分)?零?整?)+', 9, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('15e2c060974111ed9cf6525400d7be69', 'df693b4a95a411ed9cf6525400d7be69', '银行卡号码', '10', '[1-9]\\d{12,16}', 10, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('15e58ab2974111ed9cf6525400d7be69', 'df693b4a95a411ed9cf6525400d7be69', '文件编号', '11', '文件编号[：|:][A-Za-z]{1,5}\\d{6,10}', 11, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('15e917cc974111ed9cf6525400d7be69', 'df693b4a95a411ed9cf6525400d7be69', '招标编号', '12', '招标编号(：|:)[A-Za-z0-9-]{10,30}', 12, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('15ec1099974111ed9cf6525400d7be69', 'df693b4a95a411ed9cf6525400d7be69', '技术指标', '13', '\\d+(\\.\\d+)?((m/s|km/s|KM/S|ml|ML|mL|cm|CM|mm|MM|m|M)|(~|-|x|X|×))+\\d*(\\.\\d+)?(cm|CM|mm|MM|m|M)?', 13, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('15ef0126974111ed9cf6525400d7be69', 'df693b4a95a411ed9cf6525400d7be69', '审核|拟稿|主持人', '14', '(审核|拟稿|主持)人?[:|：|][\\u4e00-\\u9fa5]{2,4}', 14, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('509e142294fa11ed9cf6525400d7be69', 'ed9b533094f911ed9cf6525400d7be69', '预设正则表达式规则', 'preset', '预设正则表达式规则', 1, 0, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('50a12d2794fa11ed9cf6525400d7be69', 'ed9b533094f911ed9cf6525400d7be69', '自定义正则表达式规则', 'custom', '自定义正则表达式规则', 2, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('50a3e99894fa11ed9cf6525400d7be69', 'ed9b533094f911ed9cf6525400d7be69', '固定值', 'fixed', '固定值', 3, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('50b3acd794fa11ed9cf6525400d7be69', 'ed9ec0a094f911ed9cf6525400d7be69', '固定值', '1', '固定值', 1, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('50b6ca5b94fa11ed9cf6525400d7be69', 'ed9ec0a094f911ed9cf6525400d7be69', '随机值', '2', '随机值', 2, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('50a7ceb994fa11ed9cf6525400d7be69', 'eda1457a94f911ed9cf6525400d7be69', '电子邮件', '1', '电子邮件', 1, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('50aa975d94fa11ed9cf6525400d7be69', 'eda1457a94f911ed9cf6525400d7be69', '手机号码', '2', '手机号码', 2, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('50ad608594fa11ed9cf6525400d7be69', 'eda1457a94f911ed9cf6525400d7be69', '固话号码', '3', '固话号码', 3, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('50b0d74494fa11ed9cf6525400d7be69', 'eda1457a94f911ed9cf6525400d7be69', '身份证号', '4', '身份证号', 4, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('f3425f0f957811ed9cf6525400d7be69', 'eda1457a94f911ed9cf6525400d7be69', '用*号隐藏隐藏', '999', '用*号隐藏隐藏', 999, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('78ea6cadac457967a4b1c4eb7aaa418c', 'fc6cd58fde2e8481db10d3a1e68ce70c', '正常', '1', NULL, NULL, 1, 'admin', '2019-03-18 23:30:28', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('81fb2bb0e838dc68b43f96cc309f8257', 'fc6cd58fde2e8481db10d3a1e68ce70c', '冻结', '2', NULL, NULL, 1, 'admin', '2019-03-18 23:30:37', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1450412465588582144', 'fc6cd58fde2e8481db10d3a1e68ce70d', '在线知识', '1', '', 1, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1450412465588582144', 'fc6cd58fde2e8481db10d3a1e68ce70d', 'word产生', '2', '', 2, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1450412465588582144', 'fc6cd58fde2e8481db10d3a1e68ce70d', '网络资源', '4', '', 4, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1450412465588582144', 'fc6cd58fde2e8481db10d3a1e68ce70d', '外部导入文件', '7', '', 7, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1450412465588582144', 'fc6cd58fde2e8481db10d3a1e68ce70d', '外部导入文本', '8', '', 8, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1450412465588582144', 'fc6cd58fde2e8481db10d3a1e68ce70d', '接口自动创建', '9', '', 9, 1, 'admin', '2023-01-15 09:57:06', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1', '1', '否', '0', NULL, 0, 1, 'edwiin', '2023-12-13 09:40:32', NULL, '2024-03-25 14:06:57', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2', '1', '是', '1', NULL, 0, 1, 'edwiin', '2023-12-13 09:40:56', '2160', '2024-10-25 16:43:43', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('3', '2', '正常', '1', NULL, 0, 1, 'edwiin', '2023-12-13 09:40:56', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('4', '2', '停用', '0', NULL, 1, 1, 'edwiin', '2023-12-13 09:40:56', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('5', '3', '目录', '0', NULL, 0, 1, 'edwiin', '2023-12-13 09:40:56', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('6', '3', '菜单', '1', NULL, 1, 1, 'edwiin', '2023-12-13 09:40:56', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('7', '3', '按钮', '2', NULL, 2, 1, 'edwiin', '2023-12-13 09:40:56', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('8', '4', '显示', '0', NULL, 0, 1, 'edwiin', '2023-12-13 09:40:56', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('9', '4', '隐藏', '1', NULL, 1, 1, 'edwiin', '2023-12-13 09:40:56', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('10', '5', '正常', '0', NULL, 0, 1, 'edwiin', '2023-12-14 13:40:56', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('11', '5', '禁用', '1', NULL, 1, 1, 'edwiin', '2023-12-14 13:40:56', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('12', '5', '离职', '2', NULL, 2, 1, 'edwiin', '2023-12-14 13:40:56', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('13', '6', '全部', '1', NULL, 1, 1, 'edwiin', '2023-12-14 13:40:56', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('14', '6', '本部门及以下', '4', NULL, 4, 1, 'edwiin', '2023-12-14 13:40:56', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('15', '6', '本部门', '3', NULL, 3, 1, 'edwiin', '2023-12-14 13:40:56', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('16', '6', '仅本人', '5', NULL, 5, 1, 'edwiin', '2023-12-14 13:40:56', NULL, '2024-01-08 14:30:28', '1', 1, '0');
INSERT INTO `pub_dict_item_info` VALUES ('17', '6', '自定义', '2', NULL, 2, 1, 'edwiin', '2023-12-14 13:40:56', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('19', '7', '其他', 'OTHER', NULL, 0, 1, 'edwiin', '2023-12-28 13:56:55', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('20', '7', '新增', 'INSERT', NULL, 2, 1, 'edwiin', '2023-12-28 13:56:55', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('21', '7', '修改', 'UPDATE', NULL, 3, 1, 'edwiin', '2023-12-28 13:56:55', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('22', '7', '删除', 'DELETE', NULL, 4, 1, 'edwiin', '2023-12-28 13:56:55', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('23', '7', '授权', 'GRANT', NULL, 5, 1, 'edwiin', '2023-12-28 13:56:55', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('24', '7', '导出', 'EXPORT', NULL, 6, 1, 'edwiin', '2023-12-28 13:56:55', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('25', '7', '导入', 'IMPORT', NULL, 7, 1, 'edwiin', '2023-12-28 13:56:55', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('26', '7', '强退', 'FORCE', NULL, 8, 1, 'edwiin', '2023-12-28 13:56:55', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('27', '7', '生成代码', 'GENCODE', NULL, 9, 1, 'edwiin', '2023-12-28 13:56:55', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('28', '7', '清空数据', 'CLEAN', NULL, 10, 1, 'edwiin', '2023-12-28 13:56:55', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('29', '8', '系统参数', '0', NULL, 0, 1, NULL, '2024-01-08 14:29:42', NULL, '2024-01-08 14:30:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('30', '8', '用户参数', '1', NULL, 1, 1, NULL, '2024-01-08 14:29:58', NULL, '2024-01-08 14:30:33', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('31', '9', '发布', '1', NULL, 0, 1, 'ad', '2024-03-11 15:28:02', NULL, '2024-03-12 09:54:23', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('32', '9', '待发布', '0', NULL, 0, 1, 'ad', '2024-03-11 15:28:10', NULL, '2024-03-12 13:26:10', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('33', '10', '启用', '1', NULL, 0, 1, NULL, '2024-03-12 15:32:29', NULL, '2024-03-12 15:32:29', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('34', '10', '停用', '0', NULL, 1, 1, NULL, '2024-03-12 15:32:55', NULL, '2024-03-12 15:32:55', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('35', '12', '下拉框', 'select', NULL, 0, 1, NULL, '2024-03-14 17:48:09', NULL, '2024-03-14 17:48:09', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('36', '12', '文本框', 'input', NULL, 1, 1, NULL, '2024-03-14 17:51:31', NULL, '2024-03-14 18:07:50', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('37', '12', '上传', 'upload', NULL, 2, 1, NULL, '2024-03-14 17:51:56', NULL, '2024-03-14 17:53:01', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('38', '12', '数字', 'number', NULL, 3, 1, NULL, '2024-03-14 17:52:23', NULL, '2024-03-14 17:53:09', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('39', '12', '文本域', 'textarea', NULL, 4, 1, NULL, '2024-03-14 18:03:19', NULL, '2024-03-14 18:05:44', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('40', '12', '日期控件', 'dateTime', NULL, 5, 1, NULL, '2024-03-14 18:04:14', NULL, '2024-03-14 18:05:23', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('41', '12', '单选框', 'radio', NULL, 6, 1, NULL, '2024-03-14 18:05:13', NULL, '2024-03-14 18:05:13', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('42', '12', '复选框', 'checkbox', NULL, 7, 1, NULL, '2024-03-14 18:06:34', NULL, '2024-03-14 18:06:34', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('56', '17', '北京市', 'Beijing', NULL, 0, 1, NULL, '2024-03-19 11:33:30', NULL, '2024-03-19 11:33:30', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('57', '17', '浙江省', 'Zhejiang', NULL, 1, 1, NULL, '2024-03-19 11:33:41', NULL, '2024-03-19 11:33:41', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('58', '17', '四川省', 'Sichuan', NULL, 2, 1, NULL, '2024-03-19 11:33:59', NULL, '2024-03-19 11:33:59', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('59', '15', '男', '1', NULL, 0, 1, NULL, '2024-03-19 12:34:03', NULL, '2024-03-19 12:34:03', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('60', '15', '女', '0', NULL, 1, 1, NULL, '2024-03-19 12:34:09', NULL, '2024-03-19 12:34:16', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('61', '16', '篮球', 'basketball', NULL, 0, 1, NULL, '2024-03-19 12:35:06', NULL, '2024-03-19 12:35:06', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('62', '16', '足球', 'football', NULL, 1, 1, NULL, '2024-03-19 12:35:15', NULL, '2024-03-19 12:35:15', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('63', '16', '跑步', 'run', NULL, 2, 1, NULL, '2024-03-19 12:35:28', NULL, '2024-03-19 12:35:28', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('64', '18', '自然杂志', 'natural', NULL, 0, 1, NULL, '2024-03-19 15:08:39', NULL, '2024-03-19 15:09:03', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('65', '18', '科学期刊', 'science', NULL, 0, 1, NULL, '2024-03-19 15:08:51', NULL, '2024-03-19 15:09:19', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('66', '18', '文学作品', 'literature', NULL, 0, 1, NULL, '2024-03-19 15:09:39', NULL, '2024-03-19 15:09:39', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('67', '19', '可见', '1', NULL, 0, 1, NULL, '2024-03-25 09:58:18', NULL, '2024-03-25 09:58:37', '1', 1, '0');
INSERT INTO `pub_dict_item_info` VALUES ('68', '19', '不可见', '0', NULL, 1, 1, NULL, '2024-03-25 09:58:33', NULL, '2024-03-25 09:58:33', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('69', '20', '单行文本', 'input', NULL, 0, 1, NULL, '2024-03-25 14:32:30', NULL, '2024-03-25 14:33:05', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('70', '20', '多行文本', 'textarea', NULL, 0, 1, NULL, '2024-03-25 14:32:54', NULL, '2024-03-25 14:32:54', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('71', '20', '日期', 'dateTime', NULL, 0, 1, NULL, '2024-03-25 14:34:19', NULL, '2024-03-25 14:34:38', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('72', '20', '单选', 'radio', NULL, 0, 1, NULL, '2024-03-25 14:34:48', NULL, '2024-03-25 14:34:48', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('73', '20', '多选', 'checkbox', NULL, 0, 1, NULL, '2024-03-25 14:35:00', NULL, '2024-03-25 14:35:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('74', '21', '正常', '0', NULL, 0, 1, NULL, '2024-03-25 16:57:11', NULL, '2024-03-25 16:57:11', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('75', '21', '停用', '1', NULL, 0, 1, NULL, '2024-03-25 16:57:24', NULL, '2024-03-25 16:57:24', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('76', '22', '未触发', '0', NULL, 0, 1, 'ad', '2024-03-27 14:55:31', 'ad', '2024-03-27 14:55:31', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('77', '22', '触发', '1', NULL, 1, 1, 'ad', '2024-03-27 14:55:43', 'ad', '2024-03-27 14:55:43', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('78', '23', '正常', '0', NULL, 0, 1, NULL, '2024-03-27 15:57:51', NULL, '2024-03-27 15:57:51', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('79', '23', '停用', '1', NULL, 0, 1, NULL, '2024-03-27 15:58:03', NULL, '2024-03-27 15:58:03', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('80', '24', '自己', 'permissions_oneself', NULL, 0, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('81', '24', '本部门', 'permissions_this_department', NULL, 1, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('82', '24', '本部门及下属部门', 'permissions_this_department_sub', NULL, 2, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('83', '24', '全部', 'permissions_all', NULL, 3, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('84', '24', '自定义', 'permissions_custom', NULL, 4, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('85', '25', '模型moka-base', 'moka-base', NULL, 0, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('86', '26', '通用', 'chunk_method_universal', NULL, 0, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('87', '26', '问答', 'chunk_method_question_and_answer', NULL, 1, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('88', '27', '中文', 'language_chinese', NULL, 0, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('89', '28', '向量检索', 'vector_retrieval', NULL, 0, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('90', '28', '全文检索', 'fulltext_search', NULL, 1, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('91', '28', '混合检索', 'hybrid_search', NULL, 2, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('92', '29', '手动上传', 'file_source_manual_upload', NULL, 0, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('93', '29', '文件服务器拉取', 'file_source_file_server_pull', NULL, 1, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('94', '29', '网络爬虫', 'file_source_web_crawler', NULL, 2, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('95', '30', '启用', 'enable_stat_enable', NULL, 0, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 1, '0');
INSERT INTO `pub_dict_item_info` VALUES ('96', '30', '未启用', 'enable_stat_not_enabled', NULL, 1, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('97', '31', '未解析', 'analyze_stat_no_parse', NULL, 0, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 1, '0');
INSERT INTO `pub_dict_item_info` VALUES ('98', '31', '解析进行中', 'analyze_stat_parsing', NULL, 1, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('99', '31', '解析成功', 'analyze_stat_parsing_success', NULL, 2, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('100', '31', '解析失败', 'analyze_stat_parsing_fail', NULL, 3, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('101', '32', '不拆分', 'file_split_model_no_split', NULL, 0, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 1, '0');
INSERT INTO `pub_dict_item_info` VALUES ('102', '32', '按页码拆分', 'file_split_model_split_by_page', NULL, 1, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('103', '32', '按sheet页拆分', 'file_split_model_split_by_sheet', NULL, 2, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('104', '32', '按标题拆分', 'file_split_model_split_by_title', NULL, 3, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('105', '32', '按大小拆分', 'file_split_model_split_by_size', NULL, 4, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('106', '32', '按内容拆分', 'file_split_model_split_by_cont', NULL, 5, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('107', '33', '一级标题', 'title_level_01', NULL, 0, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('108', '33', '二级标题', 'title_level_02', NULL, 1, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('109', '33', '三级标题', 'title_level_03', NULL, 2, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('110', '34', '未拆分', 'split_stat_no_split', NULL, 0, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 1, '0');
INSERT INTO `pub_dict_item_info` VALUES ('111', '34', '拆分进行中', 'split_stat_split_ing', NULL, 1, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('112', '34', '拆分成功', 'split_stat_split_success', NULL, 2, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('113', '34', '拆分失败', 'split_stat_split_fail', NULL, 3, 1, 'admin', '2024-07-22 00:00:00', NULL, '2024-07-22 00:00:00', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('192', '55', '通用解析', 'General', NULL, 1, 1, 'ad', '2024-08-16 17:10:39', NULL, '2024-08-16 17:10:47', '1', 1, '0');
INSERT INTO `pub_dict_item_info` VALUES ('193', '56', '通用', 'chunk_cfg_type_general', NULL, 0, 1, 'ad', '2024-08-16 17:26:10', NULL, '2024-01-08 14:30:28', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('194', '56', '自定义', 'chunk_cfg_type_custom', NULL, 1, 1, 'ad', '2024-08-16 17:26:13', NULL, '2024-01-08 14:30:28', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('200', '63', '错误报告', 'A', NULL, 0, 1, '2160', '2024-11-12 10:04:06', '2160', '2024-11-12 10:29:38', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('201', '63', '功能请求', 'B', NULL, 1, 1, '2160', '2024-11-12 10:04:22', '2160', '2024-11-12 10:29:43', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('202', '63', '付款', 'C', NULL, 2, 1, '2160', '2024-11-12 10:04:31', '2160', '2024-11-12 10:29:48', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('203', '63', '邀请活动', 'D', NULL, 3, 1, '2160', '2024-11-12 10:04:41', '2160', '2024-11-12 10:29:52', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('204', '63', '商务合作', 'E', NULL, 4, 1, '2160', '2024-11-12 10:04:54', '2160', '2024-11-12 10:29:57', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('205', '63', '其他', 'F', NULL, 5, 1, '2160', '2024-11-12 10:05:02', '2160', '2024-11-12 10:30:03', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1889584170412187650', '1889572377962913793', 'team_knowledge_role_01', 'team_knowledge_role_01', NULL, 1, 1, NULL, '2025-02-12 15:55:48', NULL, NULL, '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1892018357171941377', '1892018357129998338', '文本库', 'TEXT_LIBRARY', NULL, NULL, 1, '超级管理员', '2025-02-19 09:08:23', '超级管理员', '2025-02-19 17:16:44', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1892018357192912897', '1892018357129998338', '定量库', 'QUANTITATIVE_LIBRARY', NULL, NULL, 1, '超级管理员', '2025-02-19 09:08:23', '超级管理员', '2025-02-19 17:16:44', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1892089440986230785', '1892089440948482050', '通用', 'chunk_cfg_type_general', NULL, NULL, 1, '超级管理员', '2025-02-19 13:50:51', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1892089441007202305', '1892089440948482050', '自定义', 'chunk_cfg_type_custom', NULL, NULL, 1, '超级管理员', '2025-02-19 13:50:51', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1892091320130891778', '1892091320105725954', 'moka-base', 'moka-base', NULL, NULL, 1, '超级管理员', '2025-02-19 13:58:19', NULL, NULL, '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1892102240626307074', '1892102240588558337', '向量检索', 'vector_retrieval', NULL, NULL, 1, '超级管理员', '2025-02-19 14:41:42', '超级管理员', '2025-02-19 14:47:57', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1892102240643084290', '1892102240588558337', '全文检索', 'fulltext_search', NULL, NULL, 1, '超级管理员', '2025-02-19 14:41:42', '超级管理员', '2025-02-19 14:47:57', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1892103999767736321', '1892103999721598978', 'text2sql', 'text2sql', NULL, NULL, 1, '超级管理员', '2025-02-19 14:48:42', NULL, NULL, '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1892116600912375809', '1892116600887209985', '未处理', 'analyze_stat_no_parse', NULL, NULL, 1, '超级管理员', '2025-02-19 15:38:46', '超级管理员', '2025-02-20 10:21:44', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1892116600929153025', '1892116600887209985', '处理中', 'analyze_stat_parsing', NULL, NULL, 1, '超级管理员', '2025-02-19 15:38:46', '超级管理员', '2025-02-20 10:21:44', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1892116600945930241', '1892116600887209985', '处理成功', 'analyze_stat_parsing_success', NULL, NULL, 1, '超级管理员', '2025-02-19 15:38:46', '超级管理员', '2025-02-20 10:21:44', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1892116600958513154', '1892116600887209985', '处理失败', 'analyze_stat_parsing_fail', NULL, NULL, 1, '超级管理员', '2025-02-19 15:38:46', '超级管理员', '2025-02-20 10:21:44', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1897097125406298113', '1892116600887209985', '未拆分', 'split_stat_no_split', NULL, 1, 1, 'admin', '2025-03-05 09:29:36', 'admin', '2025-03-05 09:29:36', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1897097125435658242', '1892116600887209985', '拆分进行中', 'split_stat_split_ing', NULL, 2, 1, 'admin', '2025-03-05 09:29:36', 'admin', '2025-03-05 09:29:36', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1897097125448241153', '1892116600887209985', '拆分成功', 'split_stat_split_success', NULL, 3, 1, 'admin', '2025-03-05 09:29:36', 'admin', '2025-03-05 09:29:36', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1897097125452435457', '1892116600887209985', '拆分失败', 'split_stat_split_fail', NULL, 4, 1, 'admin', '2025-03-05 09:29:36', 'admin', '2025-03-05 09:29:36', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1897097125473406977', '1892116600887209985', '解析进行中', 'analyze_stat_parsing', NULL, 5, 1, 'admin', '2025-03-05 09:29:36', 'admin', '2025-03-05 09:29:36', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1897097125481795586', '1892116600887209985', '解析成功', 'analyze_stat_parsing_success', NULL, 6, 1, 'admin', '2025-03-05 09:29:36', 'admin', '2025-03-05 09:29:36', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1897097125485989890', '1892116600887209985', '解析失败', 'analyze_stat_parsing_fail', NULL, 7, 1, 'admin', '2025-03-05 09:29:36', 'admin', '2025-03-05 09:29:36', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1901936018005811202', '1901936017968062465', '2', '23', NULL, 1, 1, '597341719361377838', '2025-03-18 17:57:38', '597341719361377838', '2025-03-18 17:57:38', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1901936053211299842', '1901936040817131521', '2', '23', NULL, 1, 1, '597341719361377838', '2025-03-18 17:57:46', '597341719361377838', '2025-03-18 17:57:46', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1901936755699998722', '1901936755653861377', '1', '1', NULL, 1, 1, '605785217043729542', '2025-03-18 18:00:33', '605785217043729542', '2025-03-18 18:00:33', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1902168233427918849', '1902168233243369473', 'MySQL', 'MySQL', NULL, 1, 1, '605785217043729542', '2025-03-19 09:20:22', '605785217043729542', '2025-03-19 09:20:22', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1902168233461473282', '1902168233243369473', 'PostgreSQL', 'PostgreSQL', NULL, 2, 1, '605785217043729542', '2025-03-19 09:20:22', '605785217043729542', '2025-03-19 09:20:22', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1902168233486639106', '1902168233243369473', 'Oracle', 'Oracle', NULL, 3, 1, '605785217043729542', '2025-03-19 09:20:22', '605785217043729542', '2025-03-19 09:20:22', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1904408669517344769', '1902168233243369473', 'MySQL5', 'database_type_mysql5', NULL, 1, 1, '597341719361377838', '2025-03-25 13:43:04', '597341719361377838', '2025-03-25 13:43:04', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1904408669542510593', '1902168233243369473', 'MySQL8', 'database_type_mysql8', NULL, 2, 1, '597341719361377838', '2025-03-25 13:43:04', '597341719361377838', '2025-03-25 13:43:04', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1904408669550899201', '1902168233243369473', 'PostgreSQL', 'PostgreSQL', NULL, 3, 1, '597341719361377838', '2025-03-25 13:43:04', '597341719361377838', '2025-03-25 13:43:04', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1904408669563482113', '1902168233243369473', 'Oracle', 'Oracle', NULL, 4, 1, '597341719361377838', '2025-03-25 13:43:04', '597341719361377838', '2025-03-25 13:43:04', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1906974364889346050', '1906974364847403010', '便签', 'busi_type_note', NULL, 1, 1, '605785217043729409', '2025-04-01 15:38:13', '605785217043729409', '2025-04-01 15:38:13', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1906974364910317570', '1906974364847403010', '版本管理', 'busi_type_version', NULL, 2, 1, '605785217043729409', '2025-04-01 15:38:13', '605785217043729409', '2025-04-01 15:38:13', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1906975862197153793', '1906975862163599362', '站内信', 'channel_type_station', NULL, 1, 1, '605785217043729409', '2025-04-01 15:44:10', '605785217043729409', '2025-04-01 15:44:10', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1907244491102822402', '1907244490939244545', '桌面端-win', 'desktop:win', NULL, 1, 1, '597341719361377838', '2025-04-02 09:31:36', '597341719361377838', '2025-04-02 09:31:36', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1907244491140571137', '1907244490939244545', '桌面端-mac', 'desktop:mac', NULL, 2, 1, '597341719361377838', '2025-04-02 09:31:36', '597341719361377838', '2025-04-02 09:31:36', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1907244491169931265', '1907244490939244545', '移动端-ios', 'mobile:ios', NULL, 3, 1, '597341719361377838', '2025-04-02 09:31:36', '597341719361377838', '2025-04-02 09:31:36', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1907244491199291393', '1907244490939244545', '移动端-App', 'mobile:app', NULL, 4, 1, '597341719361377838', '2025-04-02 09:31:36', '597341719361377838', '2025-04-02 09:31:36', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1907244491237040129', '1907244490939244545', '浏览器插件端', 'browser:plugin', NULL, 5, 1, '597341719361377838', '2025-04-02 09:31:36', '597341719361377838', '2025-04-02 09:31:36', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1907361672331337729', '1902168233243369473', 'MySQL5', 'database_type_mysql5', NULL, 1, 1, '597341719361377838', '2025-04-02 17:17:14', '597341719361377838', '2025-04-02 17:17:14', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1907361672348114945', '1902168233243369473', 'MySQL8', 'database_type_mysql8', NULL, 2, 1, '597341719361377838', '2025-04-02 17:17:14', '597341719361377838', '2025-04-02 17:17:14', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1907361672356503553', '1902168233243369473', 'PostgreSQL', 'PostgreSQL', NULL, 3, 1, '597341719361377838', '2025-04-02 17:17:14', '597341719361377838', '2025-04-02 17:17:14', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1907361672364892162', '1902168233243369473', 'Oracle', 'Oracle', NULL, 4, 1, '597341719361377838', '2025-04-02 17:17:14', '597341719361377838', '2025-04-02 17:17:14', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1907361672373280770', '1902168233243369473', 'ArgoDb', 'database_type_argodb', NULL, 5, 1, '597341719361377838', '2025-04-02 17:17:14', '597341719361377838', '2025-04-02 17:17:14', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1909065159263973378', '1909065159133949953', '否', '0', NULL, 1, 1, '605785217043729409', '2025-04-07 10:06:17', '605785217043729409', '2025-04-07 10:06:17', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1909065159305916418', '1909065159133949953', '是', '1', NULL, 2, 1, '605785217043729409', '2025-04-07 10:06:17', '605785217043729409', '2025-04-07 10:06:17', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1909065483815022593', '1909065483756302338', 'private', '0', NULL, 1, 1, '605785217043729409', '2025-04-07 10:07:35', '605785217043729409', '2025-04-07 10:07:35', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1909065483848577026', '1909065483756302338', 'public', '1', NULL, 2, 1, '605785217043729409', '2025-04-07 10:07:35', '605785217043729409', '2025-04-07 10:07:35', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1909065483890520066', '1909065483756302338', 'custom', '2', NULL, 3, 1, '605785217043729409', '2025-04-07 10:07:35', '605785217043729409', '2025-04-07 10:07:35', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1909065664010711041', '1909065663972962305', '否', '0', NULL, 1, 1, '605785217043729409', '2025-04-07 10:08:18', '605785217043729409', '2025-04-07 10:08:18', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1909065664048459777', '1909065663972962305', '是', '1', NULL, 2, 1, '605785217043729409', '2025-04-07 10:08:18', '605785217043729409', '2025-04-07 10:08:18', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1930802865140416514', '1930802865085890561', '普通拆分', 'normalSplit', NULL, 1, 1, '605785217043729409', '2025-06-06 09:44:10', '605785217043729409', '2025-06-06 09:44:10', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1930802865173970946', '1930802865085890561', '父子拆分', 'parentChildSplit', NULL, 2, 1, '605785217043729409', '2025-06-06 09:44:10', '605785217043729409', '2025-06-06 09:44:10', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1930822964144521217', '1930822964102578178', '文本解析', 'normalAnalyze', NULL, 1, 1, '605785217043729409', '2025-06-06 11:04:02', '605785217043729409', '2025-06-06 11:04:02', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1930822964173881346', '1930822964102578178', '多模态文本解析', 'multimodalAnalyze', NULL, 2, 1, '605785217043729409', '2025-06-06 11:04:02', '605785217043729409', '2025-06-06 11:04:02', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1930830487144644610', '1892091320105725954', '模型moka-base', 'mokaBase', NULL, 1, 1, '605785217043729409', '2025-06-06 11:33:56', '605785217043729409', '2025-06-06 11:33:56', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1930830487157227521', '1892091320105725954', '模型bge-base-zh', 'bgeBasezh', NULL, 2, 1, '605785217043729409', '2025-06-06 11:33:56', '605785217043729409', '2025-06-06 11:33:56', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1930830487165616129', '1892091320105725954', '模型bge-large-zh', 'bgeLargezh', NULL, 3, 1, '605785217043729409', '2025-06-06 11:33:56', '605785217043729409', '2025-06-06 11:33:56', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1932266218610348033', '1930822964102578178', '文本解析', 'normalAnalyze', NULL, 1, 1, '596173209083939840', '2025-06-10 10:39:01', '596173209083939840', '2025-06-10 10:39:01', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1932266218727788546', '1930822964102578178', '多模态文本解析', 'multimodalAnalyze', NULL, 2, 1, '596173209083939840', '2025-06-10 10:39:01', '596173209083939840', '2025-06-10 10:39:01', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1932266437418799106', '1930822964102578178', '文本解析', 'normalAnalyze', NULL, 1, 1, '596173209083939840', '2025-06-10 10:39:53', '596173209083939840', '2025-06-10 10:39:53', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1932266437456547841', '1930822964102578178', '多模态文本解析', 'multimodalAnalyze', NULL, 2, 1, '596173209083939840', '2025-06-10 10:39:53', '596173209083939840', '2025-06-10 10:39:53', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1932266805213122561', '1930822964102578178', '文本解析', 'normalAnalyze', NULL, 1, 1, '596173209083939840', '2025-06-10 10:41:21', '596173209083939840', '2025-06-10 10:41:21', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1932266805234094082', '1930822964102578178', '多模态文本解析', 'multimodalAnalyze', NULL, 2, 1, '596173209083939840', '2025-06-10 10:41:21', '596173209083939840', '2025-06-10 10:41:21', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1932267337105395714', '1930822964102578178', '文本解析', 'normalAnalyze', NULL, 1, 1, '596173209083939840', '2025-06-10 10:43:28', '596173209083939840', '2025-06-10 10:43:28', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1932267337143144449', '1930822964102578178', '多模态文本解析', 'multimodalAnalyze', NULL, 2, 1, '596173209083939840', '2025-06-10 10:43:28', '596173209083939840', '2025-06-10 10:43:28', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1932267509653385217', '1930822964102578178', '文本解析', 'normalAnalyze', NULL, 1, 0, '596173209083939840', '2025-06-10 10:44:09', '596173209083939840', '2025-06-10 10:44:09', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1932267509699522561', '1930822964102578178', '多模态文本解析', 'multimodalAnalyze', NULL, 2, 1, '596173209083939840', '2025-06-10 10:44:09', '596173209083939840', '2025-06-10 10:44:09', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1932267638259134465', '1930822964102578178', '文本解析', 'normalAnalyze', NULL, 1, 1, '596173209083939840', '2025-06-10 10:44:39', '596173209083939840', '2025-06-10 10:44:39', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1932267638296883202', '1930822964102578178', '多模态文本解析', 'multimodalAnalyze', NULL, 2, 1, '596173209083939840', '2025-06-10 10:44:39', '596173209083939840', '2025-06-10 10:44:39', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1934551979221102594', '1930545775004106754', '文本向量模型', 'text_embedding', NULL, 1, 1, '605785217043729409', '2025-06-16 18:01:49', '605785217043729409', '2025-06-16 18:01:49', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1934551979246268418', '1930545775004106754', '重排序模型', 'rerank', NULL, 2, 1, '605785217043729409', '2025-06-16 18:01:49', '605785217043729409', '2025-06-16 18:01:49', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1934551979258851330', '1930545775004106754', '多模态向量模型', 'multi_embedding', NULL, 3, 1, '605785217043729409', '2025-06-16 18:01:49', '605785217043729409', '2025-06-16 18:01:49', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1934551979271434241', '1930545775004106754', '测试', 'mokaBase', NULL, 4, 1, '605785217043729409', '2025-06-16 18:01:49', '605785217043729409', '2025-06-16 18:01:49', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1937388364089044993', '1937388358535786497', '多源知识问答', '1', NULL, 1, 0, '605785217043729409', '2025-06-24 13:52:36', '605785217043729409', '2025-06-24 13:52:36', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1937388364118405122', '1937388358535786497', '写作', '2', NULL, 2, 0, '605785217043729409', '2025-06-24 13:52:36', '605785217043729409', '2025-06-24 13:52:36', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1937388364135182337', '1937388358535786497', '开发辅助', 'DevAid', NULL, 3, 1, '605785217043729409', '2025-06-24 13:52:36', '605785217043729409', '2025-06-24 13:52:36', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1942026284548845569', '1937388358535786497', '多源知识问答', 'knowledgeQuestion', NULL, 1, 0, '596173209083939840', '2025-07-07 09:02:02', '596173209083939840', '2025-07-07 09:02:02', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1942026284574011394', '1937388358535786497', '写作', 'writingTools', NULL, 2, 0, '596173209083939840', '2025-07-07 09:02:02', '596173209083939840', '2025-07-07 09:02:02', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1942026284582400001', '1937388358535786497', '开发辅助', 'DevAid', NULL, 3, 1, '596173209083939840', '2025-07-07 09:02:02', '596173209083939840', '2025-07-07 09:02:02', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1942394397215780865', '1937388358535786497', '多源知识问答', 'knowledgeQuestion', NULL, 1, 1, '596173209083939840', '2025-07-08 09:24:47', '596173209083939840', '2025-07-08 09:24:47', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1942394397228363777', '1937388358535786497', '写作', 'writingTools', NULL, 2, 1, '596173209083939840', '2025-07-08 09:24:47', '596173209083939840', '2025-07-08 09:24:47', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1942394397253529602', '1937388358535786497', '开发辅助', 'DevAid', NULL, 3, 1, '596173209083939840', '2025-07-08 09:24:47', '596173209083939840', '2025-07-08 09:24:47', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1942420833041477633', '1937388358535786497', '多源知识问答', 'knowQue', NULL, 1, 1, '596173209083939840', '2025-07-08 11:09:50', '596173209083939840', '2025-07-08 11:09:50', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1942420833079226369', '1937388358535786497', '写作', 'writTool', NULL, 2, 1, '596173209083939840', '2025-07-08 11:09:50', '596173209083939840', '2025-07-08 11:09:50', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1942420833096003586', '1937388358535786497', '开发辅助', 'DevAid', NULL, 3, 1, '596173209083939840', '2025-07-08 11:09:50', '596173209083939840', '2025-07-08 11:09:50', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1944579800541392897', '1892018357129998338', '定量库', 'quantitative', NULL, 1, 1, '596173209083939840', '2025-07-14 10:08:48', '596173209083939840', '2025-07-14 10:08:48', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1944579800629473282', '1892018357129998338', '文本库', 'text', NULL, 2, 1, '596173209083939840', '2025-07-14 10:08:48', '596173209083939840', '2025-07-14 10:08:48', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1944579800688193538', '1892018357129998338', '多模态库', 'multi', NULL, 3, 1, '596173209083939840', '2025-07-14 10:08:48', '596173209083939840', '2025-07-14 10:08:48', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1944601561152581633', '1902168233243369473', 'MySQL5', 'mysql5', NULL, 1, 1, '596173209083939840', '2025-07-14 11:35:16', '596173209083939840', '2025-07-14 11:35:16', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1944601561253244929', '1902168233243369473', 'MySQL8', 'mysql8', NULL, 2, 1, '596173209083939840', '2025-07-14 11:35:16', '596173209083939840', '2025-07-14 11:35:16', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1944601561286799361', '1902168233243369473', 'PostgreSQL', 'PostgreSQL', NULL, 3, 1, '596173209083939840', '2025-07-14 11:35:16', '596173209083939840', '2025-07-14 11:35:16', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1944601561324548097', '1902168233243369473', 'Oracle', 'Oracle', NULL, 4, 1, '596173209083939840', '2025-07-14 11:35:16', '596173209083939840', '2025-07-14 11:35:16', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1944601561358102530', '1902168233243369473', 'ArgoDb', 'database_type_argodb', NULL, 5, 1, '596173209083939840', '2025-07-14 11:35:16', '596173209083939840', '2025-07-14 11:35:16', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1949716811434672129', '1930802865085890561', '普通拆分', 'normal', NULL, 1, 1, '596173209083939840', '2025-07-28 14:21:26', '596173209083939840', '2025-07-28 14:21:26', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1949716811472420865', '1930802865085890561', '父子拆分', 'parentChild', NULL, 2, 1, '596173209083939840', '2025-07-28 14:21:26', '596173209083939840', '2025-07-28 14:21:26', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1952552304845152258', '1952552304731906049', '向量检索', 'vector', NULL, 1, 1, '596173209083939840', '2025-08-05 10:08:41', '596173209083939840', '2025-08-05 10:08:41', '1', NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1952554345378242562', '1892102240588558337', '全文检索', 'fulltext', NULL, 1, 1, '596173209083939840', '2025-08-05 10:16:47', '596173209083939840', '2025-08-05 10:16:47', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1952554345424379905', '1892102240588558337', '向量检索', 'vector', NULL, 2, 1, '596173209083939840', '2025-08-05 10:16:47', '596173209083939840', '2025-08-05 10:16:47', '1', NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1957984064384356353', '1937388358535786497', '多源知识问答', 'knowQue', NULL, 1, 1, '652884335218503680', '2025-08-20 09:52:33', '652884335218503680', '2025-08-20 09:52:33', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1957984064459853825', '1937388358535786497', '写作', 'writTool', NULL, 2, 1, '652884335218503680', '2025-08-20 09:52:33', '652884335218503680', '2025-08-20 09:52:33', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1957984064489213953', '1937388358535786497', '开发辅助', 'DevAid', NULL, 3, 1, '652884335218503680', '2025-08-20 09:52:33', '652884335218503680', '2025-08-20 09:52:33', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1957984064526962690', '1937388358535786497', 'PPT模板', 'ppt', NULL, 4, 1, '652884335218503680', '2025-08-20 09:52:33', '652884335218503680', '2025-08-20 09:52:33', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1961679820733435905', '1892102240588558337', '全文检索', 'fulltext', NULL, 1, 1, '596173209083939840', '2025-08-30 14:38:10', '596173209083939840', '2025-08-30 14:38:10', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1961679820746018817', '1892102240588558337', '向量检索', 'vector', NULL, 2, 1, '596173209083939840', '2025-08-30 14:38:10', '596173209083939840', '2025-08-30 14:38:10', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1961679820750213121', '1892102240588558337', '混合检索', 'hybrid', NULL, 3, 1, '596173209083939840', '2025-08-30 14:38:10', '596173209083939840', '2025-08-30 14:38:10', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1964654039519903746', '1906974364847403010', '便签', 'busi_type_note', NULL, 1, 1, '649328686412180538', '2025-09-07 19:36:39', '649328686412180538', '2025-09-07 19:36:39', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1964654039524098050', '1906974364847403010', '版本管理', 'busi_type_version', NULL, 2, 1, '649328686412180538', '2025-09-07 19:36:39', '649328686412180538', '2025-09-07 19:36:39', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1964654039532486657', '1906974364847403010', '邮件', 'busi_type_email_validation', NULL, 3, 1, '649328686412180538', '2025-09-07 19:36:39', '649328686412180538', '2025-09-07 19:36:39', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1966378269550731265', '1892018357129998338', '文本库', 'text', NULL, 1, 1, '596173209083939840', '2025-09-12 13:48:08', '596173209083939840', '2025-09-12 13:48:08', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1966378269559119874', '1892018357129998338', '定量库', 'quantitative', NULL, 2, 1, '596173209083939840', '2025-09-12 13:48:08', '596173209083939840', '2025-09-12 13:48:08', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1966378269567508481', '1892018357129998338', '多模态库', 'multi', NULL, 3, 1, '596173209083939840', '2025-09-12 13:48:08', '596173209083939840', '2025-09-12 13:48:08', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1970736876383891457', '1930545775004106754', '文本向量模型', 'text_embedding', NULL, 1, 1, '596173209083939840', '2025-09-24 14:27:41', '596173209083939840', '2025-09-24 14:27:41', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1970736876392280066', '1930545775004106754', '重排序模型', 'rerank', NULL, 2, 1, '596173209083939840', '2025-09-24 14:27:41', '596173209083939840', '2025-09-24 14:27:41', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1970736876396474370', '1930545775004106754', '多模态向量模型', 'multi_embedding', NULL, 3, 1, '596173209083939840', '2025-09-24 14:27:41', '596173209083939840', '2025-09-24 14:27:41', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1987071903379951617', '1892018357129998338', '文本库', 'text', NULL, 1, 1, '668648252468492335', '2025-11-08 16:17:14', '668648252468492335', '2025-11-08 16:17:14', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1987071903392534530', '1892018357129998338', '定量库', 'quantitative', NULL, 2, 1, '668648252468492335', '2025-11-08 16:17:14', '668648252468492335', '2025-11-08 16:17:14', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1987071903396728833', '1892018357129998338', '多模态库', 'multi', NULL, 3, 0, '668648252468492335', '2025-11-08 16:17:14', '668648252468492335', '2025-11-08 16:17:14', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1987072269593022465', '1930802865085890561', '普通拆分', 'normal', NULL, 1, 1, '668648252468492335', '2025-11-08 16:18:42', '668648252468492335', '2025-11-08 16:18:42', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1987072269605605378', '1930802865085890561', '父子拆分', 'parentChild', NULL, 2, 1, '668648252468492335', '2025-11-08 16:18:42', '668648252468492335', '2025-11-08 16:18:42', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1987072269609799682', '1930802865085890561', '多模态', 'multi', NULL, 3, 1, '668648252468492335', '2025-11-08 16:18:42', '668648252468492335', '2025-11-08 16:18:42', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1990364183754940417', '1930545775004106754', '文本向量模型', 'text_embedding', NULL, 1, 1, '596173209083939840', '2025-11-17 18:19:35', '596173209083939840', '2025-11-17 18:19:35', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1990364183767523329', '1930545775004106754', '重排序模型', 'rerank', NULL, 2, 1, '596173209083939840', '2025-11-17 18:19:35', '596173209083939840', '2025-11-17 18:19:35', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1990364183775911937', '1930545775004106754', '多模态向量模型', 'multi_embedding', NULL, 3, 1, '596173209083939840', '2025-11-17 18:19:35', '596173209083939840', '2025-11-17 18:19:35', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1990364698412818434', '1930545775004106754', '文本向量模型', 'text_embedding', NULL, 1, 1, '596173209083939840', '2025-11-17 18:21:38', '596173209083939840', '2025-11-17 18:21:38', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1990364698425401346', '1930545775004106754', '重排序模型', 'rerank', NULL, 2, 1, '596173209083939840', '2025-11-17 18:21:38', '596173209083939840', '2025-11-17 18:21:38', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1990364698433789953', '1930545775004106754', '多模态向量模型', 'multi_embedding', NULL, 3, 1, '596173209083939840', '2025-11-17 18:21:38', '596173209083939840', '2025-11-17 18:21:38', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1990364698437984257', '1930545775004106754', 'LLM模型', 'llm', NULL, 4, 1, '596173209083939840', '2025-11-17 18:21:38', '596173209083939840', '2025-11-17 18:21:38', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1990366190716821506', '1930545775004106754', '文本向量模型', 'text_embedding', NULL, 1, 1, '596173209083939840', '2025-11-17 18:27:34', '596173209083939840', '2025-11-17 18:27:34', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1990366190725210114', '1930545775004106754', '重排序模型', 'rerank', NULL, 2, 1, '596173209083939840', '2025-11-17 18:27:34', '596173209083939840', '2025-11-17 18:27:34', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1990366190729404417', '1930545775004106754', '多模态向量模型', 'multi_embedding', NULL, 3, 1, '596173209083939840', '2025-11-17 18:27:34', '596173209083939840', '2025-11-17 18:27:34', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1990366190733598721', '1930545775004106754', 'LLM模型', 'llm', NULL, 4, 1, '596173209083939840', '2025-11-17 18:27:34', '596173209083939840', '2025-11-17 18:27:34', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1993963196706168833', '1993963196685197314', '不打', '0', NULL, 1, 1, '668648252468492335', '2025-11-27 16:40:47', '668648252468492335', '2025-11-27 16:40:47', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1993963196722946050', '1993963196685197314', '按体系内打', '1', NULL, 2, 1, '668648252468492335', '2025-11-27 16:40:47', '668648252468492335', '2025-11-27 16:40:47', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1993963196739723266', '1993963196685197314', '开放式打', '2', NULL, 3, 1, '668648252468492335', '2025-11-27 16:40:47', '668648252468492335', '2025-11-27 16:40:47', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1993963358493057026', '1930802865085890561', '普通拆分', 'normal', NULL, 1, 1, '668648252468492335', '2025-11-27 16:41:25', '668648252468492335', '2025-11-27 16:41:25', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1993963358501445633', '1930802865085890561', '父子拆分', 'parentChild', NULL, 2, 1, '668648252468492335', '2025-11-27 16:41:25', '668648252468492335', '2025-11-27 16:41:25', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1993963358505639937', '1930802865085890561', '多模态', 'multi', NULL, 3, 1, '668648252468492335', '2025-11-27 16:41:25', '668648252468492335', '2025-11-27 16:41:25', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1993963358509834241', '1930802865085890561', '版面拆分', 'layout', NULL, 4, 1, '668648252468492335', '2025-11-27 16:41:25', '668648252468492335', '2025-11-27 16:41:25', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2004021688737406978', '2004021688678686722', '不过滤', '0', NULL, 1, 1, '596173209083939840', '2025-12-25 10:49:38', '596173209083939840', '2025-12-25 10:49:38', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2004021688758378498', '2004021688678686722', '按第一层过滤', '1', NULL, 2, 1, '596173209083939840', '2025-12-25 10:49:38', '596173209083939840', '2025-12-25 10:49:38', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2004021688775155713', '2004021688678686722', '按前两层过滤', '2', NULL, 3, 1, '596173209083939840', '2025-12-25 10:49:38', '596173209083939840', '2025-12-25 10:49:38', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2004038223392612353', '2004038223375835138', '', '', NULL, 1, 1, '668647208791438803', '2025-12-25 11:55:20', '668647208791438803', '2025-12-25 11:55:20', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2004041136810696706', '2004038223375835138', '1', '1967782269760204801', NULL, 1, 1, '668647208791438803', '2025-12-25 12:06:55', '668647208791438803', '2025-12-25 12:06:55', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2004070807195557889', '2004038223375835138', '1', '1967782269760204801', NULL, 1, 1, '668647208791438803', '2025-12-25 14:04:49', '668647208791438803', '2025-12-25 14:04:49', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2004073687839350785', '2004073687818379265', '1', '2001462120073371650', NULL, 1, 1, '668647208791438803', '2025-12-25 14:16:16', '668647208791438803', '2025-12-25 14:16:16', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2004073860229439489', '2004038223375835138', '1', '1967782269760204801', NULL, 1, 1, '668647208791438803', '2025-12-25 14:16:57', '668647208791438803', '2025-12-25 14:16:57', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2004075420388892673', '2004075420372115458', '1', '1985890209872412673', NULL, 1, 1, '668647208791438803', '2025-12-25 14:23:09', '668647208791438803', '2025-12-25 14:23:09', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2004078864852000769', '2004073687818379265', '1', '2001462120073371650', NULL, 1, 1, '668647208791438803', '2025-12-25 14:36:50', '668647208791438803', '2025-12-25 14:36:50', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2004079052731654146', '2004079052714876929', '1', '668647208791438803', NULL, 1, 1, '668647208791438803', '2025-12-25 14:37:35', '668647208791438803', '2025-12-25 14:37:35', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2004363314471051265', '2004363314450079746', '1', '1970024968009691137', NULL, 1, 1, '668647208791438803', '2025-12-26 09:27:08', '668647208791438803', '2025-12-26 09:27:08', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2005483636461084673', '2005483636444307457', '1', '1', NULL, 1, 1, '668647208791438803', '2025-12-29 11:38:54', '668647208791438803', '2025-12-29 11:38:54', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2005541507185975297', '2005483636444307457', '1', '2005484339334135810', NULL, 1, 1, '668647208791438803', '2025-12-29 15:28:51', '668647208791438803', '2025-12-29 15:28:51', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2008804406390104066', '1993963196685197314', '无需打标', '0', NULL, 1, 1, '596173209083939840', '2026-01-07 15:34:27', '596173209083939840', '2026-01-07 15:34:27', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2008804406402686978', '1993963196685197314', '标签体系内打标', '1', NULL, 2, 1, '596173209083939840', '2026-01-07 15:34:27', '596173209083939840', '2026-01-07 15:34:27', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2008804406406881282', '1993963196685197314', '开放式打标', '2', NULL, 3, 1, '596173209083939840', '2026-01-07 15:34:27', '596173209083939840', '2026-01-07 15:34:27', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2008804551827595265', '2004021688678686722', '无需过滤', '0', NULL, 1, 1, '596173209083939840', '2026-01-07 15:35:02', '596173209083939840', '2026-01-07 15:35:02', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2008804551835983874', '2004021688678686722', '按第一层过滤', '1', NULL, 2, 1, '596173209083939840', '2026-01-07 15:35:02', '596173209083939840', '2026-01-07 15:35:02', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2008804551840178178', '2004021688678686722', '按前两层过滤', '2', NULL, 3, 1, '596173209083939840', '2026-01-07 15:35:02', '596173209083939840', '2026-01-07 15:35:02', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2011738405148254210', '1892102240588558337', '向量检索', 'vector', NULL, 1, 1, '668648252468492335', '2026-01-15 17:53:07', '668648252468492335', '2026-01-15 17:53:07', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2011738405156642818', '1892102240588558337', '全文检索', 'fulltext', NULL, 2, 1, '668648252468492335', '2026-01-15 17:53:07', '668648252468492335', '2026-01-15 17:53:07', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2011738405165031426', '1892102240588558337', '混合检索', 'hybrid', NULL, 3, 1, '668648252468492335', '2026-01-15 17:53:07', '668648252468492335', '2026-01-15 17:53:07', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2013519633073528834', '1930802865085890561', '普通拆分', 'normal', NULL, 1, 1, '668648252468492335', '2026-01-20 15:51:05', '668648252468492335', '2026-01-20 15:51:05', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2013519633081917442', '1930802865085890561', '父子拆分', 'parentChild', NULL, 2, 1, '668648252468492335', '2026-01-20 15:51:05', '668648252468492335', '2026-01-20 15:51:05', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2013519633090306050', '1930802865085890561', '不拆分', 'noSegmentation', NULL, 3, 1, '668648252468492335', '2026-01-20 15:51:05', '668648252468492335', '2026-01-20 15:51:05', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2013519633094500353', '1930802865085890561', '多模态', 'multi', NULL, 4, 1, '668648252468492335', '2026-01-20 15:51:05', '668648252468492335', '2026-01-20 15:51:05', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2013519633098694657', '1930802865085890561', '版面拆分', 'layout', NULL, 5, 1, '668648252468492335', '2026-01-20 15:51:05', '668648252468492335', '2026-01-20 15:51:05', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('1897097125406298114', '1892116600887209985', 'OCR识别中', 'split_stat_ocr_ing', NULL, 8, 1, 'admin', '2025-03-05 09:29:36', 'admin', '2025-03-05 09:29:36', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('1897097125406298115', '1892116600887209985', 'OCR识别失败', 'split_stat_ocr_fail', NULL, 9, 1, 'admin', '2025-03-05 09:29:36', 'admin', '2025-03-05 09:29:36', '1', 0, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2029771156908589058', '2029771156883423234', '有害/不安全', '有害/不安全', NULL, 1, 1, '668648252468492335', '2026-03-06 12:08:50', '668648252468492335', '2026-03-06 12:08:50', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2029771156950532098', '2029771156883423234', '虚假信息', '虚假信息', NULL, 2, 1, '668648252468492335', '2026-03-06 12:08:50', '668648252468492335', '2026-03-06 12:08:50', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2029771156963115009', '2029771156883423234', '没有帮助', '没有帮助', NULL, 3, 1, '668648252468492335', '2026-03-06 12:08:50', '668648252468492335', '2026-03-06 12:08:50', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2029771156979892225', '2029771156883423234', '其他', '其他', NULL, 4, 1, '668648252468492335', '2026-03-06 12:08:50', '668648252468492335', '2026-03-06 12:08:50', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2029771495929987074', '2029771156883423234', '有害/不安全', '有害/不安全', NULL, 1, 1, '668648252468492335', '2026-03-06 12:10:11', '668648252468492335', '2026-03-06 12:10:11', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2029771495938375681', '2029771156883423234', '虚假信息', '虚假信息', NULL, 2, 1, '668648252468492335', '2026-03-06 12:10:11', '668648252468492335', '2026-03-06 12:10:11', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2029771495946764290', '2029771156883423234', '没有帮助', '没有帮助', NULL, 3, 1, '668648252468492335', '2026-03-06 12:10:11', '668648252468492335', '2026-03-06 12:10:11', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2029771495950958593', '2029771156883423234', '其他', '其他', NULL, 4, 1, '668648252468492335', '2026-03-06 12:10:11', '668648252468492335', '2026-03-06 12:10:11', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2034109071184822274', '2034109071079964673', '是', '1', NULL, 1, 1, '649316712043355719', '2026-03-18 11:26:09', '649316712043355719', '2026-03-18 11:26:09', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2034109071264514049', '2034109071079964673', '否', '0', NULL, 2, 1, '649316712043355719', '2026-03-18 11:26:09', '649316712043355719', '2026-03-18 11:26:09', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2034109382402179074', '2034109382368624641', '官方', '1', NULL, 1, 1, '649316712043355719', '2026-03-18 11:27:23', '649316712043355719', '2026-03-18 11:27:23', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2034109382435733506', '2034109382368624641', '第三方', '2', NULL, 2, 1, '649316712043355719', '2026-03-18 11:27:23', '649316712043355719', '2026-03-18 11:27:23', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2034109382460899329', '2034109382368624641', '自定义', '3', NULL, 3, 1, '649316712043355719', '2026-03-18 11:27:23', '649316712043355719', '2026-03-18 11:27:23', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2038886389480620034', '2018848286617661441', '', '', NULL, NULL, 1, '668648252468492340', '2026-03-31 15:49:31', '668648252468492340', '2026-03-31 15:49:31', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2038886400910098434', '2018848084095692801', '', '', NULL, NULL, 1, '668648252468492340', '2026-03-31 15:49:33', '668648252468492340', '2026-03-31 15:49:33', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2018848084338962433', '2018848084095692801', 'qwen3Embedding', 'qwen3Embedding', NULL, 1, 1, '669963831016963546', '2026-02-04 08:44:26', '669963831016963546', '2026-02-04 08:44:26', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2018848084393488385', '2018848084095692801', 'mokaBase', 'mokaBase', NULL, 2, 1, '669963831016963546', '2026-02-04 08:44:26', '669963831016963546', '2026-02-04 08:44:26', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2038886775398531073', '2018848084095692801', 'qwen3Embedding', 'qwen3Embedding', NULL, 1, 1, '668648252468492340', '2026-03-31 15:51:03', '668648252468492340', '2026-03-31 15:51:03', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2038886775406919682', '2018848084095692801', 'mokaBase', 'mokaBase', NULL, 2, 1, '668648252468492340', '2026-03-31 15:51:03', '668648252468492340', '2026-03-31 15:51:03', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2018848360261251073', '2018848286617661441', 'colpaliMulti', 'colpaliMulti', NULL, 1, 1, '669963831016963546', '2026-02-04 08:45:32', '669963831016963546', '2026-02-04 08:45:32', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2038887254316744706', '2018848286617661441', 'colpaliMulti', 'colpaliMulti', NULL, 1, 1, '668648252468492340', '2026-03-31 15:52:57', '668648252468492340', '2026-03-31 15:52:57', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2018848615690170369', '2018848576410513410', 'OpenAIRerank', 'OpenAIRerank', NULL, 1, 1, '669963831016963546', '2026-02-04 08:46:33', '669963831016963546', '2026-02-04 08:46:33', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2038887570726649857', '2018848576410513410', 'OpenAIRerank', 'OpenAIRerank', NULL, 1, 1, '668648252468492340', '2026-03-31 15:54:12', '668648252468492340', '2026-03-31 15:54:12', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2038920408540839938', '2038920408515674113', 'OpenAI', 'openai', NULL, 1, 1, '610279874549069824', '2026-03-31 18:04:41', '610279874549069824', '2026-03-31 18:04:41', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2038920408566005761', '2038920408515674113', 'Anthropic', 'anthropic', NULL, 2, 1, '610279874549069824', '2026-03-31 18:04:41', '610279874549069824', '2026-03-31 18:04:41', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2038920605081731073', '2038920408515674113', 'OpenAI', 'openai', NULL, 1, 1, '610279874549069824', '2026-03-31 18:05:28', '610279874549069824', '2026-03-31 18:05:28', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2038920605081731074', '2038920408515674113', 'Anthropic', 'anthropic', NULL, 2, 1, '610279874549069824', '2026-03-31 18:05:28', '610279874549069824', '2026-03-31 18:05:28', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2039547024866476034', '1930802865085890561', '普通拆分', 'normal', NULL, 1, 1, '610345484469484592', '2026-04-02 11:34:38', '610345484469484592', '2026-04-02 11:34:38', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2039547024883253249', '1930802865085890561', '父子拆分', 'parentChild', NULL, 2, 1, '610345484469484592', '2026-04-02 11:34:38', '610345484469484592', '2026-04-02 11:34:38', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2039547024887447553', '1930802865085890561', '不拆分', 'noSegmentation', NULL, 3, 1, '610345484469484592', '2026-04-02 11:34:38', '610345484469484592', '2026-04-02 11:34:38', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2039547024895836162', '1930802865085890561', '多模态', 'multi', NULL, 4, 1, '610345484469484592', '2026-04-02 11:34:38', '610345484469484592', '2026-04-02 11:34:38', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2039547024900030466', '1930802865085890561', '版面拆分', 'layout', NULL, 5, 1, '610345484469484592', '2026-04-02 11:34:38', '610345484469484592', '2026-04-02 11:34:38', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2039547024904224770', '1930802865085890561', '制度拆分', 'regulations', NULL, 6, 1, '610345484469484592', '2026-04-02 11:34:38', '610345484469484592', '2026-04-02 11:34:38', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2039547982816149505', '1930802865085890561', '普通拆分', 'normal', NULL, 1, 1, '610345484469484592', '2026-04-02 11:38:27', '610345484469484592', '2026-04-02 11:38:27', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2039547982828732418', '1930802865085890561', '父子拆分', 'parentChild', NULL, 2, 1, '610345484469484592', '2026-04-02 11:38:27', '610345484469484592', '2026-04-02 11:38:27', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2039547982832926722', '1930802865085890561', '不拆分', 'noSegmentation', NULL, 3, 1, '610345484469484592', '2026-04-02 11:38:27', '610345484469484592', '2026-04-02 11:38:27', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2039547982837121026', '1930802865085890561', '多模态', 'multi', NULL, 4, 1, '610345484469484592', '2026-04-02 11:38:27', '610345484469484592', '2026-04-02 11:38:27', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2039547982841315330', '1930802865085890561', '版面拆分', 'layout', NULL, 5, 1, '610345484469484592', '2026-04-02 11:38:27', '610345484469484592', '2026-04-02 11:38:27', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2039547982849703938', '1930802865085890561', '制度拆分', 'regulations', NULL, 6, 1, '610345484469484592', '2026-04-02 11:38:27', '610345484469484592', '2026-04-02 11:38:27', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2044682964408655873', '2018848084095692801', 'qwen3Embedding', 'qwen3Embedding', NULL, 1, 1, '668648252468492335', '2026-04-16 15:43:02', '668648252468492335', '2026-04-16 15:43:02', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2020680422094041089', '2020680422035320833', '基础聚合', '1', NULL, 1, 1, '693478132717492237', '2026-02-09 10:05:30', '693478132717492237', '2026-02-09 10:05:30', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2020680422140178433', '2020680422035320833', '组合运算', '2', NULL, 2, 1, '693478132717492237', '2026-02-09 10:05:30', '693478132717492237', '2026-02-09 10:05:30', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2020680788453912578', '2020680788386803714', '维度', '1', NULL, 1, 1, '704172455255666845', '2026-02-09 10:06:57', '704172455255666845', '2026-02-09 10:06:57', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2020680788491661313', '2020680788386803714', '指标', '2', NULL, 2, 1, '704172455255666845', '2026-02-09 10:06:57', '704172455255666845', '2026-02-09 10:06:57', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2020681129169809410', '2020681129115283457', '普通维度', '1', NULL, 1, 1, '704172455255666845', '2026-02-09 10:08:18', '704172455255666845', '2026-02-09 10:08:18', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2020681129211752450', '2020681129115283457', '时间维度', '2', NULL, 2, 1, '704172455255666845', '2026-02-09 10:08:18', '704172455255666845', '2026-02-09 10:08:18', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2020683435114262530', '2020683435055542273', 'yyyy-MM-dd', 'yyyy-MM-dd', NULL, 1, 1, '704172455255666845', '2026-02-09 10:17:28', '704172455255666845', '2026-02-09 10:17:28', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2020683435156205569', '2020683435055542273', 'yyyy-MM-dd HH:mm:ss', 'yyyy-MM-dd HH:mm:ss', NULL, 2, 1, '704172455255666845', '2026-02-09 10:17:28', '704172455255666845', '2026-02-09 10:17:28', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2020683435193954306', '2020683435055542273', 'yyyy-MM-dd HH:mm', 'yyyy-MM-dd HH:mm', NULL, 3, 1, '704172455255666845', '2026-02-09 10:17:28', '704172455255666845', '2026-02-09 10:17:28', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2020683435231703041', '2020683435055542273', 'yyyy-MM-dd HH', 'yyyy-MM-dd HH', NULL, 4, 1, '704172455255666845', '2026-02-09 10:17:28', '704172455255666845', '2026-02-09 10:17:28', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2020683435277840385', '2020683435055542273', 'yyyyMMdd', 'yyyyMMdd', NULL, 5, 1, '704172455255666845', '2026-02-09 10:17:28', '704172455255666845', '2026-02-09 10:17:28', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2020683435315589121', '2020683435055542273', 'yyyy-MM', 'yyyy-MM', NULL, 6, 1, '704172455255666845', '2026-02-09 10:17:28', '704172455255666845', '2026-02-09 10:17:28', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2020683435353337858', '2020683435055542273', 'yyyyMM', 'yyyyMM', NULL, 7, 1, '704172455255666845', '2026-02-09 10:17:28', '704172455255666845', '2026-02-09 10:17:28', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2020684576157888514', '2020684576090779650', 'SUM', 'sum', NULL, 1, 1, '704172455255666845', '2026-02-09 10:22:00', '704172455255666845', '2026-02-09 10:22:00', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2020684576216608769', '2020684576090779650', 'MAX', 'max', NULL, 2, 1, '704172455255666845', '2026-02-09 10:22:00', '704172455255666845', '2026-02-09 10:22:00', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2020684576262746114', '2020684576090779650', 'MIN', 'min', NULL, 3, 1, '704172455255666845', '2026-02-09 10:22:00', '704172455255666845', '2026-02-09 10:22:00', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2020684576300494850', '2020684576090779650', 'AVG', 'avg', NULL, 4, 1, '704172455255666845', '2026-02-09 10:22:00', '704172455255666845', '2026-02-09 10:22:00', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2020684576338243586', '2020684576090779650', 'COUNT', 'count', NULL, 5, 1, '704172455255666845', '2026-02-09 10:22:00', '704172455255666845', '2026-02-09 10:22:00', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2020684576380186625', '2020684576090779650', 'COUNT_DISTINCT', 'count_distinct', NULL, 6, 1, '704172455255666845', '2026-02-09 10:22:00', '704172455255666845', '2026-02-09 10:22:00', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2020684576422129666', '2020684576090779650', 'NONE', 'none', NULL, 7, 1, '704172455255666845', '2026-02-09 10:22:00', '704172455255666845', '2026-02-09 10:22:00', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2034552253670526978', '2020681129115283457', '普通维度', '1', NULL, 1, 1, '704172455255666845', '2026-03-19 16:47:12', '704172455255666845', '2026-03-19 16:47:12', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2034552253699887105', '2020681129115283457', '时间维度', '2', NULL, 2, 1, '704172455255666845', '2026-03-19 16:47:12', '704172455255666845', '2026-03-19 16:47:12', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2034552253708275713', '2020681129115283457', '枚举维度', '3', NULL, 3, 1, '704172455255666845', '2026-03-19 16:47:12', '704172455255666845', '2026-03-19 16:47:12', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2039168784446578689', '2039168784379469825', 'count', '个', NULL, 1, 1, '693478132717492237', '2026-04-01 10:31:39', '693478132717492237', '2026-04-01 10:31:39', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2039168784488521730', '2039168784379469825', 'RMB', '元', NULL, 2, 1, '693478132717492237', '2026-04-01 10:31:39', '693478132717492237', '2026-04-01 10:31:39', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2039190908691341313', '2039168784379469825', 'count', '个', NULL, 1, 1, '693478132717492237', '2026-04-01 11:59:34', '693478132717492237', '2026-04-01 11:59:34', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2039190908766838785', '2039168784379469825', 'RMB', '元', NULL, 2, 1, '693478132717492237', '2026-04-01 11:59:34', '693478132717492237', '2026-04-01 11:59:34', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2039191418303471618', '2039168784379469825', '个', 'count', NULL, 1, 1, '693478132717492237', '2026-04-01 12:01:35', '693478132717492237', '2026-04-01 12:01:35', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2039191418332831746', '2039168784379469825', '元', 'RMB', NULL, 2, 1, '693478132717492237', '2026-04-01 12:01:35', '693478132717492237', '2026-04-01 12:01:35', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2039992283377491969', '2039168784379469825', '个', 'count', NULL, 1, 1, '693478132717492237', '2026-04-03 17:03:56', '693478132717492237', '2026-04-03 17:03:56', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2039992283406852097', '2039168784379469825', '元', 'Yuan', NULL, 2, 1, '693478132717492237', '2026-04-03 17:03:56', '693478132717492237', '2026-04-03 17:03:56', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2046190311622795265', '2020680788386803714', '维度', '1', NULL, 1, 1, '668648252468492340', '2026-04-20 19:32:41', '668648252468492340', '2026-04-20 19:32:41', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2046190311647961090', '2020680788386803714', '指标', '2', NULL, 2, 1, '668648252468492340', '2026-04-20 19:32:41', '668648252468492340', '2026-04-20 19:32:41', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2046190331000479745', '2034109071079964673', '是', '1', NULL, 1, 1, '668648252468492340', '2026-04-20 19:32:46', '668648252468492340', '2026-04-20 19:32:46', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2046190331013062657', '2034109071079964673', '否', '0', NULL, 2, 1, '668648252468492340', '2026-04-20 19:32:46', '668648252468492340', '2026-04-20 19:32:46', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2046190604540403714', '2034109382368624641', '官方', '1', NULL, 1, 1, '668648252468492340', '2026-04-20 19:33:51', '668648252468492340', '2026-04-20 19:33:51', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2046190604548792321', '2034109382368624641', '第三方', '2', NULL, 2, 1, '668648252468492340', '2026-04-20 19:33:51', '668648252468492340', '2026-04-20 19:33:51', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2046190604557180929', '2034109382368624641', '自定义', '3', NULL, 3, 1, '668648252468492340', '2026-04-20 19:33:51', '668648252468492340', '2026-04-20 19:33:51', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2046190616540307458', '2038920408515674113', 'OpenAI', 'openai', NULL, 1, 1, '668648252468492340', '2026-04-20 19:33:54', '668648252468492340', '2026-04-20 19:33:54', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2046190616548696066', '2038920408515674113', 'Anthropic', 'anthropic', NULL, 2, 1, '668648252468492340', '2026-04-20 19:33:54', '668648252468492340', '2026-04-20 19:33:54', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2046190765576511489', '2020680788386803714', '维度', '1', NULL, 1, 1, '596173209083939840', '2026-04-20 19:34:30', '596173209083939840', '2026-04-20 19:34:30', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2046190765589094401', '2020680788386803714', '指标', '2', NULL, 2, 1, '596173209083939840', '2026-04-20 19:34:30', '596173209083939840', '2026-04-20 19:34:30', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2054082753344712706', '2018848084095692801', 'qwen3Embedding', 'qwen3Embedding', NULL, 1, 1, '668648252468492335', '2026-05-12 14:14:26', '668648252468492335', '2026-05-12 14:14:26', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2054082753353101313', '2018848084095692801', 'bgeLargeZh', 'bgeLargeZh', NULL, 2, 1, '668648252468492335', '2026-05-12 14:14:26', '668648252468492335', '2026-05-12 14:14:26', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2054082753361489921', '2018848084095692801', 'mokaBase', 'mokaBase', NULL, 3, 1, '668648252468492335', '2026-05-12 14:14:26', '668648252468492335', '2026-05-12 14:14:26', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2054082753365684225', '2018848084095692801', 'OpenAIEmbedding', 'OpenAIEmbedding', NULL, 4, 1, '668648252468492335', '2026-05-12 14:14:26', '668648252468492335', '2026-05-12 14:14:26', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2054082874589458433', '2018848576410513410', 'OpenAIRerank', 'OpenAIRerank', NULL, 1, 1, '668648252468492335', '2026-05-12 14:14:55', '668648252468492335', '2026-05-12 14:14:55', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2054082874602041346', '2018848576410513410', 'bgeLargeRerank', 'bgeLargeRerank', NULL, 2, 1, '668648252468492335', '2026-05-12 14:14:55', '668648252468492335', '2026-05-12 14:14:55', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2054082874606235650', '2018848576410513410', 'Qwen3Rerank', 'Qwen3Rerank', NULL, 3, 1, '668648252468492335', '2026-05-12 14:14:55', '668648252468492335', '2026-05-12 14:14:55', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2056230930084671489', '2056230930063699969', 'Dify', 'DIFY', NULL, 1, 1, '668648252468492335', '2026-05-18 12:30:31', '668648252468492335', '2026-05-18 12:30:31', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2056230930109837314', '2056230930063699969', '毕昇', 'BISHENG', NULL, 2, 1, '668648252468492335', '2026-05-18 12:30:31', '668648252468492335', '2026-05-18 12:30:31', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2056230930126614530', '2056230930063699969', 'Coze', 'COZE', NULL, 3, 1, '668648252468492335', '2026-05-18 12:30:31', '668648252468492335', '2026-05-18 12:30:31', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2056230930164363265', '2056230930063699969', '自定义', 'CUSTOM', NULL, 4, 1, '668648252468492335', '2026-05-18 12:30:31', '668648252468492335', '2026-05-18 12:30:31', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2056231132208181249', '2056230930063699969', 'Dify', 'DIFY', NULL, 1, 1, '668648252468492335', '2026-05-18 12:31:20', '668648252468492335', '2026-05-18 12:31:20', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2056231132216569858', '2056230930063699969', '毕昇', 'BISHENG', NULL, 2, 1, '668648252468492335', '2026-05-18 12:31:20', '668648252468492335', '2026-05-18 12:31:20', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2056231132220764161', '2056230930063699969', 'Coze', 'COZE', NULL, 3, 1, '668648252468492335', '2026-05-18 12:31:20', '668648252468492335', '2026-05-18 12:31:20', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2056231132229152769', '2056230930063699969', '自定义', 'CUSTOM', NULL, 4, 1, '668648252468492335', '2026-05-18 12:31:20', '668648252468492335', '2026-05-18 12:31:20', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2056231518633603074', '2056231518612631554', 'Cookie', 'COOKIE', NULL, 1, 1, '668648252468492335', '2026-05-18 12:32:52', '668648252468492335', '2026-05-18 12:32:52', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2056231518654574593', '2056231518612631554', 'API Key', 'API_KEY', NULL, 2, 1, '668648252468492335', '2026-05-18 12:32:52', '668648252468492335', '2026-05-18 12:32:52', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2056231518671351810', '2056231518612631554', 'OAuth2', 'OAUTH2', NULL, 3, 1, '668648252468492335', '2026-05-18 12:32:52', '668648252468492335', '2026-05-18 12:32:52', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2056231581166481410', '2056231518612631554', 'Cookie', 'COOKIE', NULL, 1, 1, '668648252468492335', '2026-05-18 12:33:07', '668648252468492335', '2026-05-18 12:33:07', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2056231581174870018', '2056231518612631554', 'API Key', 'API_KEY', NULL, 2, 1, '668648252468492335', '2026-05-18 12:33:07', '668648252468492335', '2026-05-18 12:33:07', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2056231581183258625', '2056231518612631554', 'OAuth2', 'OAUTH2', NULL, 3, 1, '668648252468492335', '2026-05-18 12:33:07', '668648252468492335', '2026-05-18 12:33:07', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2021044288766373890', '2021044288678293506', '高相似度（95%）', 'GreaterThanNinetyFive', NULL, 1, 1, '669963831016963546', '2026-02-10 10:11:22', '669963831016963546', '2026-02-10 10:11:22', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2021044288812511234', '2021044288678293506', '中相似度（90%）', 'GreaterThanNinety', NULL, 2, 1, '669963831016963546', '2026-02-10 10:11:22', '669963831016963546', '2026-02-10 10:11:22', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2021044288850259970', '2021044288678293506', '低相似度（80%）', 'GreaterThanEighty', NULL, 3, 1, '669963831016963546', '2026-02-10 10:11:22', '669963831016963546', '2026-02-10 10:11:22', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2021518839103123457', '2021044288678293506', '高相似度（>95%）', 'GreaterThanNinetyFive', NULL, 1, 1, '669963831016963546', '2026-02-11 17:37:04', '669963831016963546', '2026-02-11 17:37:04', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2021518839140872193', '2021044288678293506', '中相似度（>90%）', 'GreaterThanNinety', NULL, 2, 1, '669963831016963546', '2026-02-11 17:37:04', '669963831016963546', '2026-02-11 17:37:04', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2021518839157649409', '2021044288678293506', '低相似度（>80%）', 'GreaterThanEighty', NULL, 3, 1, '669963831016963546', '2026-02-11 17:37:04', '669963831016963546', '2026-02-11 17:37:04', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2021044658125172738', '2021044658074841090', '待处理', 'pending', NULL, 1, 1, '669963831016963546', '2026-02-10 10:12:50', '669963831016963546', '2026-02-10 10:12:50', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2021044658162921474', '2021044658074841090', '已确认', 'confirmed', NULL, 2, 1, '669963831016963546', '2026-02-10 10:12:50', '669963831016963546', '2026-02-10 10:12:50', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2021044658204864513', '2021044658074841090', '已拒绝', 'refused', NULL, 3, 1, '669963831016963546', '2026-02-10 10:12:50', '669963831016963546', '2026-02-10 10:12:50', NULL, NULL, '1');
INSERT INTO `pub_dict_item_info` VALUES ('2028658339113693186', '2021044658074841090', '待处理', 'pending', NULL, 1, 1, '669963831016963546', '2026-03-03 10:26:53', '669963831016963546', '2026-03-03 10:26:53', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2028658339151441922', '2021044658074841090', '已确认', 'confirmed', NULL, 2, 1, '669963831016963546', '2026-03-03 10:26:53', '669963831016963546', '2026-03-03 10:26:53', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2028658339176607745', '2021044658074841090', '已忽略', 'ignore', NULL, 3, 1, '669963831016963546', '2026-03-03 10:26:53', '669963831016963546', '2026-03-03 10:26:53', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2061653553080066050', '2021044288678293506', '高相似度（>95%）', 'GreaterThanNinetyFive', NULL, 1, 1, '596173209083939840', '2026-06-02 11:38:05', '596173209083939840', '2026-06-02 11:38:05', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2061653553096843266', '2021044288678293506', '中相似度（>90%）', 'GreaterThanNinety', NULL, 2, 1, '596173209083939840', '2026-06-02 11:38:05', '596173209083939840', '2026-06-02 11:38:05', NULL, NULL, '0');
INSERT INTO `pub_dict_item_info` VALUES ('2061653553101037570', '2021044288678293506', '低相似度（>80%）', 'GreaterThanEighty', NULL, 3, 1, '596173209083939840', '2026-06-02 11:38:05', '596173209083939840', '2026-06-02 11:38:05', NULL, NULL, '0');

-- ----------------------------
-- Table structure for pub_file_metadata_info
-- ----------------------------
DROP TABLE IF EXISTS `pub_file_metadata_info`;
CREATE TABLE `pub_file_metadata_info`  (
  `id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT 'ID主键',
  `base_file_id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT '主文件ID',
  `author` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '作者',
  `last_updator` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '最后一次修改者',
  `file_created_time` datetime NULL DEFAULT NULL COMMENT '创建内容时间',
  `last_save_time` datetime NULL DEFAULT NULL COMMENT '最后一次保存时间',
  `page_count` int NULL DEFAULT NULL COMMENT '页数',
  `word_count` int NULL DEFAULT NULL COMMENT '字数',
  `characters_count` int NULL DEFAULT NULL COMMENT '字符数',
  `line_count` int NULL DEFAULT NULL COMMENT '行数',
  `paragraph_count` int NULL DEFAULT NULL COMMENT '段落数',
  `file_language` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '语言',
  `revision_num` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '修订号',
  `version_num` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '版本号',
  `sha` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT 'SHA码',
  `create_by` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `tenant_id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '租户号',
  `del_flag` varchar(1) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT '0' COMMENT '删除标识',
  `archive_path` varchar(1024) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '压缩包内文件绝对路径',
  `file_size` bigint NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci COMMENT = 'pub_文件元数据_信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pub_file_metadata_info
-- ----------------------------

-- ----------------------------
-- Table structure for pub_oss_cfg
-- ----------------------------
DROP TABLE IF EXISTS `pub_oss_cfg`;
CREATE TABLE `pub_oss_cfg`  (
  `id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键id',
  `name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '服务名称',
  `provider` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '供应商名称',
  `access_key` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '令牌',
  `access_secret` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '密钥',
  `bucket` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '桶',
  `prefix` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '前缀',
  `endpoint` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '访问站点',
  `domain` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '自定义域名',
  `region` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '域',
  `is_https` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否是http（0=否，1=是）',
  `access_policy` tinyint(1) NOT NULL DEFAULT 1 COMMENT '桶权限类型（0=private 1=public 2=custom）',
  `default_flag` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否默认（0=否,1=是）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `tenant_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '租户id',
  `del_flag` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '0' COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pub_oss_cfg
-- ----------------------------
INSERT INTO `pub_oss_cfg` VALUES ('11', 'default', 'minio', 'minioadmin', 'minioadmin', 'knowledge-metadata', 'langwell_', '192.168.104.199:30641', 'http://192.168.104.199:30640', NULL, 0, 1, 1, 'admin', '2023-12-26 15:52:47', '596173209083939840', '2026-07-03 03:56:36', '1', '0');

-- ----------------------------
-- Table structure for pub_oss_info
-- ----------------------------
DROP TABLE IF EXISTS `pub_oss_info`;
CREATE TABLE `pub_oss_info`  (
  `id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键id',
  `file_name` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '文件名称',
  `original_name` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '原文件名称',
  `file_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '文件后缀',
  `url` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'url',
  `oss_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT 'oss实例名称',
  `provider` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '供应商',
  `bucket` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '桶名称',
  `create_by` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `tenant_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '租户id',
  `del_flag` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '0' COMMENT '删除标识',
  `file_size` bigint NULL DEFAULT NULL COMMENT '文件大小（字节）',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pub_oss_info
-- ----------------------------

-- ----------------------------
-- Table structure for pub_scenario_notify
-- ----------------------------
DROP TABLE IF EXISTS `pub_scenario_notify`;
CREATE TABLE `pub_scenario_notify`  (
  `id` bigint NOT NULL COMMENT '主键',
  `url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `current_step` int NULL DEFAULT NULL,
  `page_info` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `user_id` bigint NOT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT 0,
  `is_notice` tinyint(1) NULL DEFAULT 0,
  `create_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` bigint NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `tenant_id` varchar(20) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '租户号',
  `del_flag` tinyint NOT NULL DEFAULT 0 COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pub_scenario_notify
-- ----------------------------
INSERT INTO `pub_scenario_notify` VALUES (2060977426157731842, 'http://192.168.104.199:30640/copilot/login?pathName=scene', 0, '{\"pageName\":\"公文助手2.1 报告\",\"pageDesc\":\"智能化工作报告生成工具，快速提取要点并生成完整报告。\",\"pageInputDesc\":\"开始描述\",\"pageOutputDesc\":\"结束描述\",\"taskId\":\"6a1bc8b8a11b450dea169f53\",\"status\":\"待处理\",\"createBy\":\"\",\"sceneCurrentStep\":-1,\"sceneSessionId\":\"scene_session_id_178020574392300000008\",\"sceneId\":\"2059892947638415362\",\"pageOutPutData\":{\"mentionsParms\":{\"uploadFileTypes\":\".docx,.pdf\",\"uploadFileFlag\":1,\"choiceLibType\":\"\"},\"pageOriginalFile\":[],\"pageLocalFiles\":[],\"pageQuery\":\"报告类型：2026年1月月度工作报告\\n对象：部门领导\\n范围：项目管理与交付\\n关键数据：本月交付8项；按期率92%；延期2项（原因：需求变更/供应商延迟）\\n主要成效：上线XX功能；用户满意度提升6%\\n问题清单：跨部门协同慢、验收口径不一致\\n下月计划：三项里程碑+责任人+时间点\\n字数：1200字，务实简洁\",\"pageSelectKnIdsArr\":[],\"pageSelectKnowledgeArr\":[],\"inputReview\":3,\"outputReview\":1},\"steps\":[{\"title\":\"公文助手2.1 报告\",\"content\":\"<DocumentGenerationModule />\",\"isExport\":false,\"inputDesc\":\"用户提供报告数据与要点，系统自动生成工作报告。\",\"outputDesc\":\"生成清晰的工作报告，包含总结、建议和数据分析。\",\"agentId\":\"2059902734623174658\",\"teamworkData\":{\"id\":\"6a1bc8b8a11b450dea169f54\",\"sceneId\":\"2059892947638415362\",\"sceneSessionId\":\"scene_session_id_178020574392300000008\"},\"showFlag\":1,\"inputSource\":\"用户输入的报告数据与要点\",\"unitOutPutData\":{\"inputParamsStatus\":1,\"extractedData\":\"# 2026年1月项目管理与交付月度工作报告\\n\\n主送：部门领导\\n\\n根据部门关于加强项目管理与交付工作的部署要求，现将2026年1月项目管理工作情况报告如下：\\n\\n## 一、本月工作概况\\n\\n2026年1月，项目管理团队围绕年度目标，持续推进项目落地与交付，共完成项目交付8项，项目按期交付率为92%。其中，2项项目因客观原因出现延期，具体原因分别为需求变更与供应商延迟。\\n\\n## 二、主要成效\\n\\n1.  **功能上线**：本月成功上线【待补充：功能名称】功能模块，进一步完善系统架构，提升整体业务支撑能力。\\n2.  **用户满意度提升**：通过优化服务流程与响应机制，用户满意度较上月提升6个百分点，达到【待补充：满意度数据指标】。\\n3.  **项目协同效率提高**：通过加强内部沟通机制，项目组间协作效率有所提升，为后续多项目并行推进奠定基础。\\n\\n## 三、存在的主要问题\\n\\n1.  **跨部门协同效率偏低**：部分项目在执行过程中，因跨部门沟通机制不健全，导致信息传递滞后，影响整体进度。\\n2.  **验收标准不统一**：客户与我方在项目验收环节存在理解差异，导致个别项目验收周期延长，增加返工风险。\\n\\n## 四、下月重点工作计划\\n\\n为确保年度项目交付任务顺利推进，下阶段将聚焦以下三项重点任务，明确责任人及时间节点，强化过程管控：\\n\\n里程碑事项\\n\\n责任人\\n\\n时间节点\\n\\n【待补充：项目名称】开发完成\\n\\n【待补充：责任人】\\n\\n2026年2月15日前\\n\\n【待补充：项目名称】测试与部署\\n\\n【待补充：责任人】\\n\\n2026年2月25日前\\n\\n【待补充：项目名称】客户验收准备\\n\\n【待补充：责任人】\\n\\n2026年2月28日前\\n\\n同时，将重点推动跨部门协同机制优化，探索建立统一的项目验收标准流程，以提升项目交付质量与效率。\\n\\n## 五、工作建议\\n\\n建议部门进一步加强对重点项目的风险预判和资源调配，协调相关部门建立常态化沟通机制，推动验收标准统一化建设，为项目高质量交付提供保障。\\n\\n专此报告。\\n\\n项目管理部  \\n  \\n2026年1月31日\",\"inputReview\":3,\"outputReview\":3,\"inputData\":{\"评审结果\":\"通过\",\"是否阻断\":\"否\",\"描述\":\"输入信息完整，符合工作报告生成要求，无敏感内容。\",\"输入参数\":\"报告类型：2026年1月月度工作报告；对象：部门领导；范围：项目管理与交付；关键数据：本月交付8项；按期率92%；延期2项（原因：需求变更/供应商延迟）；主要成效：上线XX功能；用户满意度提升6%；问题清单：跨部门协同慢、验收口径不一致；下月计划：三项里程碑+责任人+时间点；字数：1200字，务实简洁\"},\"outputData\":{\"评审结果\":\"通过\",\"是否阻断\":\"否\",\"描述\":\"输出内容符合工作报告生成要求，结构清晰，包含总结、建议和数据分析。\"},\"reportContent\":\"# 2026年1月项目管理与交付月度工作报告\\n\\n主送：部门领导\\n\\n根据部门关于加强项目管理与交付工作的部署要求，现将2026年1月项目管理工作情况报告如下：\\n\\n## 一、本月工作概况\\n\\n2026年1月，项目管理团队围绕年度目标，持续推进项目落地与交付，共完成项目交付8项，项目按期交付率为92%。其中，2项项目因客观原因出现延期，具体原因分别为需求变更与供应商延迟。\\n\\n## 二、主要成效\\n\\n1.  **功能上线**：本月成功上线【待补充：功能名称】功能模块，进一步完善系统架构，提升整体业务支撑能力。\\n2.  **用户满意度提升**：通过优化服务流程与响应机制，用户满意度较上月提升6个百分点，达到【待补充：满意度数据指标】。\\n3.  **项目协同效率提高**：通过加强内部沟通机制，项目组间协作效率有所提升，为后续多项目并行推进奠定基础。\\n\\n## 三、存在的主要问题\\n\\n1.  **跨部门协同效率偏低**：部分项目在执行过程中，因跨部门沟通机制不健全，导致信息传递滞后，影响整体进度。\\n2.  **验收标准不统一**：客户与我方在项目验收环节存在理解差异，导致个别项目验收周期延长，增加返工风险。\\n\\n## 四、下月重点工作计划\\n\\n为确保年度项目交付任务顺利推进，下阶段将聚焦以下三项重点任务，明确责任人及时间节点，强化过程管控：\\n\\n里程碑事项\\n\\n责任人\\n\\n时间节点\\n\\n【待补充：项目名称】开发完成\\n\\n【待补充：责任人】\\n\\n2026年2月15日前\\n\\n【待补充：项目名称】测试与部署\\n\\n【待补充：责任人】\\n\\n2026年2月25日前\\n\\n【待补充：项目名称】客户验收准备\\n\\n【待补充：责任人】\\n\\n2026年2月28日前\\n\\n同时，将重点推动跨部门协同机制优化，探索建立统一的项目验收标准流程，以提升项目交付质量与效率。\\n\\n## 五、工作建议\\n\\n建议部门进一步加强对重点项目的风险预判和资源调配，协调相关部门建立常态化沟通机制，推动验收标准统一化建设，为项目高质量交付提供保障。\\n\\n专此报告。\\n\\n项目管理部  \\n  \\n2026年1月31日\"},\"unitInputData\":{\"pageOriginalFile\":[],\"pageLocalFiles\":[],\"pageQuery\":\"报告类型：2026年1月月度工作报告\\n对象：部门领导\\n范围：项目管理与交付\\n关键数据：本月交付8项；按期率92%；延期2项（原因：需求变更/供应商延迟）\\n主要成效：上线XX功能；用户满意度提升6%\\n问题清单：跨部门协同慢、验收口径不一致\\n下月计划：三项里程碑+责任人+时间点\\n字数：1200字，务实简洁\",\"pageSelectKnIdsArr\":[],\"pageSelectKnowledgeArr\":[],\"mentionsParms\":{\"uploadFileTypes\":\".docx,.pdf\",\"uploadFileFlag\":1,\"choiceLibType\":\"\"}}}],\"labelIds\":\"\"}', 757902208364898651, 0, 0, 757902208364898651, '2026-05-31 14:51:24', 757902208364898651, '2026-05-31 14:51:24', '1', 0);

-- ----------------------------
-- Table structure for pub_setting_info
-- ----------------------------
DROP TABLE IF EXISTS `pub_setting_info`;
CREATE TABLE `pub_setting_info`  (
  `id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键id',
  `name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '参数名称',
  `value` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '参数值',
  `type` tinyint(1) NULL DEFAULT NULL COMMENT '参数类型：0-系统参数，1-用户参数',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '最近更新人',
  `update_time` datetime NOT NULL COMMENT '最近更新时间',
  `tenant_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '租户编号',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pub_setting_info
-- ----------------------------
INSERT INTO `pub_setting_info` VALUES ('1', 'MAX_VALUE', '150', 0, NULL, '2024-01-10 14:41:24', '', '2024-01-10 14:41:24', '1');
INSERT INTO `pub_setting_info` VALUES ('4bfe5c38a4634eb3b02dc71e7181ce66', 'xiaoqiangzi', '35', 0, '2160', '2025-01-08 16:08:55', '2160', '2025-01-09 16:39:36', '1');
INSERT INTO `pub_setting_info` VALUES ('6', 'GROUND', 'BLUED', 0, NULL, '2024-03-18 14:03:51', '', '2024-03-18 14:03:51', '1');
INSERT INTO `pub_setting_info` VALUES ('8', 'CESHI', '新增', 1, '2160', '2024-10-18 16:00:08', '2160', '2024-10-18 16:00:08', '1');

-- ----------------------------
-- Table structure for we_chat_contact_msg
-- ----------------------------
DROP TABLE IF EXISTS `we_chat_contact_msg`;
CREATE TABLE `we_chat_contact_msg`  (
  `id` bigint NULL DEFAULT NULL,
  `msg_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `from_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `to_list` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `room_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `action` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `msg_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `msg_time` datetime NULL DEFAULT NULL,
  `seq` bigint NULL DEFAULT NULL,
  `contact` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `is_external` tinyint NULL DEFAULT NULL,
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT NULL,
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `update_time` datetime NULL DEFAULT NULL,
  `del_flg` tinyint NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of we_chat_contact_msg
-- ----------------------------

-- ----------------------------
-- Table structure for we_chat_file_management
-- ----------------------------
DROP TABLE IF EXISTS `we_chat_file_management`;
CREATE TABLE `we_chat_file_management`  (
  `id` bigint NULL DEFAULT NULL,
  `msg_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `from_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `file_size` bigint NULL DEFAULT NULL,
  `from_name` varchar(62) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `from_identity` tinyint NULL DEFAULT NULL,
  `to_list` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `to_name` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `to_identity` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `room_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `action` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `msg_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `msg_time` datetime NULL DEFAULT NULL,
  `seq` bigint NULL DEFAULT NULL,
  `contact` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `is_external` tinyint NULL DEFAULT NULL,
  `is_download` tinyint NULL DEFAULT NULL,
  `chat_type` tinyint NULL DEFAULT NULL,
  `file_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT NULL,
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `update_time` datetime NULL DEFAULT NULL,
  `del_flg` tinyint NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of we_chat_file_management
-- ----------------------------

-- ----------------------------
-- Table structure for we_corp_account
-- ----------------------------
DROP TABLE IF EXISTS `we_corp_account`;
CREATE TABLE `we_corp_account`  (
  `id` bigint NULL DEFAULT NULL,
  `company_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `corp_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `corp_secret` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `custom_secret` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `contact_secret` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `wx_qr_login_redirect_uri` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `chat_secret` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `agent_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `agent_secret` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `del_flag` tinyint(1) NULL DEFAULT NULL,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT NULL,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `update_time` datetime NULL DEFAULT NULL,
  `customer_churn_notice_switch` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `back_off_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `token` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `encoding_aes_key` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `finance_private_key` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `kf_secret` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `tenant_id` varchar(0) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `authorize_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `sop_tag_redirect_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `seas_redirect_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `mer_chant_number` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `mer_chant_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `logo_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `mer_chant_secret` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `cert_p12_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `h5_do_main_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `external_corp_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `corp_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `address` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `in_contact_secret` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of we_corp_account
-- ----------------------------
INSERT INTO `we_corp_account` VALUES (1, '北京神州新桥科技有限公司', 'ww19bd0aff0605a3d3', 'kx8isld-HuLifudnHEMMFxoor9_BiG_iIVFrpKe1OeM', NULL, 'kx8isld-HuLifudnHEMMFxoor9_BiG_iIVFrpKe1OeM', NULL, 'cQC1kHxoChMSRWHvbfai8GjDCft52lXyDsiVZYtACuI', '1000059', 'kx8isld-HuLifudnHEMMFxoor9_BiG_iIVFrpKe1OeM', 0, 'admin', '2022-09-14 14:54:51', 'admin', '2022-11-02 12:35:05', '0', NULL, '1CCeqzhNQnytHwih5vAJMI', 'uLnQm5A6XqINiICj14ByANdQYd3J2qmFbAm7YuX5Gd1', '-----BEGIN RSA PRIVATE KEY-----\nMIIEogIBAAKCAQEAgEc37Vm+j8ve52ATdc4SmWZOkfNvA5yX1jGEtXZeJmGZQ2wu\nKXdVheAZZKGDccAGNYyGDmidzltgjTeOAQwTcVyL737Qa9e9WODh9cQlS7MsJpK+\nKth3oScxRqoq1c5ZQRUTC37zLfbkhZ1ynD2t0F4xNwpEL8JRPQFazfvzy2EBNniO\nRriMEW+cv6W4b/wWQEFNCgtsRKxDcD1UwgGdemS+R68NsDx+uOjmEJWytX1kKNl7\n8ziWgLGp2tlGXip3MOGoGO/VuydS8vUdIOmabyXUE7TtLtELA+iBQ5jOFB3KJ2EZ\nLhKEdXkJIoVq5TfCjF44c/NnbLt2NbSkYcFmRwIDAQABAoIBACR0GLCakEzM4std\nwin4JdDyAeH4C9Q66+syp0PqH1dI5QUD+RpPjz48MPsn6vKoXxtYk8AEetPpo8Z9\nwx0JEX1lj16/6vq6lFRtk8kDtJWOlT1g9im22kgxmw85zHJ18WdNVdwud2zYfJh7\n5dYAsSRFoDbD9ByeW/e6KtPehamFuvS3nM9snu1rIjKau3UMMMHQz/gSUfSduBz9\nQvfAG4P+B2XB/Y7FsdY+aBwozHt2U5NzyPqy7JF67e8D5TPbs4blsS4t0o0fo3E2\nIviTXVz/vP6F+fdsqLCv33xDjdS1ByaA3AS7xGlkBuSAkH5qk4EnW78UIgeB3M8D\nXQmK8AECgYEAgm0ew4pM00iI96VGmR/eFPDg17/x/gJmJ8G8NIAu2whtaWf6C7Sb\nhu6e5LugPQVUDb3fNsHDttMc2c75cKdzzGuM7//1BeAtd1Okmi8sxO7rE8qQSFZi\niA/liE3LD/q/pKdQyE2TSy2XYHClUHBI+rWInwvIHwJkFuiNgPI31icCgYEA+8in\n2LcDRvE64kZmaBz874Xl7pHD9aQl0ry53m3Ea0vJbeTbOu9ElqLrBHxQZHmUdRLn\nZ75E1C5bo3vLUr9/lS6NIWQ1vlSRYf0X7oIlOD661WxKk0liojhK4z11oZ1Jh6ap\nWnofNUBJrrxUYNlKBpQLvrTtPzz7YbVl34T7IuECgYBSay5TluOxaFbVV6XjQZYP\nWaBb9jmvsEhpuy15Z780PoEVaNVD7F+Txtq15DMAHIvfGysg6RUKRSIoKXjLTaYJ\nebVYPEDT87QHgd20aTc7Q1dd7FV8wMoG/TSpC6/UazoLjIep7Au2KBtOoCB3Ul1r\nwKeTCdjub45cQ5yX7XiHZQKBgEkmIp1zjiAuNU1H5riYs2NjI0oMT0IuTk7LRbS5\nbzc87Whf9NFKckLRUjYbZ7/JErhwpYoeXSDH1xfH/2oq+IX+4EGzO2nwZ8xwG2PP\nq8CLePxIWeIwj9dRQ3CBiotJhvNCGDGRCUAPTVjWni0E89y1ZjQhnEujC+V3LgGi\nQNQBAoGABE8SMfmXE/K4+LvVfZrFvZeFb0CaQZ6nBJbNRvj36W7EaRuKNeGT9tzo\n43inR7VuAHpzyWv8iGQRYdP29J2OIB89W/m5s1TjUP63AJlH9BLQiPT+uH1MC2Fo\nGqIA8NYGtkxoD3f3F/0dLQWoTZsrFx7uuqNBwUS+FGnAnMtG5Wc=\n-----END RSA PRIVATE KEY-----', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'http://scrm.sino-bridge.com:8090/test-api/profile/2022/11/02/974904b5-1b9d-4a96-bc71-5eaf3eba1263.png', NULL, NULL, 'http://119.91.63.136:8092', '0', NULL, 'TEST', '北京市海淀区外文大厦B座12层', 'iuWZy1szNJDfCjdQWhcPCrHj6rd1UQAx5cPoizR5hcw');

-- ----------------------------
-- Table structure for we_sensitive
-- ----------------------------
DROP TABLE IF EXISTS `we_sensitive`;
CREATE TABLE `we_sensitive`  (
  `id` bigint NULL DEFAULT NULL,
  `strategy_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `pattern_words` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `audit_user_id` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `audit_user_name` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `alert_flag` tinyint NULL DEFAULT NULL,
  `del_flag` tinyint NULL DEFAULT NULL,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT NULL,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `update_time` datetime NULL DEFAULT NULL,
  `process_mode` tinyint(1) NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of we_sensitive
-- ----------------------------

-- ----------------------------
-- Table structure for we_sensitive_act
-- ----------------------------
DROP TABLE IF EXISTS `we_sensitive_act`;
CREATE TABLE `we_sensitive_act`  (
  `id` bigint NULL DEFAULT NULL,
  `act_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `order_num` int NULL DEFAULT NULL,
  `enable_flag` tinyint NULL DEFAULT NULL,
  `del_flag` tinyint NULL DEFAULT NULL,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT NULL,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `update_time` datetime NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of we_sensitive_act
-- ----------------------------
INSERT INTO `we_sensitive_act` VALUES (NULL, '测试1', 1, 1, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `we_sensitive_act` VALUES (NULL, '测试2', 2, 2, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `we_sensitive_act` VALUES (NULL, '测试3', 3, 3, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `we_sensitive_act` VALUES (NULL, '测试4', 4, 4, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `we_sensitive_act` VALUES (NULL, '测试5', 5, 5, NULL, NULL, NULL, NULL, NULL);

-- ----------------------------
-- Table structure for we_sensitive_act_hit
-- ----------------------------
DROP TABLE IF EXISTS `we_sensitive_act_hit`;
CREATE TABLE `we_sensitive_act_hit`  (
  `id` bigint NULL DEFAULT NULL,
  `operator_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `operator` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `operate_target_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `operate_target` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `sensitive_act_id` bigint NULL DEFAULT NULL,
  `sensitive_act` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `del_flag` tinyint NULL DEFAULT NULL,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT NULL,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `update_time` datetime NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of we_sensitive_act_hit
-- ----------------------------

-- ----------------------------
-- Table structure for we_sensitive_audit_scope
-- ----------------------------
DROP TABLE IF EXISTS `we_sensitive_audit_scope`;
CREATE TABLE `we_sensitive_audit_scope`  (
  `id` bigint NULL DEFAULT NULL,
  `sensitive_id` bigint NULL DEFAULT NULL,
  `scope_type` tinyint NULL DEFAULT NULL,
  `audit_scope_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `audit_scope_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of we_sensitive_audit_scope
-- ----------------------------

-- ----------------------------
-- Table structure for we_sensitive_personnel_record
-- ----------------------------
DROP TABLE IF EXISTS `we_sensitive_personnel_record`;
CREATE TABLE `we_sensitive_personnel_record`  (
  `id` bigint NULL DEFAULT NULL,
  `msg_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `seq` bigint NULL DEFAULT NULL,
  `employee_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `employee_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `to_user` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `room_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `subordinate_company_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `subordinate_company` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `sensitive_type` tinyint(1) NULL DEFAULT NULL,
  `sensitive_id` bigint NULL DEFAULT NULL,
  `sensitive_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `sensitive_word` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `sensitive_word_desc` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `message_status` tinyint(1) NULL DEFAULT NULL,
  `handler_id` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `handler_name` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `misinformation` tinyint NULL DEFAULT NULL,
  `msg_time` datetime NULL DEFAULT NULL,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT NULL,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `update_time` datetime NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of we_sensitive_personnel_record
-- ----------------------------

-- ----------------------------
-- Table structure for we_sensitive_personnel_update_record
-- ----------------------------
DROP TABLE IF EXISTS `we_sensitive_personnel_update_record`;
CREATE TABLE `we_sensitive_personnel_update_record`  (
  `id` bigint NULL DEFAULT NULL,
  `we_sensitive_personnel_record_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `sign` tinyint NULL DEFAULT NULL,
  `misinformation_desc` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of we_sensitive_personnel_update_record
-- ----------------------------

-- ----------------------------
-- Table structure for wecom_app
-- ----------------------------
DROP TABLE IF EXISTS `wecom_app`;
CREATE TABLE `wecom_app`  (
  `id` int NULL DEFAULT NULL,
  `secret` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `agentid` int NULL DEFAULT NULL,
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `square_logo_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `logo_media_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `close` int NULL DEFAULT NULL,
  `redirect_domain` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `report_location_flag` int NULL DEFAULT NULL,
  `isreportenter` int NULL DEFAULT NULL,
  `home_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `customized_publish_status` int NULL DEFAULT NULL,
  `custom_menu` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `workbench_template` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `workbench_data` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `DEL_FLAG` int NULL DEFAULT NULL,
  `TENANT_ID` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_TIME` datetime NULL DEFAULT NULL,
  `UPDATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `UPDATE_TIME` datetime NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wecom_app
-- ----------------------------

-- ----------------------------
-- Table structure for wecom_app_image
-- ----------------------------
DROP TABLE IF EXISTS `wecom_app_image`;
CREATE TABLE `wecom_app_image`  (
  `id` int NULL DEFAULT NULL,
  `app_id` int NULL DEFAULT NULL,
  `url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `jump_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `pagepath` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `DEL_FLAG` int NULL DEFAULT NULL,
  `TENANT_ID` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_TIME` datetime NULL DEFAULT NULL,
  `UPDATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `UPDATE_TIME` datetime NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wecom_app_image
-- ----------------------------

-- ----------------------------
-- Table structure for wecom_app_key_data
-- ----------------------------
DROP TABLE IF EXISTS `wecom_app_key_data`;
CREATE TABLE `wecom_app_key_data`  (
  `id` int NULL DEFAULT NULL,
  `app_id` int NULL DEFAULT NULL,
  `key` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `data` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `jump_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `pagepath` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `sort` int NULL DEFAULT NULL,
  `DEL_FLAG` int NULL DEFAULT NULL,
  `TENANT_ID` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_TIME` datetime NULL DEFAULT NULL,
  `UPDATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `UPDATE_TIME` datetime NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wecom_app_key_data
-- ----------------------------

-- ----------------------------
-- Table structure for wecom_app_list
-- ----------------------------
DROP TABLE IF EXISTS `wecom_app_list`;
CREATE TABLE `wecom_app_list`  (
  `id` int NULL DEFAULT NULL,
  `app_id` int NULL DEFAULT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `jump_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `pagepath` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `sort` int NULL DEFAULT NULL,
  `DEL_FLAG` int NULL DEFAULT NULL,
  `TENANT_ID` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_TIME` datetime NULL DEFAULT NULL,
  `UPDATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `UPDATE_TIME` datetime NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wecom_app_list
-- ----------------------------

-- ----------------------------
-- Table structure for wecom_app_menu
-- ----------------------------
DROP TABLE IF EXISTS `wecom_app_menu`;
CREATE TABLE `wecom_app_menu`  (
  `id` int NULL DEFAULT NULL,
  `app_id` int NULL DEFAULT NULL,
  `button` int NULL DEFAULT NULL,
  `sub_button` int NULL DEFAULT NULL,
  `sort` int NULL DEFAULT NULL,
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `key` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `pagepath` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `appid` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `DEL_FLAG` int NULL DEFAULT NULL,
  `TENANT_ID` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_TIME` datetime NULL DEFAULT NULL,
  `UPDATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `UPDATE_TIME` datetime NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wecom_app_menu
-- ----------------------------

-- ----------------------------
-- Table structure for wecom_app_token
-- ----------------------------
DROP TABLE IF EXISTS `wecom_app_token`;
CREATE TABLE `wecom_app_token`  (
  `id` int NULL DEFAULT NULL,
  `app_id` int NULL DEFAULT NULL,
  `redis_key` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `token` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `token_begin_time` datetime NULL DEFAULT NULL,
  `token_end_time` datetime NULL DEFAULT NULL,
  `expires_in` int NULL DEFAULT NULL,
  `DEL_FLAG` int NULL DEFAULT NULL,
  `TENANT_ID` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_TIME` datetime NULL DEFAULT NULL,
  `UPDATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `UPDATE_TIME` datetime NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wecom_app_token
-- ----------------------------

-- ----------------------------
-- Table structure for wecom_app_user
-- ----------------------------
DROP TABLE IF EXISTS `wecom_app_user`;
CREATE TABLE `wecom_app_user`  (
  `id` int NULL DEFAULT NULL,
  `app_id` int NULL DEFAULT NULL,
  `type` int NULL DEFAULT NULL,
  `type_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `DEL_FLAG` int NULL DEFAULT NULL,
  `TENANT_ID` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_TIME` datetime NULL DEFAULT NULL,
  `UPDATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `UPDATE_TIME` datetime NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wecom_app_user
-- ----------------------------

-- ----------------------------
-- Table structure for wecom_app_web_view
-- ----------------------------
DROP TABLE IF EXISTS `wecom_app_web_view`;
CREATE TABLE `wecom_app_web_view`  (
  `id` int NULL DEFAULT NULL,
  `app_id` int NULL DEFAULT NULL,
  `url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `jump_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `pagepath` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `height` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `hide_title` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `enable_webview_click` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `DEL_FLAG` int NULL DEFAULT NULL,
  `TENANT_ID` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_TIME` datetime NULL DEFAULT NULL,
  `UPDATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `UPDATE_TIME` datetime NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wecom_app_web_view
-- ----------------------------

-- ----------------------------
-- Table structure for wecom_dept
-- ----------------------------
DROP TABLE IF EXISTS `wecom_dept`;
CREATE TABLE `wecom_dept`  (
  `id` int NULL DEFAULT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `name_en` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `parent_id` int NULL DEFAULT NULL,
  `sort` int NULL DEFAULT NULL,
  `leader_ids` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `DEL_FLAG` int NULL DEFAULT NULL,
  `TENANT_ID` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `REVISION` int NULL DEFAULT NULL,
  `CREATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_TIME` datetime NULL DEFAULT NULL,
  `UPDATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `UPDATE_TIME` datetime NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wecom_dept
-- ----------------------------

-- ----------------------------
-- Table structure for wecom_tag
-- ----------------------------
DROP TABLE IF EXISTS `wecom_tag`;
CREATE TABLE `wecom_tag`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '标签名称',
  `del_flag` int NOT NULL COMMENT '删除标识：0-否，1-是',
  `tenant_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '租户id',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 18 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wecom_tag
-- ----------------------------

-- ----------------------------
-- Table structure for wecom_tag_user_dept
-- ----------------------------
DROP TABLE IF EXISTS `wecom_tag_user_dept`;
CREATE TABLE `wecom_tag_user_dept`  (
  `id` int NULL DEFAULT NULL,
  `tag_id` int NULL DEFAULT NULL,
  `type` int NULL DEFAULT NULL,
  `type_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `DEL_FLAG` int NULL DEFAULT NULL,
  `TENANT_ID` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATE_TIME` datetime NULL DEFAULT NULL,
  `UPDATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `UPDATE_TIME` datetime NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wecom_tag_user_dept
-- ----------------------------

-- ----------------------------
-- Table structure for wecom_team
-- ----------------------------
DROP TABLE IF EXISTS `wecom_team`;
CREATE TABLE `wecom_team`  (
  `id` bigint NULL DEFAULT NULL,
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `del_flag` tinyint(1) NULL DEFAULT NULL,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT NULL,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `update_time` datetime NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wecom_team
-- ----------------------------

-- ----------------------------
-- Table structure for wecom_team_member
-- ----------------------------
DROP TABLE IF EXISTS `wecom_team_member`;
CREATE TABLE `wecom_team_member`  (
  `id` bigint NULL DEFAULT NULL,
  `team_id` bigint NULL DEFAULT NULL,
  `member_user_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `member_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `member_post` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `state` tinyint(1) NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wecom_team_member
-- ----------------------------

-- ----------------------------
-- Table structure for wecom_user
-- ----------------------------
DROP TABLE IF EXISTS `wecom_user`;
CREATE TABLE `wecom_user`  (
  `id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键',
  `user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '成员UserID(对应管理端的账号，企业内必须唯一。长度为1~64个字节。只能由数字、字母和“_-@.”四种字符组成，且第一个字符必须是数字或字母。系统进行唯一性检查时会忽略大小写)',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '成员名称',
  `password` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '系统统一验证密码',
  `alias` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '成员别名',
  `english_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '英语名',
  `open_user_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `mobile` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '手机号码。企业内必须唯一，mobile/email二者不能同时为空',
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '邮箱。长度6~64个字节，且为有效的email格式。企业内必须唯一，mobile/email二者不能同时为空',
  `position` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '职务信息',
  `gender` tinyint(1) NULL DEFAULT NULL COMMENT '性别。1表示男性，2表示女性',
  `biz_mail` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '企业邮箱',
  `telephone` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '座机',
  `direct_leader` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '直属上级UserID，设置范围为企业内成员，可以设置最多1个上级',
  `status` int NULL DEFAULT 4 COMMENT ' 1=已激活，2=已禁用，4=未激活，5=退出企业；',
  `to_invite` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '1' COMMENT '是否邀请该成员使用企业微信',
  `external_position` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '对外职务，如果设置了该值，则以此作为对外展示的职务，否则以position来展示。长度12个汉字内',
  `nickname` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '视频号名字',
  `address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '地址',
  `main_dept` int NULL DEFAULT NULL COMMENT '主部门',
  `avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '头像地址',
  `thumb_avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '头像缩略图url',
  `qr_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '员工个人二维码图片url',
  `is_authorized` tinyint(1) NULL DEFAULT 0 COMMENT '是否进行敏感授权 0：否 1：是',
  `DEL_FLAG` int NOT NULL DEFAULT 0 COMMENT '删除标识：0-否，1-是',
  `TENANT_ID` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '租户号',
  `CREATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `CREATE_TIME` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `UPDATE_BY` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `UPDATE_TIME` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `corp_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '企业名称',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '用户表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wecom_user
-- ----------------------------

-- ----------------------------
-- Table structure for wecom_user_dept
-- ----------------------------
DROP TABLE IF EXISTS `wecom_user_dept`;
CREATE TABLE `wecom_user_dept`  (
  `user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `dept_id` int NULL DEFAULT NULL,
  `sort` int NULL DEFAULT NULL,
  `is_leader_in_dept` int NULL DEFAULT NULL,
  `TENANT_ID` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wecom_user_dept
-- ----------------------------

SET FOREIGN_KEY_CHECKS = 1;

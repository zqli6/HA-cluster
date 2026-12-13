/*
 Navicat Premium Dump SQL

 Source Server         : 192.168.104.199
 Source Server Type    : MySQL
 Source Server Version : 80407 (8.4.7)
 Source Host           : 192.168.104.199:30645
 Source Schema         : langwell_ai_db

 Target Server Type    : MySQL
 Target Server Version : 80407 (8.4.7)
 File Encoding         : 65001

 Date: 09/07/2026 17:21:37
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for agent_base_info
-- ----------------------------
DROP TABLE IF EXISTS `agent_base_info`;
CREATE TABLE `agent_base_info`  (
  `id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT 'ID主键',
  `agent_name` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT 'agent应用名称',
  `agent_desc` varchar(20000) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT 'agent应用描述',
  `app_key` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT 'agent应用授权KEY',
  `model` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '模型：chat：普通聊天；\r\nadvanced-chat：聊天编排；\r\ncompletion：文本生成；\r\nagent-chat：Agent；\r\nworkflow：工作流；',
  `icon` varchar(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '图标',
  `icon_background` varbinary(64) NULL DEFAULT NULL COMMENT '图标背景',
  `app_model_config_id` bigint NULL DEFAULT NULL COMMENT '模型配置id',
  `status` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '状态',
  `tenant_id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT '680180' COMMENT '租户号',
  `create_by` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT '0' COMMENT '删除标识',
  `dept_id` int NULL DEFAULT NULL COMMENT '部门ID',
  `agent_score` int NULL DEFAULT NULL COMMENT '消耗积分',
  `agent_type_id` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT 'agent分类',
  `is_put_away` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '是否上架',
  `tags` text CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL COMMENT '标签',
  `sort` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '排序',
  `is_web_search` varchar(1) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '是否联网',
  `dalog_box_description` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '对话框描述',
  `file_type` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '支持文件类型',
  `is_add_example` varchar(1) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '是否添加示例',
  `input_from_json` text CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL COMMENT '输入参数',
  `output_parameter` text CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL COMMENT '输出参数',
  `url` text CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL COMMENT 'url',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci COMMENT = 'agent应用基本信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of agent_base_info
-- ----------------------------

-- ----------------------------
-- Table structure for agent_default_model
-- ----------------------------
DROP TABLE IF EXISTS `agent_default_model`;
CREATE TABLE `agent_default_model`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键id',
  `tenant_id` bigint NOT NULL COMMENT '租户id',
  `provider_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '供应商名称',
  `model_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '模型名称',
  `model_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '模型类型',
  `create_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` bigint NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `del_flag` tinyint NOT NULL COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of agent_default_model
-- ----------------------------
INSERT INTO `agent_default_model` VALUES (1, 680180, 'moonshot', 'moonshot-v1-8k', 'llm', 1, '2024-04-01 07:41:51', 1, '2024-04-01 07:41:51', 0);
INSERT INTO `agent_default_model` VALUES (2, 680180, 'moonshot', 'moonshot-v1-128k', 'llm', 2160, '2024-09-05 15:52:02', 2160, '2024-09-05 15:52:02', 1);
INSERT INTO `agent_default_model` VALUES (3, 680180, 'moonshot', 'moonshot-v1-8k', 'llm', 2160, '2024-10-08 17:01:31', 2160, '2024-10-08 17:01:31', 1);
INSERT INTO `agent_default_model` VALUES (4, 680180, 'baichuan', 'baichuan3-turbo-128k', 'llm', 2160, '2024-10-08 17:01:59', 2160, '2024-10-08 17:01:59', 1);
INSERT INTO `agent_default_model` VALUES (5, 680180, 'moonshot', 'moonshot-v1-128k', 'llm', 2160, '2024-10-08 17:02:12', 2160, '2024-10-08 17:02:12', 1);
INSERT INTO `agent_default_model` VALUES (6, 680180, 'moonshot', 'moonshot-v1-128k', 'llm', 2160, '2024-10-08 17:02:18', 2160, '2024-10-08 17:02:18', 1);
INSERT INTO `agent_default_model` VALUES (7, 680180, 'baichuan', 'baichuan3-turbo-128k', 'llm', 2160, '2024-10-18 11:03:05', 2160, '2024-10-18 11:03:05', 1);
INSERT INTO `agent_default_model` VALUES (8, 680180, 'tongyi', 'qwen-max-1201', 'llm', 2160, '2024-10-18 14:25:58', 2160, '2024-10-18 14:25:58', 1);
INSERT INTO `agent_default_model` VALUES (9, 680180, 'tongyi', 'qwen-max-1201', 'llm', 2160, '2024-10-18 14:50:46', 2160, '2024-10-18 14:50:46', 1);
INSERT INTO `agent_default_model` VALUES (10, 680180, 'tongyi', 'qwen-max-1201', 'llm', 2160, '2024-10-18 14:50:54', 2160, '2024-10-18 14:50:54', 0);

-- ----------------------------
-- Table structure for agent_embedding_base_info
-- ----------------------------
DROP TABLE IF EXISTS `agent_embedding_base_info`;
CREATE TABLE `agent_embedding_base_info`  (
  `id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键id',
  `hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT 'hash',
  `enbedding` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'embedding',
  `model_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '模型名称',
  `provider_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '供应商名称',
  `create_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` bigint NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `tenant_id` bigint NOT NULL COMMENT '租户id',
  `del_flag` tinyint NOT NULL COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = 'embedding配置' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of agent_embedding_base_info
-- ----------------------------

-- ----------------------------
-- Table structure for agent_example_rel
-- ----------------------------
DROP TABLE IF EXISTS `agent_example_rel`;
CREATE TABLE `agent_example_rel`  (
  `id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT '0' COMMENT 'ID主键',
  `agent_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT 'agent_id',
  `example_question` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '示例问题',
  `file_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '文件id',
  `create_by` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `tenant_id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '租户号',
  `del_flag` varchar(1) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT '0' COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of agent_example_rel
-- ----------------------------
INSERT INTO `agent_example_rel` VALUES ('1982761475589996545', '6f4b7cf6-cb59-4101-8243-83b749163a97', '测试用例元素有哪些', '1982761467008512001', '666331826281894133', '2025-10-27 18:49:08', '666331826281894133', '2025-10-27 18:56:57', '1', '1');
INSERT INTO `agent_example_rel` VALUES ('1982763442601132034', '6f4b7cf6-cb59-4101-8243-83b749163a97', '测试用例元素有哪些', '1982761467008512001', '666331826281894133', '2025-10-27 18:56:57', '666331826281894133', '2025-10-27 19:02:46', '1', '1');
INSERT INTO `agent_example_rel` VALUES ('1982764903473020929', '6f4b7cf6-cb59-4101-8243-83b749163a97', '测试', '', '666331826281894133', '2025-10-27 19:02:46', '666331826281894133', '2025-10-27 19:04:17', '1', '1');
INSERT INTO `agent_example_rel` VALUES ('1982765284814946306', '6f4b7cf6-cb59-4101-8243-83b749163a97', '！', '', '666331826281894133', '2025-10-27 19:04:17', '666331826281894133', '2025-10-27 19:06:45', '1', '1');
INSERT INTO `agent_example_rel` VALUES ('1982765908516339713', '6f4b7cf6-cb59-4101-8243-83b749163a97', '！', '', '666331826281894133', '2025-10-27 19:06:45', '666331826281894133', '2025-10-27 19:07:07', '1', '1');
INSERT INTO `agent_example_rel` VALUES ('1982765998052147202', '6f4b7cf6-cb59-4101-8243-83b749163a97', '！', '', '666331826281894133', '2025-10-27 19:07:07', '666331826281894133', '2025-10-27 19:11:38', '1', '1');
INSERT INTO `agent_example_rel` VALUES ('1982767135421583362', '6f4b7cf6-cb59-4101-8243-83b749163a97', '！', '', '666331826281894133', '2025-10-27 19:11:38', '666331826281894133', '2025-10-27 19:12:38', '1', '1');
INSERT INTO `agent_example_rel` VALUES ('1982767388291977218', '6f4b7cf6-cb59-4101-8243-83b749163a97', '。', '', '666331826281894133', '2025-10-27 19:12:38', '666331826281894133', '2025-10-27 19:12:38', '1', '1');
INSERT INTO `agent_example_rel` VALUES ('1985176187665580033', '6f4b7cf6-cb59-4101-8243-83b749163a97', '合同付款条件是什么？', '1985176104568090625', '596173209083939840', '2025-11-03 10:44:21', '596173209083939840', '2025-11-03 10:58:23', '1', '1');
INSERT INTO `agent_example_rel` VALUES ('1985176878433894401', '34feaba6-38d3-424b-af35-c8ae28b65fb7', '请帮我把合同金额脱敏', '1985176738692329474', '596173209083939840', '2025-11-03 10:47:05', '596173209083939840', '2025-11-03 10:59:14', '1', '1');
INSERT INTO `agent_example_rel` VALUES ('1985177832940044289', '87b104e2-2801-4e70-b6bc-0b03a055d12a', '请告诉我公司请病假流程', '', '596173209083939840', '2025-11-03 10:50:53', '596173209083939840', '2025-11-03 10:53:31', '1', '1');
INSERT INTO `agent_example_rel` VALUES ('1985178496659292162', '87b104e2-2801-4e70-b6bc-0b03a055d12a', '请告诉我公司请病假流程', '', '596173209083939840', '2025-11-03 10:53:31', '596173209083939840', '2025-11-03 10:59:49', '1', '1');
INSERT INTO `agent_example_rel` VALUES ('1985179547072397314', 'bef5cec7-200b-4f2c-b0dd-a8ea45189c71', '请帮我统计知识库中与合同相关的库数量', '', '596173209083939840', '2025-11-03 10:57:42', '596173209083939840', '2025-11-03 10:58:11', '1', '1');
INSERT INTO `agent_example_rel` VALUES ('1985179671026663425', 'bef5cec7-200b-4f2c-b0dd-a8ea45189c71', '示例：请帮我统计知识库中与合同相关的库数量', '', '596173209083939840', '2025-11-03 10:58:11', '596173209083939840', '2025-11-03 10:58:11', '1', '0');
INSERT INTO `agent_example_rel` VALUES ('1985179722423664641', '6f4b7cf6-cb59-4101-8243-83b749163a97', '示例：合同付款条件是什么？', '1985176104568090625', '596173209083939840', '2025-11-03 10:58:23', '596173209083939840', '2025-11-03 10:58:23', '1', '0');
INSERT INTO `agent_example_rel` VALUES ('1985179828174651394', '12215991-9323-4b73-93d0-bdecf2a71386', '示例：帮我生成案例', '1985179779629838337', '596173209083939840', '2025-11-03 10:58:49', '596173209083939840', '2025-11-03 10:58:49', '1', '0');
INSERT INTO `agent_example_rel` VALUES ('1985179936828096514', '34feaba6-38d3-424b-af35-c8ae28b65fb7', '示例：请帮我把合同金额脱敏', '1985176738692329474', '596173209083939840', '2025-11-03 10:59:14', '596173209083939840', '2025-11-03 10:59:14', '1', '0');
INSERT INTO `agent_example_rel` VALUES ('1985180081569333249', '87b104e2-2801-4e70-b6bc-0b03a055d12a', '示例：请告诉我公司请病假流程', '', '596173209083939840', '2025-11-03 10:59:49', '596173209083939840', '2025-11-03 10:59:49', '1', '0');
INSERT INTO `agent_example_rel` VALUES ('1985180831859015681', '1a1f6289-3e06-4f0f-8d85-aa0b48f8ccf4', '示例：股票交易数据页中，2022年1月3号，开盘价最高的股票信息？', '1985180611918163970', '596173209083939840', '2025-11-03 11:02:48', '596173209083939840', '2025-11-03 11:02:48', '1', '0');
INSERT INTO `agent_example_rel` VALUES ('1985183317298708481', '5940cf82-1654-4d21-bc54-aa16d52a5e98', '示例：请帮我统计', '', '596173209083939840', '2025-11-03 11:12:40', '596173209083939840', '2025-11-03 11:12:40', '1', '0');
INSERT INTO `agent_example_rel` VALUES ('1985183675244806145', 'ce361fbc-46c6-426d-9f82-e03af29a4688', '示例：统计本地文件', '', '596173209083939840', '2025-11-03 11:14:06', '596173209083939840', '2025-11-03 11:14:06', '1', '0');
INSERT INTO `agent_example_rel` VALUES ('2000549511853670402', '114897fe-6788-4fe8-b188-06dc42554f96', '文件中的数据，在知识库里有吗？（上传文件，选择知识库）', '', '596173209083939840', '2025-12-15 20:52:27', '596173209083939840', '2025-12-15 20:53:33', '1', '1');
INSERT INTO `agent_example_rel` VALUES ('2000549511870447618', '114897fe-6788-4fe8-b188-06dc42554f96', '查一下北京今天的天气', '', '596173209083939840', '2025-12-15 20:52:27', '596173209083939840', '2025-12-15 20:53:33', '1', '1');
INSERT INTO `agent_example_rel` VALUES ('2000549511874641921', '114897fe-6788-4fe8-b188-06dc42554f96', '总结一下知识（选择一个知识）', '', '596173209083939840', '2025-12-15 20:52:27', '596173209083939840', '2025-12-15 20:53:33', '1', '1');
INSERT INTO `agent_example_rel` VALUES ('2000549511883030530', '114897fe-6788-4fe8-b188-06dc42554f96', '从知识库中，找一下公司名称，从网上查一下这个公司的信息', '', '596173209083939840', '2025-12-15 20:52:27', '596173209083939840', '2025-12-15 20:53:33', '1', '1');
INSERT INTO `agent_example_rel` VALUES ('2000549788010840066', '114897fe-6788-4fe8-b188-06dc42554f96', '文件中的数据，在知识库里有吗？（上传文件，选择知识库）', '', '596173209083939840', '2025-12-15 20:53:33', '596173209083939840', '2025-12-15 20:53:33', '1', '0');
INSERT INTO `agent_example_rel` VALUES ('2000549788023422977', '114897fe-6788-4fe8-b188-06dc42554f96', '查一下北京今天的天气', '', '596173209083939840', '2025-12-15 20:53:33', '596173209083939840', '2025-12-15 20:53:33', '1', '0');
INSERT INTO `agent_example_rel` VALUES ('2000549788031811586', '114897fe-6788-4fe8-b188-06dc42554f96', '总结一下知识（选择一个知识）', '', '596173209083939840', '2025-12-15 20:53:33', '596173209083939840', '2025-12-15 20:53:33', '1', '0');
INSERT INTO `agent_example_rel` VALUES ('2000549788036005889', '114897fe-6788-4fe8-b188-06dc42554f96', '从知识库中，找一下公司名称，从网上查一下这个公司的信息', '', '596173209083939840', '2025-12-15 20:53:33', '596173209083939840', '2025-12-15 20:53:33', '1', '0');

-- ----------------------------
-- Table structure for agent_model_config
-- ----------------------------
DROP TABLE IF EXISTS `agent_model_config`;
CREATE TABLE `agent_model_config`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键id',
  `app_id` bigint NOT NULL COMMENT '应用id',
  `provider` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '供应商·',
  `configs` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '配置',
  `opening_statement` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '开场问候语',
  `suggested_questions` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '建议问题',
  `syggested_questions_after_answer` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '回答后建议问题',
  `more_like_more` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更多此类内容',
  `model` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '模型',
  `user_input_from` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '用户输入参数',
  `pre_prompt` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '提示词模板',
  `agent_mode` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '应用模块',
  `speech_to_text` tinyint NULL DEFAULT NULL COMMENT '语音转文本：0-false，1-true',
  `sensitive_word_avoidance` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '敏感词配置',
  `prompt_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '提示词类型',
  `dataset_configs` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '数据集配置',
  `file_upload` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '文件上传配置',
  `text_to_speech` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '文本转语音',
  `create_by` bigint NULL DEFAULT NULL COMMENT '创建人id',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` bigint NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `tenant_id` bigint NOT NULL COMMENT '租户id',
  `del_flag` tinyint NOT NULL COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '应用模型配置' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of agent_model_config
-- ----------------------------

-- ----------------------------
-- Table structure for agent_provider_base_info
-- ----------------------------
DROP TABLE IF EXISTS `agent_provider_base_info`;
CREATE TABLE `agent_provider_base_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键id ',
  `provider_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '供应商名称',
  `provider_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '供应商类型',
  `encrypted_config` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '供应商配置 （模型通用配置）',
  `is_valid` tinyint NOT NULL COMMENT '是否有效：0-无效；1-有效',
  `last_used` datetime NULL DEFAULT NULL COMMENT '最后使用时间',
  `create_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` bigint NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `tenant_id` bigint NOT NULL COMMENT '租户id',
  `del_flag` tinyint NOT NULL COMMENT '删除标识',
  PRIMARY KEY (`id`, `provider_name`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1836601574914592771 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '供应商模型配置' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of agent_provider_base_info
-- ----------------------------

-- ----------------------------
-- Table structure for agent_provider_model_rel
-- ----------------------------
DROP TABLE IF EXISTS `agent_provider_model_rel`;
CREATE TABLE `agent_provider_model_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键id',
  `provider_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '供应商名称',
  `model_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '模型名称',
  `model_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '模型类型',
  `encrypted_config` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '模型配置',
  `is_valid` tinyint NOT NULL COMMENT '是否有效：0-无效；1-有效',
  `create_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` bigint NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `tenant_id` bigint NOT NULL COMMENT '租户id',
  `del_flag` tinyint NOT NULL COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 17 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '供应商-模型关联关系' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of agent_provider_model_rel
-- ----------------------------

-- ----------------------------
-- Table structure for agent_role_rela
-- ----------------------------
DROP TABLE IF EXISTS `agent_role_rela`;
CREATE TABLE `agent_role_rela`  (
  `id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT 'ID主键',
  `role_id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT '角色ID',
  `agent_id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT 'AGENT应用ID',
  `tenant_id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT '680180' COMMENT '租户号',
  `create_by` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT '0' COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci COMMENT = 'agent应用与角色关系表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of agent_role_rela
-- ----------------------------

-- ----------------------------
-- Table structure for agent_type_info
-- ----------------------------
DROP TABLE IF EXISTS `agent_type_info`;
CREATE TABLE `agent_type_info`  (
  `id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '主键ID',
  `parent_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '父级ID',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '分类名称',
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '分类描述',
  `arrange` int NULL DEFAULT NULL COMMENT '排序',
  `tenant_id` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT '680180' COMMENT '租户号',
  `create_by` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(48) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT '0' COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of agent_type_info
-- ----------------------------
INSERT INTO `agent_type_info` VALUES ('1921855697260199937', '0', '根节点', '根节点', 1, '1', '605785217043729409', '2025-05-13 11:34:35', '605785217043729409', '2025-05-13 11:34:36', '0');
INSERT INTO `agent_type_info` VALUES ('1990255797658390529', '1921855697260199937', '文件比对', '', 0, '1', '648067228748181019', '2025-11-17 11:08:54', '648067228748181019', '2025-11-17 11:08:54', '1');
INSERT INTO `agent_type_info` VALUES ('1990258910058450946', '1921855697260199937', '文件比对', '', 0, '1', '648067228748181019', '2025-11-17 11:21:16', '648067228748181019', '2025-11-17 11:21:16', '1');
INSERT INTO `agent_type_info` VALUES ('2001213516510986242', '1921855697260199937', '通用', '11', 11, '1', '596173209083939840', '2025-12-17 16:50:58', '596173209083939840', '2026-01-21 10:24:50', '0');
INSERT INTO `agent_type_info` VALUES ('2049672641885851650', '2001213516510986242', '测试一下新增agent分类', '', 0, '1', '757902208364898649', '2026-04-30 10:10:14', '757902208364898649', '2026-04-30 10:10:14', '0');

-- ----------------------------
-- Table structure for agent_workflow_base_info
-- ----------------------------
DROP TABLE IF EXISTS `agent_workflow_base_info`;
CREATE TABLE `agent_workflow_base_info`  (
  `id` bigint NOT NULL COMMENT '主键id',
  `app_id` bigint NOT NULL COMMENT '应用id',
  `type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '类型：chat-聊天；workflow-任务流',
  `version` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '版本：为draft时未发版，版本号已发版',
  `graph_view` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '阅览视图',
  `graph_run` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '执行视图',
  `features` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '配置',
  `create_by` bigint NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` bigint NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `tenant_id` bigint NULL DEFAULT NULL COMMENT '租户id',
  `del_flag` tinyint NOT NULL COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '流程配置信息\r\n' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of agent_workflow_base_info
-- ----------------------------

-- ----------------------------
-- Table structure for base_model
-- ----------------------------
DROP TABLE IF EXISTS `base_model`;
CREATE TABLE `base_model`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `model_provider_id` bigint NULL DEFAULT NULL COMMENT '模型拥有者id',
  `model` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'model',
  `model_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'model类型',
  `features` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'features',
  `fetch_from` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'fetch_from',
  `deprecated` bit(1) NULL DEFAULT NULL COMMENT 'deprecated',
  `status` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'features',
  `load_balancing_enabled` bit(1) NULL DEFAULT NULL COMMENT 'load_balancing_enabled',
  `del_flag` int NULL DEFAULT 0 COMMENT '删除标识;0未删除 1已删除',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '模型表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of base_model
-- ----------------------------

-- ----------------------------
-- Table structure for base_model_multilingual
-- ----------------------------
DROP TABLE IF EXISTS `base_model_multilingual`;
CREATE TABLE `base_model_multilingual`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `model_provider_id` bigint NULL DEFAULT NULL COMMENT '模型拥有者id',
  `zh_hans` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '中文',
  `en_us` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '英文',
  `type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '类型',
  `del_flag` int NULL DEFAULT 0 COMMENT '删除标识;0未删除 1已删除',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '模型中英文配置表表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of base_model_multilingual
-- ----------------------------

-- ----------------------------
-- Table structure for base_model_properties
-- ----------------------------
DROP TABLE IF EXISTS `base_model_properties`;
CREATE TABLE `base_model_properties`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `model_provider_id` bigint NULL DEFAULT NULL COMMENT '模型拥有者id',
  `model_id` bigint NULL DEFAULT NULL COMMENT '模型id',
  `file_upload_limit` int NULL DEFAULT NULL COMMENT 'file_upload_limit',
  `supported_file_extensions` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'supported_file_extensions',
  `context_size` int NULL DEFAULT NULL COMMENT 'context_size',
  `audio_type` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'audio_type',
  `max_workers` int NULL DEFAULT NULL COMMENT 'max_workers',
  `max_chunks` int NULL DEFAULT NULL COMMENT 'max_chunks',
  `del_flag` int NULL DEFAULT 0 COMMENT '删除标识;0未删除 1已删除',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '模型配置表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of base_model_properties
-- ----------------------------

-- ----------------------------
-- Table structure for base_model_provider
-- ----------------------------
DROP TABLE IF EXISTS `base_model_provider`;
CREATE TABLE `base_model_provider`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `tenant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'dify租户id',
  `provider` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '拥有者',
  `status` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '状态',
  `type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '类型',
  `del_flag` int NULL DEFAULT 0 COMMENT '删除标识;0未删除 1已删除',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '模型拥有者表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of base_model_provider
-- ----------------------------

-- ----------------------------
-- Table structure for base_model_voices
-- ----------------------------
DROP TABLE IF EXISTS `base_model_voices`;
CREATE TABLE `base_model_voices`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `model_provider_id` bigint NULL DEFAULT NULL COMMENT '模型拥有者id',
  `model_id` bigint NULL DEFAULT NULL COMMENT '模型id',
  `properties_id` bigint NULL DEFAULT NULL COMMENT '配置id',
  `language` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'language',
  `mode` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'mode',
  `name` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'name',
  `del_flag` int NULL DEFAULT 0 COMMENT '删除标识;0未删除 1已删除',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '模型配置音频表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of base_model_voices
-- ----------------------------

-- ----------------------------
-- Table structure for model_datasets_evaluation_benchmark
-- ----------------------------
DROP TABLE IF EXISTS `model_datasets_evaluation_benchmark`;
CREATE TABLE `model_datasets_evaluation_benchmark`  (
  `id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键ID',
  `benchmark_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '评测数据集名称',
  `benchmark_task_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '评测数据集任务名称',
  `benchmark_desc` varchar(1024) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '评测数据集描述',
  `benchmark_type` json NULL,
  `benchmark_metric` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '评测指标',
  `benchmark_provider` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '评测数据集供应商',
  `support_model_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '支持的模型类型',
  `language` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '语言',
  `scale` int NULL DEFAULT NULL COMMENT '数据集规模',
  `del_flag` int NULL DEFAULT 0 COMMENT '删除标识;0未删除 1已删除',
  `tenant_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '租户号',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '修改人',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '模型管理-数据集-评测数据集' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of model_datasets_evaluation_benchmark
-- ----------------------------

-- ----------------------------
-- Table structure for model_evaluation_benchmark_record
-- ----------------------------
DROP TABLE IF EXISTS `model_evaluation_benchmark_record`;
CREATE TABLE `model_evaluation_benchmark_record`  (
  `id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键ID',
  `benchmark_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '评测数据集名称',
  `model_system_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '模型系统名称',
  `scale` decimal(32, 6) NULL DEFAULT NULL COMMENT '评测规模',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '状态：IDLE：未发起，PENDING：等待中，PROCESSING：处理中，FAILED：失败，CANCELLED：取消，FINISHED：完成',
  `score` decimal(32, 6) NULL DEFAULT NULL COMMENT '评测分数',
  `metrics` json NULL COMMENT '详细评测指标',
  `del_flag` int NULL DEFAULT 0 COMMENT '删除标识;0未删除 1已删除',
  `tenant_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '租户号',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '修改人',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '模型管理-数据集-评测结果' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of model_evaluation_benchmark_record
-- ----------------------------

-- ----------------------------
-- Table structure for model_evaluation_performance_record
-- ----------------------------
DROP TABLE IF EXISTS `model_evaluation_performance_record`;
CREATE TABLE `model_evaluation_performance_record`  (
  `id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键ID',
  `model_system_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '模型系统名称',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '状态：IDLE：未发起，PENDING：等待中，PROCESSING：处理中，FAILED：失败，CANCELLED：取消，FINISHED：完成',
  `duration` decimal(32, 6) NULL DEFAULT NULL COMMENT '测试时长（s）',
  `concurrent_num` int NULL DEFAULT NULL COMMENT '并发量',
  `total_request_count` int NULL DEFAULT NULL COMMENT '总请求数',
  `success_request_count` int NULL DEFAULT NULL COMMENT '成功请求数',
  `failed_request_count` int NULL DEFAULT NULL COMMENT '失败请求数',
  `output_token_throughput` decimal(32, 6) NULL DEFAULT NULL COMMENT '输出 Token 吞吐量（Token/s）',
  `total_token_throughput` decimal(32, 6) NULL DEFAULT NULL COMMENT '总体 Token 吞吐量（Token/s）',
  `request_throughput` decimal(32, 6) NULL DEFAULT NULL COMMENT '请求吞吐量（req/s）',
  `avg_latency` decimal(32, 6) NULL DEFAULT NULL COMMENT '平均延迟（s）',
  `avg_time_of_the_first_token` decimal(32, 6) NULL DEFAULT NULL COMMENT '平均 TTFT（s）',
  `avg_time_per_output_token` decimal(32, 6) NULL DEFAULT NULL COMMENT '平均 TPOT（s）',
  `avg_inter_token_latency` decimal(32, 6) NULL DEFAULT NULL COMMENT '平均 ITL（s）',
  `avg_input_token_per_request` decimal(32, 6) NULL DEFAULT NULL COMMENT '平均每请求输入Token数',
  `avg_output_token_per_request` decimal(32, 6) NULL DEFAULT NULL COMMENT '平均每请求输出Token数',
  `percentile_metrics` json NULL COMMENT '百分比详情评测指标',
  `del_flag` int NULL DEFAULT 0 COMMENT '删除标识;0未删除 1已删除',
  `tenant_id` int NULL DEFAULT NULL COMMENT '租户号',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '修改人',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '模型管理-模型评测-性能测试结果' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of model_evaluation_performance_record
-- ----------------------------
INSERT INTO `model_evaluation_performance_record` VALUES ('1', 'local/Qwen3-32B', 'finished', 786.198500, 1, 10, 9, 1, 9.109800, 9.931300, 0.011700, 20.639100, 0.160700, 0.025800, 0.026200, 70.444400, 781.222200, '[{\"latency\": 12.0691, \"inputTokens\": 51, \"percentiles\": \"10%\", \"outputTokens\": 502, \"timeToFirstToken\": 0.1399, \"interTokenLatency\": 0.0169, \"timePerOutputToken\": 0.022, \"totalTokenThroughput\": 33.6018, \"outputTokenThroughput\": 31.669}, {\"latency\": 12.9415, \"inputTokens\": 57, \"percentiles\": \"25%\", \"outputTokens\": 525, \"timeToFirstToken\": 0.1476, \"interTokenLatency\": 0.02, \"timePerOutputToken\": 0.0231, \"totalTokenThroughput\": 39.5119, \"outputTokenThroughput\": 36.3842}, {\"latency\": 16.6336, \"inputTokens\": 64, \"percentiles\": \"50%\", \"outputTokens\": 670, \"timeToFirstToken\": 0.1545, \"interTokenLatency\": 0.0236, \"timePerOutputToken\": 0.0246, \"totalTokenThroughput\": 45.5705, \"outputTokenThroughput\": 40.28}, {\"latency\": 21.8815, \"inputTokens\": 79, \"percentiles\": \"66%\", \"outputTokens\": 732, \"timeToFirstToken\": 0.162, \"interTokenLatency\": 0.0262, \"timePerOutputToken\": 0.0272, \"totalTokenThroughput\": 45.8195, \"outputTokenThroughput\": 41.5939}, {\"latency\": 25.2582, \"inputTokens\": 83, \"percentiles\": \"75%\", \"outputTokens\": 919, \"timeToFirstToken\": 0.1633, \"interTokenLatency\": 0.0281, \"timePerOutputToken\": 0.0273, \"totalTokenThroughput\": 47.2123, \"outputTokenThroughput\": 42.8079}, {\"latency\": 27.5259, \"inputTokens\": 88, \"percentiles\": \"80%\", \"outputTokens\": 1246, \"timeToFirstToken\": 0.189, \"interTokenLatency\": 0.0294, \"timePerOutputToken\": 0.0297, \"totalTokenThroughput\": 47.4826, \"outputTokenThroughput\": 43.3007}, {\"latency\": 42.9441, \"inputTokens\": 97, \"percentiles\": \"90%\", \"outputTokens\": 1360, \"timeToFirstToken\": 0.1931, \"interTokenLatency\": 0.0329, \"timePerOutputToken\": 0.0315, \"totalTokenThroughput\": 51.3011, \"outputTokenThroughput\": 45.2665}, {\"latency\": 42.9441, \"inputTokens\": 97, \"percentiles\": \"95%\", \"outputTokens\": 1360, \"timeToFirstToken\": 0.1931, \"interTokenLatency\": 0.0379, \"timePerOutputToken\": 0.0315, \"totalTokenThroughput\": 51.3011, \"outputTokenThroughput\": 45.2665}, {\"latency\": 42.9441, \"inputTokens\": 97, \"percentiles\": \"98%\", \"outputTokens\": 1360, \"timeToFirstToken\": 0.1931, \"interTokenLatency\": 0.0984, \"timePerOutputToken\": 0.0315, \"totalTokenThroughput\": 51.3011, \"outputTokenThroughput\": 45.2665}, {\"latency\": 42.9441, \"inputTokens\": 97, \"percentiles\": \"99%\", \"outputTokens\": 1360, \"timeToFirstToken\": 0.1931, \"interTokenLatency\": 0.1102, \"timePerOutputToken\": 0.0315, \"totalTokenThroughput\": 51.3011, \"outputTokenThroughput\": 45.2665}]', 0, 1, 'admin', '2025-12-02 09:30:47', 'admin', '2025-12-02 09:30:47');

-- ----------------------------
-- Table structure for model_invocation_record_stats
-- ----------------------------
DROP TABLE IF EXISTS `model_invocation_record_stats`;
CREATE TABLE `model_invocation_record_stats`  (
  `id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键ID',
  `record_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '记录ID',
  `model_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '模型显示名称',
  `model_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '模型类型',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '调用状态',
  `time` bigint NULL DEFAULT NULL COMMENT '调用时间',
  `duration` bigint NULL DEFAULT NULL COMMENT '耗时（ms）',
  `time_of_the_first_token` bigint NULL DEFAULT NULL COMMENT '首token响应时间（毫秒）',
  `prompt_token_count` bigint NULL DEFAULT NULL COMMENT '输入token数',
  `prompt_char_count` bigint NULL DEFAULT NULL COMMENT '输入字符数',
  `reasoning_token_count` bigint NULL DEFAULT NULL COMMENT '推理输出token数',
  `reasoning_char_count` bigint NULL DEFAULT NULL COMMENT '推理输出字符数',
  `completion_token_count` bigint NULL DEFAULT NULL COMMENT '输出token数',
  `completion_char_count` bigint NULL DEFAULT NULL COMMENT '输出字符数',
  `tenant_id` bigint NULL DEFAULT NULL COMMENT '租户号',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '模型管理-模型调用记录统计表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of model_invocation_record_stats
-- ----------------------------

-- ----------------------------
-- Table structure for model_online_api_key
-- ----------------------------
DROP TABLE IF EXISTS `model_online_api_key`;
CREATE TABLE `model_online_api_key`  (
  `id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键ID',
  `model_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '模型ID',
  `name` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '名称',
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '描述',
  `api_key` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'api key',
  `del_flag` int NULL DEFAULT 0 COMMENT '删除标识;0未删除 1已删除',
  `tenant_id` bigint NULL DEFAULT NULL COMMENT '租户号',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '修改人',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '模型管理-在线模型接口API Key' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of model_online_api_key
-- ----------------------------
INSERT INTO `model_online_api_key` VALUES ('2039271017325486082', '2039270940141903873', 'ce', '', 'cececece', 1, 1, '596173209083939840', '2026-04-01 17:23:57', '596173209083939840', '2026-04-01 17:23:57');
INSERT INTO `model_online_api_key` VALUES ('2049422406771269633', '2049422357274288129', 'admin', '', 'Qwer@123', 1, 1, '596173209083939840', '2026-04-29 17:36:03', '596173209083939840', '2026-04-29 17:36:04');
INSERT INTO `model_online_api_key` VALUES ('2061347445851619329', '2061342366679498753', 'Qwen3.6-35B-A3B', 'Qwen3.6-35B-A3B', 'Qwen3.6-35B-A3B', 0, 1, '596173209083939840', '2026-06-01 15:21:44', '596173209083939840', '2026-06-01 15:21:44');
INSERT INTO `model_online_api_key` VALUES ('2061405987851497473', '2061405788689166337', 'poc-4.0', '', 'sk-eSlfJyItgjgsNQJDonjMkBykrTJ0JrpAMfNODoAYecXIcBDv', 0, 1, '596173209083939840', '2026-06-01 19:14:21', '596173209083939840', '2026-06-01 19:14:21');

-- ----------------------------
-- Table structure for model_online_configuration
-- ----------------------------
DROP TABLE IF EXISTS `model_online_configuration`;
CREATE TABLE `model_online_configuration`  (
  `id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键ID',
  `model_system_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '模型系统名称',
  `model_invocation_name` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '模型调用名称',
  `model_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '模型类型',
  `model_provider` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '模型供应商',
  `base_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '模型基础地址',
  `extra_attributes` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '模型额外配置参数',
  `thinking_switch_by_param` tinyint NULL DEFAULT 0 COMMENT '是否通过 API 参数控制开关思考模式',
  `del_flag` int NULL DEFAULT 0 COMMENT '删除标识;0未删除 1已删除',
  `tenant_id` bigint NULL DEFAULT NULL COMMENT '租户号',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '修改人',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  `api_provider_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '模型协议类型',
  `context_window` bigint NULL DEFAULT NULL COMMENT '上下文窗口大小（token数）',
  `max_tokens` bigint NULL DEFAULT NULL COMMENT '最大输出token数',
  `thinking_mode` tinyint NULL DEFAULT 0 COMMENT '思考模式开关：1开启，0不开启',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '模型管理-在线模型接口配置' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of model_online_configuration
-- ----------------------------
INSERT INTO `model_online_configuration` VALUES ('2039270940141903873', '测试', '测试', 'llm', '测试', 'https://test', '{\"image_supported\":false,\"audio_supported\":false,\"video_supported\":false}', 0, 1, 1, '596173209083939840', '2026-04-01 17:24:00', '596173209083939840', '2026-04-01 17:24:01', 'openai', NULL, NULL, 0);
INSERT INTO `model_online_configuration` VALUES ('2049422357274288129', 'ceshi', 'ceshi', 'llm', 'ceshi', 'http://asds.com', '{\"image_supported\":false,\"audio_supported\":true,\"video_supported\":false}', 0, 1, 1, '596173209083939840', '2026-04-29 17:36:24', '596173209083939840', '2026-04-29 17:36:24', 'openai', 1224, 1234, 0);
INSERT INTO `model_online_configuration` VALUES ('2061342366679498753', 'Qwen3.6-35B-A3B', 'Qwen3.6-35B-A3B', 'llm', 'Qwen3.6-35B-A3B', 'http://192.168.104.195:8000/v1', '{\"image_supported\":false,\"audio_supported\":false,\"video_supported\":false}', 0, 1, 1, '596173209083939840', '2026-06-26 11:59:01', '596173209083939840', '2026-06-26 03:59:02', 'openai', 65536, 65536, 0);
INSERT INTO `model_online_configuration` VALUES ('2061405788689166337', 'deepseek-v4-flash', 'deepseek-v4-flash', 'llm', 'sinocode', 'http://192.168.111.90:8016', '{\"image_supported\":false,\"audio_supported\":false,\"video_supported\":false}', 0, 1, 1, '596173209083939840', '2026-06-26 11:59:03', '596173209083939840', '2026-06-26 03:59:04', 'anthropic', 200000, 64000, 0);

-- ----------------------------
-- Table structure for notice_msg_info
-- ----------------------------
DROP TABLE IF EXISTS `notice_msg_info`;
CREATE TABLE `notice_msg_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'ID主键',
  `notice_tmpl_id` bigint NULL DEFAULT NULL COMMENT '消息模板ID',
  `busi_id` varchar(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '业务ID',
  `msg_title` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '消息标题',
  `msg_content` text CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL COMMENT '消息内容',
  `skip_path` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '跳转路径',
  `skip_para` varchar(900) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '跳转参数',
  `busi_para` varchar(900) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '业务参数',
  `msg_time` datetime NULL DEFAULT NULL COMMENT '消息生成时间',
  `sender_id` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '首次发送人ID',
  `busi_type` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '业务类型 note-便签；',
  `channel_type` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '渠道类型',
  `parameter` text CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL COMMENT '参数',
  `tenant_id` bigint NULL DEFAULT NULL COMMENT '租户号',
  `create_by` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci COMMENT = '消息信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of notice_msg_info
-- ----------------------------

-- ----------------------------
-- Table structure for notice_msg_send_rec
-- ----------------------------
DROP TABLE IF EXISTS `notice_msg_send_rec`;
CREATE TABLE `notice_msg_send_rec`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `notice_msg_id` bigint NULL DEFAULT NULL COMMENT '消息ID',
  `sender_id` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '发送人ID',
  `recipient_id` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '接收人ID',
  `send_time` datetime NULL DEFAULT NULL COMMENT '发送时间',
  `read_flag` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '已读标识：read_flag_false-未读；read_flag_true-已读',
  `read_time` datetime NULL DEFAULT NULL COMMENT '读取时间',
  `send_result` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '发送结果：send_result_fail-失败；send_result_success-成功',
  `notice_flag` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '面窗口通知标识 notice_flag_false-未通知；notice_flag_true-通知',
  `tenant_id` bigint NULL DEFAULT NULL COMMENT '租户ID',
  `create_by` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '修改人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '修改时间',
  `del_flag` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci COMMENT = '消息发送记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of notice_msg_send_rec
-- ----------------------------

-- ----------------------------
-- Table structure for notice_msg_tmpl_cfg
-- ----------------------------
DROP TABLE IF EXISTS `notice_msg_tmpl_cfg`;
CREATE TABLE `notice_msg_tmpl_cfg`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'ID主键',
  `msg_title` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '消息标题模板',
  `msg_content` text CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL COMMENT '消息内容模板',
  `skip_path` varchar(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '跳转路径模板',
  `skip_para` varchar(900) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '跳转参数(多个以，号分隔)',
  `busi_type` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '业务类型',
  `channel_type` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '渠道类型',
  `tenant_id` bigint NULL DEFAULT NULL COMMENT '租户号',
  `create_by` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` varchar(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci COMMENT = '消息模板配置表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of notice_msg_tmpl_cfg
-- ----------------------------

-- ----------------------------
-- Table structure for prompt_collection_info
-- ----------------------------
DROP TABLE IF EXISTS `prompt_collection_info`;
CREATE TABLE `prompt_collection_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键id',
  `prompt_id` bigint NOT NULL COMMENT '提示词id',
  `type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '提示词类型：prompt_type_public-公共；prompt_type_private',
  `tenant_id` bigint NULL DEFAULT NULL COMMENT '租户id',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` tinyint(1) NULL DEFAULT NULL COMMENT '删除标识：0-正常；1-删除',
  `user_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '用户id',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2007743998032031747 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of prompt_collection_info
-- ----------------------------

-- ----------------------------
-- Table structure for prompt_global
-- ----------------------------
DROP TABLE IF EXISTS `prompt_global`;
CREATE TABLE `prompt_global`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '提示词id（主键id）',
  `title` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '提示词名称',
  `type` tinyint(1) NULL DEFAULT NULL COMMENT '提示词类型：留着扩展功能',
  `app_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '提示词绑定的appid：留着扩展功能',
  `status` tinyint(1) NULL DEFAULT 0 COMMENT '状态：0-正常，1-禁用',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '内容（提示词模板）',
  `icon` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '提示词图标',
  `tenant_id` bigint NULL DEFAULT NULL COMMENT '租户id',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` tinyint(1) NOT NULL DEFAULT 0 COMMENT '删除标识：0-否，1-是',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '全局提示词表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of prompt_global
-- ----------------------------

-- ----------------------------
-- Table structure for prompt_info
-- ----------------------------
DROP TABLE IF EXISTS `prompt_info`;
CREATE TABLE `prompt_info`  (
  `id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键id',
  `title` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '提示词名称',
  `type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '提示词类型：prompt_type_public-公共；prompt_type_private-私人',
  `status` tinyint(1) NOT NULL COMMENT '状态：0-正常；1-禁用',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '内容',
  `is_release` tinyint(1) NOT NULL COMMENT '是否发布：0-否；1-是',
  `collection_count` int NULL DEFAULT 0 COMMENT '收藏数次',
  `create_by` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `user_flag` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '用户标识',
  `user_id` bigint NULL DEFAULT NULL COMMENT '用户id（私人）',
  `agent_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '应用id',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注',
  `tenant_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '租户id',
  `del_flag` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '0' COMMENT '删除标识：0-否，1-是',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of prompt_info
-- ----------------------------
INSERT INTO `prompt_info` VALUES ('2049673585658777602', '添加一个提示词', 'prompt_type_system', 0, '${content}${lang}', 0, 0, '757902208364898649', '2026-04-30 10:13:59', '757902208364898649', '2026-04-30 10:15:10', 'w', 757902208364898649, 'dfd7976e-f130-407a-8357-1ead8d48d31d', NULL, '1', '1');
INSERT INTO `prompt_info` VALUES ('2049674165772963842', '在此添加提示词', 'prompt_type_system', 0, '24357687', 0, 0, '757902208364898649', '2026-04-30 10:16:17', '757902208364898649', '2026-04-30 10:16:30', 'w', 757902208364898649, 'dfd7976e-f130-407a-8357-1ead8d48d31d', NULL, '1', '0');

-- ----------------------------
-- Table structure for prompt_info_back
-- ----------------------------
DROP TABLE IF EXISTS `prompt_info_back`;
CREATE TABLE `prompt_info_back`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键id',
  `title` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '提示词名称',
  `type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '提示词类型：prompt_type_public-公共；prompt_type_private-私人',
  `status` tinyint NOT NULL COMMENT '状态：0-正常；1-禁用',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '内容',
  `is_release` tinyint NOT NULL COMMENT '是否发布：0-否；1-是',
  `collection_count` int NULL DEFAULT 0 COMMENT '收藏数次',
  `tenant_id` bigint NULL DEFAULT 680180 COMMENT '租户id',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` tinyint(1) NOT NULL DEFAULT 0 COMMENT '删除标识：0-否，1-是',
  `user_flag` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '用户标识',
  `user_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '用户id（私人）',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '应用id',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1943191677231394818 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of prompt_info_back
-- ----------------------------

-- ----------------------------
-- Table structure for prompt_user
-- ----------------------------
DROP TABLE IF EXISTS `prompt_user`;
CREATE TABLE `prompt_user`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '提示词id（主键id）',
  `title` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '提示词名称',
  `type` tinyint(1) NULL DEFAULT NULL COMMENT '提示词类型：留着扩展功能',
  `status` tinyint(1) NULL DEFAULT 0 COMMENT '状态：0-正常，1-禁用',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '内容（提示词模板）',
  `is_release` tinyint(1) NULL DEFAULT 0 COMMENT '是否发布：0-否，1-是',
  `collection_count` int NULL DEFAULT 0 COMMENT '收藏数次',
  `tenant_id` bigint NULL DEFAULT NULL COMMENT '租户id',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` tinyint(1) NOT NULL DEFAULT 0 COMMENT '删除标识：0-否，1-是',
  `create_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '用户个人提示词表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of prompt_user
-- ----------------------------

-- ----------------------------
-- Table structure for prompt_user_collection
-- ----------------------------
DROP TABLE IF EXISTS `prompt_user_collection`;
CREATE TABLE `prompt_user_collection`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键id',
  `prompt_id` bigint NOT NULL COMMENT '提示词id',
  `type` tinyint(1) NOT NULL COMMENT '提示词类型：0-全局，1-个人',
  `tenant_id` bigint NULL DEFAULT NULL COMMENT '租户id',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` tinyint(1) NULL DEFAULT NULL COMMENT '删除标识：0-正常；1-删除',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '提示词回收藏表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of prompt_user_collection
-- ----------------------------

-- ----------------------------
-- Table structure for prompt_user_recycle_bin
-- ----------------------------
DROP TABLE IF EXISTS `prompt_user_recycle_bin`;
CREATE TABLE `prompt_user_recycle_bin`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键id',
  `prompt_id` bigint NOT NULL COMMENT '提示词id',
  `type` tinyint(1) NOT NULL COMMENT '提示词类型：0-全局，1-个人',
  `tenant_id` bigint NULL DEFAULT NULL COMMENT '租户id',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  `del_flag` tinyint(1) NOT NULL COMMENT '删除标识',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '用户提示词回收站' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of prompt_user_recycle_bin
-- ----------------------------

-- ----------------------------
-- Table structure for question_info
-- ----------------------------
DROP TABLE IF EXISTS `question_info`;
CREATE TABLE `question_info`  (
  `question` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '问题',
  `del_flag` tinyint NULL DEFAULT 0 COMMENT '删除标识：0-否，1-是',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '最近更新人',
  `update_time` datetime NOT NULL COMMENT '最近更新时间',
  `tenant_id` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '租户编号'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question_info
-- ----------------------------

-- ----------------------------
-- Table structure for question_library_info
-- ----------------------------
DROP TABLE IF EXISTS `question_library_info`;
CREATE TABLE `question_library_info`  (
  `id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键id',
  `question_title` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '题目',
  `question_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '类型（单选题、多选题）',
  `score` decimal(8, 2) NULL DEFAULT NULL COMMENT '题目分数',
  `question_md5` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT 'md5',
  `del_flag` tinyint NULL DEFAULT 0 COMMENT '删除标识：0-否，1-是',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '最近更新人',
  `update_time` datetime NOT NULL COMMENT '最近更新时间',
  `tenant_id` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '租户编号',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '题库-信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question_library_info
-- ----------------------------

-- ----------------------------
-- Table structure for question_library_option_info
-- ----------------------------
DROP TABLE IF EXISTS `question_library_option_info`;
CREATE TABLE `question_library_option_info`  (
  `id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键id',
  `question_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '题目id',
  `options` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '答案',
  `weight` decimal(8, 4) NULL DEFAULT 0.0000 COMMENT '权重',
  `option_md5` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT 'md5',
  `del_flag` tinyint NULL DEFAULT 0 COMMENT '删除标识：0-否，1-是',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '最近更新人',
  `update_time` datetime NOT NULL COMMENT '最近更新时间',
  `tenant_id` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '租户编号',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '题库选项-信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question_library_option_info
-- ----------------------------

-- ----------------------------
-- Table structure for question_rec
-- ----------------------------
DROP TABLE IF EXISTS `question_rec`;
CREATE TABLE `question_rec`  (
  `id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '主键id',
  `question_library_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '题库id',
  `options` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '答案id（逗号隔开）',
  `question_number` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '题目编号',
  `question_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '题目类型',
  `score_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '试卷评分id',
  `del_flag` tinyint NULL DEFAULT 0 COMMENT '删除标识：0-否，1-是',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '最近更新人',
  `update_time` datetime NOT NULL COMMENT '最近更新时间',
  `tenant_id` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '租户编号',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '答题-记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question_rec
-- ----------------------------

-- ----------------------------
-- Table structure for question_score_info
-- ----------------------------
DROP TABLE IF EXISTS `question_score_info`;
CREATE TABLE `question_score_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键id',
  `correct_amount` int NOT NULL COMMENT '正确数量',
  `score` decimal(8, 2) NOT NULL COMMENT '分数',
  `user_id` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '用户id',
  `turnaround_time` datetime NULL DEFAULT NULL COMMENT '交卷时间',
  `del_flag` tinyint NULL DEFAULT 0 COMMENT '删除标识：0-否，1-是',
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '最近更新人',
  `update_time` datetime NOT NULL COMMENT '最近更新时间',
  `tenant_id` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '租户编号',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '答题分数-信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question_score_info
-- ----------------------------

SET FOREIGN_KEY_CHECKS = 1;

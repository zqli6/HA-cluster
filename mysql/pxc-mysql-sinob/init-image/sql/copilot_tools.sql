/*
 Navicat Premium Dump SQL

 Source Server         : 192.168.104.199
 Source Server Type    : MySQL
 Source Server Version : 80407 (8.4.7)
 Source Host           : 192.168.104.199:30645
 Source Schema         : copilot_tools

 Target Server Type    : MySQL
 Target Server Version : 80407 (8.4.7)
 File Encoding         : 65001

 Date: 09/07/2026 17:20:46
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for alembic_version
-- ----------------------------
DROP TABLE IF EXISTS `alembic_version`;
CREATE TABLE `alembic_version`  (
  `version_num` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  PRIMARY KEY (`version_num`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of alembic_version
-- ----------------------------
INSERT INTO `alembic_version` VALUES ('1a3cc65f35fa');

-- ----------------------------
-- Table structure for docx_recognitions
-- ----------------------------
DROP TABLE IF EXISTS `docx_recognitions`;
CREATE TABLE `docx_recognitions`  (
  `paragraph_id` bigint NOT NULL AUTO_INCREMENT COMMENT '段落ID',
  `docx_id` int NOT NULL COMMENT '文档ID',
  `paragraph_content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '段落内容',
  `paragraph_type_id` int NOT NULL COMMENT '段落类型ID',
  `ac_paragraph_type_id` int NOT NULL COMMENT '自动识别的段落类型ID',
  PRIMARY KEY (`paragraph_id`) USING BTREE,
  INDEX `ix_docx_recognitions_ac_paragraph_type_id`(`ac_paragraph_type_id` ASC) USING BTREE,
  INDEX `ix_docx_recognitions_docx_id`(`docx_id` ASC) USING BTREE,
  INDEX `ix_docx_recognitions_paragraph_id`(`paragraph_id` ASC) USING BTREE,
  INDEX `ix_docx_recognitions_paragraph_type_id`(`paragraph_type_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3153 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '文档识别信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of docx_recognitions
-- ----------------------------

-- ----------------------------
-- Table structure for docx_type
-- ----------------------------
DROP TABLE IF EXISTS `docx_type`;
CREATE TABLE `docx_type`  (
  `docx_type_id` int NOT NULL AUTO_INCREMENT COMMENT '文档类型ID',
  `docx_type_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '文档类型名称',
  `docx_type_name_en` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '文档类型名称(英)',
  PRIMARY KEY (`docx_type_id`) USING BTREE,
  INDEX `ix_docx_type_docx_type_id`(`docx_type_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 8 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '文档类型表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of docx_type
-- ----------------------------
INSERT INTO `docx_type` VALUES (1, '合同', 'contract');
INSERT INTO `docx_type` VALUES (2, '规章制度', 'law');
INSERT INTO `docx_type` VALUES (3, '常规文档', 'ordinary');
INSERT INTO `docx_type` VALUES (4, '机关公文', 'official');
INSERT INTO `docx_type` VALUES (5, '机关公文（红头）', 'official_red');
INSERT INTO `docx_type` VALUES (6, '报告', 'report');
INSERT INTO `docx_type` VALUES (7, '文档样式提取', 'style_recognition');

-- ----------------------------
-- Table structure for paragraph_types
-- ----------------------------
DROP TABLE IF EXISTS `paragraph_types`;
CREATE TABLE `paragraph_types`  (
  `paragraph_type_id` int NOT NULL AUTO_INCREMENT COMMENT '段落类型ID',
  `paragraph_type_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '段落类型名称',
  `paragraph_type_name_en` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '段落类型名称(英)',
  `is_default` tinyint(1) NOT NULL COMMENT '是否默认样式',
  `docx_type_id` int NOT NULL COMMENT '文档类型ID',
  PRIMARY KEY (`paragraph_type_id`) USING BTREE,
  INDEX `ix_paragraph_types_docx_type_id`(`docx_type_id` ASC) USING BTREE,
  INDEX `ix_paragraph_types_paragraph_type_id`(`paragraph_type_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 43 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '段落类型表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of paragraph_types
-- ----------------------------
INSERT INTO `paragraph_types` VALUES (1, '标题', 'title', 1, 0);
INSERT INTO `paragraph_types` VALUES (2, '一级标题', 'first_title', 1, 0);
INSERT INTO `paragraph_types` VALUES (3, '二级标题', 'second_title', 1, 0);
INSERT INTO `paragraph_types` VALUES (4, '三级标题', 'third_title', 1, 0);
INSERT INTO `paragraph_types` VALUES (5, '正文', 'content', 1, 0);
INSERT INTO `paragraph_types` VALUES (9, '合同编号', 'number', 0, 1);
INSERT INTO `paragraph_types` VALUES (10, '甲乙方', 'party', 0, 1);
INSERT INTO `paragraph_types` VALUES (11, '签署页', 'sign', 0, 1);
INSERT INTO `paragraph_types` VALUES (28, '文档份号', 'issue_number', 0, 5);
INSERT INTO `paragraph_types` VALUES (29, '密级程度', 'level', 0, 5);
INSERT INTO `paragraph_types` VALUES (30, '发文机关标志', 'official_emblem', 0, 5);
INSERT INTO `paragraph_types` VALUES (31, '发文字号', 'doc_number', 0, 5);
INSERT INTO `paragraph_types` VALUES (32, '主送机关', 'primary_recipients', 0, 5);
INSERT INTO `paragraph_types` VALUES (33, '四级标题', 'fourth_title', 0, 5);
INSERT INTO `paragraph_types` VALUES (35, '落款', 'signature', 0, 4);
INSERT INTO `paragraph_types` VALUES (36, '四级标题', 'fourth_title', 0, 4);
INSERT INTO `paragraph_types` VALUES (38, '副标题', 'subtitle', 0, 4);
INSERT INTO `paragraph_types` VALUES (39, '项目名称', 'project_name', 0, 6);
INSERT INTO `paragraph_types` VALUES (40, '封面标题', 'cover_title', 0, 6);
INSERT INTO `paragraph_types` VALUES (41, '附件', 'attachment', 0, 4);
INSERT INTO `paragraph_types` VALUES (42, '简介', 'summary', 0, 2);

-- ----------------------------
-- Table structure for style
-- ----------------------------
DROP TABLE IF EXISTS `style`;
CREATE TABLE `style`  (
  `style_id` int NOT NULL AUTO_INCREMENT COMMENT '样式ID',
  `style_set_id` int NULL DEFAULT NULL COMMENT '样式集ID',
  `style_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '样式名称',
  `style_name_en` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '样式名称(英)',
  PRIMARY KEY (`style_id`) USING BTREE,
  INDEX `ix_style_style_id`(`style_id` ASC) USING BTREE,
  INDEX `ix_style_style_set_id`(`style_set_id` ASC) USING BTREE,
  CONSTRAINT `style_ibfk_1` FOREIGN KEY (`style_set_id`) REFERENCES `style_sets` (`style_set_id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 580 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '样式表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of style
-- ----------------------------
INSERT INTO `style` VALUES (7, 6, '标题', 'title');
INSERT INTO `style` VALUES (8, 6, '一级标题', 'first_title');
INSERT INTO `style` VALUES (9, 6, '正文', 'content');
INSERT INTO `style` VALUES (10, 6, '合同编号', 'number');
INSERT INTO `style` VALUES (11, 6, '甲乙方', 'party');
INSERT INTO `style` VALUES (12, 6, '签署页', 'sign');
INSERT INTO `style` VALUES (13, 6, '表格', 'table');
INSERT INTO `style` VALUES (14, 6, '页面', 'page');
INSERT INTO `style` VALUES (72, 17, '文档份号', 'issue_number');
INSERT INTO `style` VALUES (73, 17, '密级程度', 'level');
INSERT INTO `style` VALUES (74, 17, '发文机关标志', 'official_emblem');
INSERT INTO `style` VALUES (75, 17, '发文字号', 'doc_number');
INSERT INTO `style` VALUES (76, 17, '标题', 'title');
INSERT INTO `style` VALUES (77, 17, '主送机关', 'primary_recipients');
INSERT INTO `style` VALUES (78, 17, '一级标题', 'first_title');
INSERT INTO `style` VALUES (79, 17, '二级标题', 'second_title');
INSERT INTO `style` VALUES (80, 17, '三级标题', 'third_title');
INSERT INTO `style` VALUES (81, 17, '四级标题', 'fourth_title');
INSERT INTO `style` VALUES (82, 17, '正文', 'content');
INSERT INTO `style` VALUES (83, 17, '页面', 'page');
INSERT INTO `style` VALUES (84, 18, '文档份号', 'issue_number');
INSERT INTO `style` VALUES (85, 18, '密级程度', 'level');
INSERT INTO `style` VALUES (86, 18, '发文机关标志', 'official_emblem');
INSERT INTO `style` VALUES (87, 18, '发文字号', 'doc_number');
INSERT INTO `style` VALUES (88, 18, '标题', 'title');
INSERT INTO `style` VALUES (89, 18, '主送机关', 'primary_recipients');
INSERT INTO `style` VALUES (90, 18, '一级标题', 'first_title');
INSERT INTO `style` VALUES (91, 18, '二级标题', 'second_title');
INSERT INTO `style` VALUES (92, 18, '三级标题', 'third_title');
INSERT INTO `style` VALUES (93, 18, '四级标题', 'fourth_title');
INSERT INTO `style` VALUES (94, 18, '正文', 'content');
INSERT INTO `style` VALUES (95, 18, '页面', 'page');
INSERT INTO `style` VALUES (120, 21, '标题', 'title');
INSERT INTO `style` VALUES (121, 21, '一级标题', 'first_title');
INSERT INTO `style` VALUES (122, 21, '正文', 'content');
INSERT INTO `style` VALUES (123, 21, '合同编号', 'number');
INSERT INTO `style` VALUES (124, 21, '甲乙方', 'party');
INSERT INTO `style` VALUES (125, 21, '签署页', 'sign');
INSERT INTO `style` VALUES (126, 21, '表格', 'table');
INSERT INTO `style` VALUES (127, 21, '页面', 'page');
INSERT INTO `style` VALUES (150, 26, '标题', 'title');
INSERT INTO `style` VALUES (151, 26, '一级标题', 'first_title');
INSERT INTO `style` VALUES (152, 26, '二级标题', 'second_title');
INSERT INTO `style` VALUES (153, 26, '三级标题', 'third_title');
INSERT INTO `style` VALUES (154, 26, '四级标题', 'fourth_title');
INSERT INTO `style` VALUES (155, 26, '正文', 'content');
INSERT INTO `style` VALUES (156, 26, '落款', 'signature');
INSERT INTO `style` VALUES (157, 26, '页面', 'page');
INSERT INTO `style` VALUES (166, 28, '标题', 'title');
INSERT INTO `style` VALUES (167, 28, '一级标题', 'first_title');
INSERT INTO `style` VALUES (168, 28, '二级标题', 'second_title');
INSERT INTO `style` VALUES (169, 28, '三级标题', 'third_title');
INSERT INTO `style` VALUES (170, 28, '正文', 'content');
INSERT INTO `style` VALUES (171, 28, '页面', 'page');
INSERT INTO `style` VALUES (172, 29, '标题', 'title');
INSERT INTO `style` VALUES (173, 29, '简介', 'summary');
INSERT INTO `style` VALUES (174, 29, '一级标题', 'first_title');
INSERT INTO `style` VALUES (175, 29, '正文', 'content');
INSERT INTO `style` VALUES (176, 29, '页面', 'page');
INSERT INTO `style` VALUES (319, 54, '标题', 'title');
INSERT INTO `style` VALUES (320, 54, '一级标题', 'first_title');
INSERT INTO `style` VALUES (321, 54, '二级标题', 'second_title');
INSERT INTO `style` VALUES (322, 54, '三级标题', 'third_title');
INSERT INTO `style` VALUES (323, 54, '四级标题', 'fourth_title');
INSERT INTO `style` VALUES (324, 54, '正文', 'content');
INSERT INTO `style` VALUES (325, 54, '落款', 'signature');
INSERT INTO `style` VALUES (326, 54, '页面', 'page');
INSERT INTO `style` VALUES (363, 59, '标题', 'title');
INSERT INTO `style` VALUES (364, 59, '一级标题', 'first_title');
INSERT INTO `style` VALUES (365, 59, '二级标题', 'second_title');
INSERT INTO `style` VALUES (366, 59, '三级标题', 'third_title');
INSERT INTO `style` VALUES (367, 59, '四级标题', 'fourth_title');
INSERT INTO `style` VALUES (368, 59, '正文', 'content');
INSERT INTO `style` VALUES (369, 59, '落款', 'signature');
INSERT INTO `style` VALUES (370, 59, '页面', 'page');
INSERT INTO `style` VALUES (371, 59, '副标题', 'subtitle');
INSERT INTO `style` VALUES (431, 70, '标题', 'title');
INSERT INTO `style` VALUES (432, 70, '一级标题', 'first_title');
INSERT INTO `style` VALUES (433, 70, '二级标题', 'second_title');
INSERT INTO `style` VALUES (434, 70, '正文', 'content');
INSERT INTO `style` VALUES (435, 70, '页面', 'page');
INSERT INTO `style` VALUES (436, 70, '项目名称', 'project_name');
INSERT INTO `style` VALUES (437, 70, '封面标题', 'cover_title');
INSERT INTO `style` VALUES (438, 71, '标题', 'title');
INSERT INTO `style` VALUES (439, 71, '一级标题', 'first_title');
INSERT INTO `style` VALUES (440, 71, '二级标题', 'second_title');
INSERT INTO `style` VALUES (441, 71, '正文', 'content');
INSERT INTO `style` VALUES (442, 71, '页面', 'page');
INSERT INTO `style` VALUES (443, 71, '项目名称', 'project_name');
INSERT INTO `style` VALUES (444, 71, '封面标题', 'cover_title');
INSERT INTO `style` VALUES (445, 71, '目录', 'sdt');
INSERT INTO `style` VALUES (494, 77, '标题', 'title');
INSERT INTO `style` VALUES (495, 77, '一级标题', 'first_title');
INSERT INTO `style` VALUES (496, 77, '二级标题', 'second_title');
INSERT INTO `style` VALUES (497, 77, '正文', 'content');
INSERT INTO `style` VALUES (498, 77, '页面', 'page');
INSERT INTO `style` VALUES (499, 77, '项目名称', 'project_name');
INSERT INTO `style` VALUES (500, 77, '封面标题', 'cover_title');
INSERT INTO `style` VALUES (501, 77, '目录', 'sdt');
INSERT INTO `style` VALUES (502, 77, '三级标题', 'third_title');
INSERT INTO `style` VALUES (503, 78, '标题', 'title');
INSERT INTO `style` VALUES (504, 78, '一级标题', 'first_title');
INSERT INTO `style` VALUES (505, 78, '二级标题', 'second_title');
INSERT INTO `style` VALUES (506, 78, '正文', 'content');
INSERT INTO `style` VALUES (507, 78, '页面', 'page');
INSERT INTO `style` VALUES (508, 78, '项目名称', 'project_name');
INSERT INTO `style` VALUES (509, 78, '封面标题', 'cover_title');
INSERT INTO `style` VALUES (510, 78, '目录', 'sdt');
INSERT INTO `style` VALUES (511, 78, '三级标题', 'third_title');
INSERT INTO `style` VALUES (512, 78, '表格', 'table');
INSERT INTO `style` VALUES (513, 79, '标题', 'title');
INSERT INTO `style` VALUES (514, 79, '一级标题', 'first_title');
INSERT INTO `style` VALUES (515, 79, '二级标题', 'second_title');
INSERT INTO `style` VALUES (516, 79, '三级标题', 'third_title');
INSERT INTO `style` VALUES (517, 79, '正文', 'content');
INSERT INTO `style` VALUES (518, 79, '页面', 'page');

-- ----------------------------
-- Table structure for style_attributes
-- ----------------------------
DROP TABLE IF EXISTS `style_attributes`;
CREATE TABLE `style_attributes`  (
  `attribute_id` int NOT NULL AUTO_INCREMENT COMMENT '属性ID',
  `style_id` int NULL DEFAULT NULL COMMENT '样式ID',
  `font_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '字体名称',
  `font_name_ascii` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '字体名称（英文）',
  `font_size` float NULL DEFAULT NULL COMMENT '字体大小',
  `bold` tinyint(1) NULL DEFAULT NULL COMMENT '是否加粗',
  `italic` tinyint(1) NULL DEFAULT NULL COMMENT '是否斜体',
  `underline` tinyint(1) NULL DEFAULT NULL COMMENT '是否下划线',
  `color` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '字体颜色',
  `highlight` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '字体高亮颜色',
  `alignment` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '对齐方式',
  `first_line_indent` float NULL DEFAULT NULL COMMENT '首行缩进',
  `left_indent` float NULL DEFAULT NULL COMMENT '左缩进',
  `right_indent` float NULL DEFAULT NULL COMMENT '右缩进',
  `line` float NULL DEFAULT NULL COMMENT '行距',
  `line_rule` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '行距类型',
  `before` float NULL DEFAULT NULL COMMENT '段前间距',
  `after` float NULL DEFAULT NULL COMMENT '段后间距',
  `width` float NULL DEFAULT NULL COMMENT '页面宽度',
  `height` float NULL DEFAULT NULL COMMENT '页面高度',
  `orient` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '页面方向',
  `top` float NULL DEFAULT NULL COMMENT '页面上边距',
  `bottom` float NULL DEFAULT NULL COMMENT '页面下边距',
  `left` float NULL DEFAULT NULL COMMENT '页面左边距',
  `right` float NULL DEFAULT NULL COMMENT '页面右边距',
  `header_size` float NULL DEFAULT NULL COMMENT '页眉边距',
  `footer_size` float NULL DEFAULT NULL COMMENT '页脚边距',
  `header` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '页眉内容',
  `footer` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '页脚内容',
  `footer_location` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '页脚位置',
  PRIMARY KEY (`attribute_id`) USING BTREE,
  INDEX `ix_style_attributes_attribute_id`(`attribute_id` ASC) USING BTREE,
  INDEX `ix_style_attributes_style_id`(`style_id` ASC) USING BTREE,
  CONSTRAINT `style_attributes_ibfk_1` FOREIGN KEY (`style_id`) REFERENCES `style` (`style_id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 580 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '样式属性表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of style_attributes
-- ----------------------------
INSERT INTO `style_attributes` VALUES (7, 7, '宋体', NULL, 22, 1, NULL, NULL, NULL, NULL, 'center', NULL, NULL, NULL, 28, NULL, 1, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (8, 8, '仿宋', NULL, 14, 1, NULL, NULL, NULL, NULL, '', 2, NULL, NULL, 25, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (9, 9, '仿宋', NULL, 14, NULL, NULL, NULL, NULL, NULL, NULL, 2, NULL, NULL, 25, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (10, 10, '仿宋', NULL, 10.5, NULL, NULL, NULL, NULL, NULL, 'right', NULL, NULL, NULL, 25, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (11, 11, '仿宋', NULL, 14, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 25, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (12, 12, '仿宋', NULL, 14, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 25, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (13, 13, '仿宋', NULL, 12, NULL, NULL, NULL, NULL, NULL, 'center', NULL, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (14, 14, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2.5, 2.5, 3, 2.5, NULL, NULL, NULL, '1/X', NULL);
INSERT INTO `style_attributes` VALUES (72, 72, 'Times New Roman', NULL, 16, NULL, NULL, NULL, NULL, NULL, 'left', NULL, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (73, 73, '黑体', NULL, 16, NULL, NULL, NULL, NULL, NULL, 'left', NULL, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (74, 74, '方正小标宋_GBK', NULL, 36, NULL, NULL, NULL, 'FF0000', NULL, 'center', NULL, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (75, 75, '仿宋', NULL, 16, NULL, NULL, NULL, NULL, NULL, 'center', NULL, NULL, NULL, 1, 'auto', NULL, 0.5, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (76, 76, '方正小标宋_GBK', NULL, 22, 0, NULL, NULL, NULL, NULL, 'center', NULL, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (77, 77, '仿宋', NULL, 16, NULL, NULL, NULL, NULL, NULL, 'left', NULL, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (78, 78, '黑体', NULL, 16, NULL, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (79, 79, '楷体', NULL, 16, NULL, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (80, 80, '仿宋', NULL, 16, NULL, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (81, 81, '仿宋', NULL, 16, NULL, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (82, 82, '仿宋', NULL, 16, NULL, NULL, NULL, NULL, NULL, NULL, 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (83, 83, NULL, NULL, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 3.7, 3.5, 2.8, 2.6, NULL, NULL, NULL, '-X-', NULL);
INSERT INTO `style_attributes` VALUES (84, 84, 'Times New Roman', NULL, 16, NULL, NULL, NULL, NULL, NULL, 'left', NULL, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (85, 85, '黑体', NULL, 16, NULL, NULL, NULL, NULL, NULL, 'left', NULL, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (86, 86, '方正小标宋_GBK', NULL, 36, NULL, NULL, NULL, 'FF0000', NULL, 'center', NULL, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (87, 87, '仿宋', NULL, 16, NULL, NULL, NULL, NULL, NULL, 'center', NULL, NULL, NULL, 1, 'auto', NULL, 0.5, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (88, 88, '方正小标宋_GBK', NULL, 22, 0, NULL, NULL, NULL, NULL, 'center', NULL, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (89, 89, '仿宋', NULL, 16, NULL, NULL, NULL, NULL, NULL, 'left', NULL, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (90, 90, '黑体', NULL, 16, NULL, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (91, 91, '楷体', NULL, 16, NULL, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (92, 92, '仿宋', NULL, 16, NULL, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (93, 93, '仿宋', NULL, 16, NULL, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (94, 94, '仿宋', NULL, 16, NULL, NULL, NULL, NULL, NULL, NULL, 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (95, 95, NULL, NULL, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 3.7, 3.5, 2.8, 2.6, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (120, 120, '宋体', NULL, 22, 1, NULL, NULL, NULL, NULL, 'center', NULL, NULL, NULL, 28, NULL, 1, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (121, 121, '仿宋', NULL, 14, 1, NULL, NULL, NULL, NULL, '', 2, NULL, NULL, 25, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (122, 122, '仿宋', NULL, 14, NULL, NULL, NULL, NULL, NULL, NULL, 2, NULL, NULL, 25, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (123, 123, '仿宋', NULL, 10.5, NULL, NULL, NULL, NULL, NULL, 'right', NULL, NULL, NULL, 25, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (124, 124, '仿宋', NULL, 14, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 25, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (125, 125, '仿宋', NULL, 14, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 25, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (126, 126, '仿宋', NULL, 12, NULL, NULL, NULL, NULL, NULL, 'center', NULL, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (127, 127, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2.5, 2.5, 3, 2.5, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (150, 150, '方正小标宋简体', NULL, 22, 0, 0, 0, NULL, NULL, 'center', NULL, NULL, NULL, 1, 'auto', 2, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (151, 151, '黑体', NULL, 16, 0, 0, 0, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (152, 152, '楷体', NULL, 16, 0, 0, 0, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (153, 153, '仿宋', NULL, 16, 0, 0, 0, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (154, 154, '仿宋', NULL, 16, 0, 0, 0, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (155, 155, '仿宋', NULL, 16, 0, 0, 0, NULL, NULL, NULL, 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (156, 156, '仿宋', NULL, 16, 0, 0, 0, NULL, NULL, 'right', NULL, NULL, 4, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (157, 157, NULL, NULL, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 3.7, 3.5, 2.8, 2.6, NULL, NULL, NULL, '-X-', NULL);
INSERT INTO `style_attributes` VALUES (166, 166, '宋体', NULL, 18, 1, NULL, NULL, NULL, NULL, 'center', NULL, NULL, NULL, 23, NULL, NULL, 2, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (167, 167, '宋体', NULL, 15, 1, NULL, NULL, NULL, NULL, 'center', NULL, NULL, NULL, 20, NULL, 0.5, 0.5, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (168, 168, '宋体', NULL, 14, 0, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 20, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (169, 169, '宋体', NULL, 13, 0, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 20, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (170, 170, '宋体', NULL, 12, NULL, NULL, NULL, NULL, NULL, NULL, 2, NULL, NULL, 30, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (171, 171, NULL, NULL, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2.54, 2.54, 3.18, 3.18, NULL, NULL, NULL, 'X', NULL);
INSERT INTO `style_attributes` VALUES (172, 172, '宋体', NULL, 18, 1, NULL, NULL, NULL, NULL, 'center', NULL, NULL, NULL, 23, NULL, NULL, 2, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (173, 173, '宋体', NULL, 14, NULL, NULL, NULL, NULL, NULL, NULL, 2, NULL, NULL, 28, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (174, 174, '宋体', NULL, 15, 1, NULL, NULL, NULL, NULL, 'center', NULL, NULL, NULL, 20, NULL, 0.5, 0.5, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (175, 175, '宋体', NULL, 15, NULL, NULL, NULL, NULL, NULL, NULL, 2, NULL, NULL, 30, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (176, 176, NULL, NULL, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2.54, 2.54, 3.18, 3.18, NULL, NULL, NULL, 'X', NULL);
INSERT INTO `style_attributes` VALUES (319, 319, '方正小标宋简体', NULL, 22, 0, 0, 0, NULL, NULL, 'center', NULL, NULL, NULL, 1, 'auto', 2, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (320, 320, '黑体', NULL, 16, 0, 0, 0, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (321, 321, '楷体', NULL, 16, 0, 0, 0, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (322, 322, '仿宋', NULL, 16, 0, 0, 0, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (323, 323, '仿宋', NULL, 16, 0, 0, 0, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (324, 324, '仿宋', NULL, 16, 0, 0, 0, NULL, NULL, NULL, 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (325, 325, '仿宋', NULL, 16, 0, 0, 0, NULL, NULL, 'right', NULL, NULL, 4, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (326, 326, NULL, NULL, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2.54, 2.54, 3.18, 3.18, NULL, NULL, NULL, '-X-', NULL);
INSERT INTO `style_attributes` VALUES (363, 363, '方正小标宋简体', NULL, 22, 0, 0, 0, NULL, NULL, 'center', NULL, NULL, NULL, 1, 'auto', 2, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (364, 364, '黑体', NULL, 16, 0, 0, 0, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (365, 365, '楷体', NULL, 16, 0, 0, 0, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (366, 366, '仿宋', NULL, 16, 0, 0, 0, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (367, 367, '仿宋', NULL, 16, 0, 0, 0, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (368, 368, '仿宋', NULL, 16, 0, 0, 0, NULL, NULL, NULL, 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (369, 369, '仿宋', NULL, 16, 0, 0, 0, NULL, NULL, 'right', NULL, NULL, 4, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (370, 370, NULL, NULL, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2.54, 2.54, 3.18, 3.18, NULL, NULL, NULL, '-X-', 'left');
INSERT INTO `style_attributes` VALUES (371, 371, '楷体', NULL, 16, 0, 0, 0, NULL, NULL, 'center', NULL, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (431, 431, '方正小标宋简体', NULL, 22, 0, NULL, NULL, NULL, NULL, 'center', NULL, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (432, 432, '黑体', NULL, 16, 0, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (433, 433, '楷体_GB2312', NULL, 16, 1, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (434, 434, '仿宋_GB2312', NULL, 16, NULL, NULL, NULL, NULL, NULL, NULL, 2, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (435, 435, NULL, NULL, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2.54, 2.54, 3.17, 3.17, NULL, NULL, NULL, '-X-', 'outside');
INSERT INTO `style_attributes` VALUES (436, 436, '方正小标宋简体', NULL, 26, 0, 0, 0, NULL, NULL, 'center', NULL, NULL, NULL, 30, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (437, 437, '方正小标宋简体', NULL, 22, 0, 0, 0, NULL, NULL, 'center', NULL, NULL, NULL, 30, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (438, 438, '方正小标宋简体', NULL, 22, 0, NULL, NULL, NULL, NULL, 'center', NULL, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (439, 439, '黑体', NULL, 16, 0, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (440, 440, '楷体_GB2312', NULL, 16, 1, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (441, 441, '仿宋_GB2312', NULL, 16, NULL, NULL, NULL, NULL, NULL, NULL, 2, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (442, 442, NULL, NULL, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2.54, 2.54, 3.17, 3.17, NULL, NULL, NULL, '-X-', 'outside');
INSERT INTO `style_attributes` VALUES (443, 443, '方正小标宋简体', NULL, 26, 0, 0, 0, NULL, NULL, 'center', NULL, NULL, NULL, 30, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (444, 444, '方正小标宋简体', NULL, 22, 0, 0, 0, NULL, NULL, 'center', NULL, NULL, NULL, 30, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (445, 445, '方正小标宋简体', NULL, 22, 0, 0, 0, NULL, NULL, 'center', NULL, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (494, 494, '方正小标宋简体', NULL, 22, 0, NULL, NULL, NULL, NULL, 'center', NULL, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (495, 495, '黑体', NULL, 16, 0, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (496, 496, '楷体_GB2312', NULL, 16, 1, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (497, 497, '仿宋_GB2312', NULL, 16, NULL, NULL, NULL, NULL, NULL, NULL, 2, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (498, 498, NULL, NULL, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2.54, 2.54, 3.17, 3.17, NULL, NULL, NULL, '-X-', 'outside');
INSERT INTO `style_attributes` VALUES (499, 499, '方正小标宋简体', NULL, 26, 0, 0, 0, NULL, NULL, 'center', NULL, NULL, NULL, 30, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (500, 500, '方正小标宋简体', NULL, 22, 0, 0, 0, NULL, NULL, 'center', NULL, NULL, NULL, 30, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (501, 501, '方正小标宋简体', NULL, 22, 0, 0, 0, NULL, NULL, 'center', NULL, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (502, 502, '仿宋_GB2312', NULL, 16, 0, 0, 0, NULL, NULL, NULL, 2, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (503, 503, '方正小标宋简体', NULL, 22, 0, NULL, NULL, NULL, NULL, 'center', NULL, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (504, 504, '黑体', NULL, 16, 0, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (505, 505, '楷体_GB2312', NULL, 16, 1, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (506, 506, '仿宋_GB2312', NULL, 16, NULL, NULL, NULL, NULL, NULL, NULL, 2, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (507, 507, NULL, NULL, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2.54, 2.54, 3.17, 3.17, NULL, NULL, NULL, '-X-', 'outside');
INSERT INTO `style_attributes` VALUES (508, 508, '方正小标宋简体', NULL, 26, 0, 0, 0, NULL, NULL, 'center', NULL, NULL, NULL, 30, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (509, 509, '方正小标宋简体', NULL, 22, 0, 0, 0, NULL, NULL, 'center', NULL, NULL, NULL, 30, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (510, 510, '方正小标宋简体', NULL, 22, 0, 0, 0, NULL, NULL, 'center', NULL, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (511, 511, '仿宋_GB2312', NULL, 16, 0, 0, 0, NULL, NULL, NULL, 2, NULL, NULL, 28.9, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (512, 512, '宋体', NULL, 12, NULL, 0, 0, NULL, NULL, 'center', NULL, NULL, NULL, 12, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (513, 513, '宋体', NULL, 18, 1, NULL, NULL, NULL, NULL, 'center', NULL, NULL, NULL, 23, NULL, NULL, 2, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (514, 514, '宋体', NULL, 20, 1, NULL, NULL, NULL, NULL, 'left', NULL, NULL, NULL, 1, 'auto', 1.5, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (515, 515, '宋体', NULL, 16, 1, NULL, NULL, NULL, NULL, 'left', NULL, NULL, NULL, 1, 'auto', 1, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (516, 516, '宋体', NULL, 15, 0, NULL, NULL, NULL, NULL, 'left', 2, NULL, NULL, 1, 'auto', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (517, 517, '仿宋', NULL, 14, NULL, NULL, NULL, NULL, NULL, NULL, 2, NULL, NULL, 20, 'exact', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `style_attributes` VALUES (518, 518, NULL, NULL, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2.54, 2.54, 3.18, 3.18, NULL, NULL, NULL, 'X', 'center');

-- ----------------------------
-- Table structure for style_sets
-- ----------------------------
DROP TABLE IF EXISTS `style_sets`;
CREATE TABLE `style_sets`  (
  `style_set_id` int NOT NULL AUTO_INCREMENT COMMENT '样式集ID',
  `docx_type_id` int NOT NULL COMMENT '文档类型ID',
  `style_set_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '样式集名称',
  `is_default` tinyint(1) NOT NULL COMMENT '是否默认样式',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`style_set_id`) USING BTREE,
  INDEX `ix_style_sets_docx_type_id`(`docx_type_id` ASC) USING BTREE,
  INDEX `ix_style_sets_style_set_id`(`style_set_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 88 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '样式集表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of style_sets
-- ----------------------------
INSERT INTO `style_sets` VALUES (6, 1, '合同类型文档默认样式集', 1, NULL, '2025-08-22 17:22:18', NULL, '2025-08-22 17:22:18');
INSERT INTO `style_sets` VALUES (17, 5, '机关公文（红头）默认样式集', 1, NULL, '2025-10-17 16:42:03', NULL, '2025-10-17 16:42:03');
INSERT INTO `style_sets` VALUES (18, 5, '机关公文定制样式', 0, NULL, '2025-10-29 17:02:01', NULL, '2025-10-29 17:02:01');
INSERT INTO `style_sets` VALUES (21, 1, '公文格式2', 0, NULL, '2025-10-29 17:09:31', NULL, '2025-10-29 17:09:31');
INSERT INTO `style_sets` VALUES (26, 4, '机关公文默认样式集', 1, NULL, '2025-10-31 15:57:35', NULL, '2025-10-31 15:57:35');
INSERT INTO `style_sets` VALUES (28, 3, '常规文档默认样式集', 1, NULL, '2025-11-04 09:35:05', NULL, '2025-11-04 09:35:05');
INSERT INTO `style_sets` VALUES (29, 2, '规则制度类型文档默认样式集', 1, NULL, '2025-11-04 09:42:10', NULL, '2025-11-04 09:42:10');
INSERT INTO `style_sets` VALUES (54, 4, '机关公文默认样式集12', 0, NULL, '2026-01-08 16:44:10', NULL, '2026-01-08 16:44:10');
INSERT INTO `style_sets` VALUES (59, 4, '测试公文样式集', 0, NULL, '2026-04-02 13:34:35', NULL, '2026-04-02 13:34:35');
INSERT INTO `style_sets` VALUES (70, 6, '报告类型文档默认样式集', 1, NULL, '2026-05-09 09:03:25', NULL, '2026-05-09 09:03:25');
INSERT INTO `style_sets` VALUES (71, 6, '报告类型样式集1', 0, NULL, '2026-05-09 14:42:04', NULL, '2026-05-09 14:42:04');
INSERT INTO `style_sets` VALUES (77, 6, '报告类型样式集2', 0, NULL, '2026-05-18 15:34:09', NULL, '2026-05-18 15:34:09');
INSERT INTO `style_sets` VALUES (78, 6, '报告类型样式集3', 0, NULL, '2026-05-25 10:54:46', NULL, '2026-05-25 10:54:46');
INSERT INTO `style_sets` VALUES (79, 3, '压测报告样式集', 0, NULL, '2026-05-29 09:02:14', NULL, '2026-05-29 09:02:14');

-- ----------------------------
-- Table structure for uploaded_docx
-- ----------------------------
DROP TABLE IF EXISTS `uploaded_docx`;
CREATE TABLE `uploaded_docx`  (
  `docx_id` int NOT NULL AUTO_INCREMENT COMMENT '文档ID',
  `docx_type_id` int NOT NULL COMMENT '文档类型ID',
  `filename` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '文件名',
  `file_size` int NOT NULL COMMENT '文件大小',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`docx_id`) USING BTREE,
  INDEX `ix_uploaded_docx_docx_id`(`docx_id` ASC) USING BTREE,
  INDEX `ix_uploaded_docx_docx_type_id`(`docx_type_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 651 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '上传文档信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of uploaded_docx
-- ----------------------------

SET FOREIGN_KEY_CHECKS = 1;

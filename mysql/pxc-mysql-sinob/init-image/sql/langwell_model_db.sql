/*
 Navicat Premium Dump SQL

 Source Server         : 192.168.104.199
 Source Server Type    : MySQL
 Source Server Version : 80407 (8.4.7)
 Source Host           : 192.168.104.199:30645
 Source Schema         : langwell_model_db

 Target Server Type    : MySQL
 Target Server Version : 80407 (8.4.7)
 File Encoding         : 65001

 Date: 09/07/2026 17:22:49
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for constract_rule_cfg
-- ----------------------------
DROP TABLE IF EXISTS `constract_rule_cfg`;
CREATE TABLE `constract_rule_cfg`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `constract_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '合同分类',
  `rule_no` int NOT NULL COMMENT '规则编号',
  `rule_desc` varchar(4000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '规则描述',
  `rule_level` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '规则级别',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1000 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '合同规则配置表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of constract_rule_cfg
-- ----------------------------
INSERT INTO `constract_rule_cfg` VALUES (1, '买卖合同', 1, '出卖人和买受人的名称或者姓名和住所 ：明确合同主体，确定双方的权利义务归属。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (2, '买卖合同', 2, '标的物的名称、数量、质量、价款 ：明确买卖标的物的具体内容及价格，是合同的核心条款。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (3, '买卖合同', 3, '履行期限、地点和方式 ：规定履行时间、地点及方式，影响双方履行及权利实现。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (4, '买卖合同', 4, '包装方式、检验标准和方法 ：确保标的物按照约定的方式包装和交付，明确检验标准和方法。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (5, '买卖合同', 5, '结算方式、合同使用的文字及其效力 ：明确款项支付的方式及合同文本的相关事宜。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (6, '买卖合同', 6, '标的物的所有权转移 ：明确标的物所有权的转移时间及条件，保障买受人的权益。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (7, '买卖合同', 7, '标的物的风险转移 ：确定标的物毁损、灭失风险的承担主体及转移时间。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (8, '买卖合同', 8, '质量要求及违约责任 ：约定标的物的质量标准及出卖人交付不符合质量要求的标的物时的违约责任。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (9, '买卖合同', 9, '检验期限及通知义务 ：明确买受人检验标的物的时间及通知出卖人标的物不符合约定的情形。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (10, '买卖合同', 10, '价款支付方式及时间 ：明确买受人支付价款的方式及时间，确保出卖人能够按时收到价款。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (11, '买卖合同', 11, '违约责任 ：约束双方履行义务，明确违约后果及赔偿方式。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (12, '买卖合同', 12, '解决争议的方法 ：提供解决纠纷的途径，但可通过协商等其他方式补充。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (13, '买卖合同', 13, '法律、行政法规的特别规定 ：遵循法律、行政法规对特定标的物买卖的禁止或限制性规定。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (14, '买卖合同', 14, '特殊买卖方式的约定 ：如凭样品买卖、试用买卖等特殊买卖方式的约定，根据具体情况确定其重要程度。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (15, '买卖合同', 15, '所有权保留条款 ：约定在买受人未履行支付价款或其他义务时，标的物的所有权仍属于出卖人，保障出卖人的权益。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (16, '赠与合同', 1, '赠与人和受赠人的名称或者姓名和住所 ：确定合同主体，明确权利义务归属。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (17, '赠与合同', 2, '赠与财产的名称、数量、质量、规格等 ：明确赠与标的的具体内容。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (18, '赠与合同', 3, '赠与财产的交付时间、地点及方式 ：确保赠与财产的有效交付。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (19, '赠与合同', 4, '违约责任 ：明确违约后双方的责任承担。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (20, '赠与合同', 5, '解决争议的方法 ：', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (21, '借款合同', 1, '借款人和贷款人的名称或者姓名和住所 ：确定合同主体，明确权利义务关系，便于履行及行使权利。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (22, '借款合同', 2, '借款种类、币种、用途、数额、利率、期限和还款方式 ：明确借款的具体内容及双方主要权利义务，是合同的核心条款。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (23, '借款合同', 3, '借款的利息及支付方式 ：涉及借款人成本及贷款人收益，明确利息支付的时间和方式。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (24, '借款合同', 4, '担保条款（如有） ：为借款提供保障，降低贷款人风险。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (25, '借款合同', 5, '借款的发放时间及方式 ：确保借款人能够按时收到借款，明确贷款人履行义务的时间和方式。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (26, '借款合同', 6, '借款的使用及监督 ：约定借款用途及监督方式，保障贷款人权益，防止借款被挪用。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (27, '借款合同', 7, '违约责任 ：约束双方履行义务，明确违约后果及赔偿方式。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (28, '借款合同', 8, '解决争议的方法 ：提供解决纠纷的途径，但可通过协商等其他方式补充。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (29, '借款合同', 9, '合同成立时间 ：明确合同成立时间，自然人之间的借款合同自贷款人提供借款时成立。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (30, '借款合同', 10, '禁止高利放贷及利率限制 ：规定借款利率不得违反国家有关规定，禁止高利放贷，保护借款人权益。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (31, '借款合同', 11, '借款展期的申请及同意 ：明确借款人可在还款期限届满前申请展期，经贷款人同意后可展期。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (32, '借款合同', 12, '利息约定不明的处理 ：规定借款合同对支付利息没有约定或约定不明确时的处理方式，自然人之间借款的视为没有利息，其他情况按照当地或交易习惯、市场利率等因素确定利息。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (33, '保证合同', 1, '保证人和债权人的名称或者姓名和住所 ：明确合同主体，确定双方的权利义务归属。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (34, '保证合同', 2, '被保证的主债权的种类、数额 ：明确保证所担保的主债权的具体内容，是保证合同的核心条款。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (35, '保证合同', 3, '债务人履行债务的期限 ：确定债务人履行债务的时间范围，影响保证期间的起算。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (36, '保证合同', 4, '保证的方式（一般保证或连带责任保证） ：明确保证人在债务人不履行债务时的责任承担方式，直接关系到保证人的责任范围和债权人实现债权的途径。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (37, '保证合同', 5, '保证的范围（包括主债权及其利息、违约金、损害赔偿金和实现债权的费用等） ：界定保证人承担责任的具体范围，确保债权人的权益得到充分保障。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (38, '保证合同', 6, '保证期间 ：确定保证人承担保证责任的时间范围，影响债权人主张权利的期限。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (39, '保证合同', 7, '反担保条款（如有） ：规定债务人或其他第三方为保证人提供的反担保，增强保证人的追偿权和风险控制能力。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (40, '保证合同', 8, '最高额保证的约定（如有） ：明确最高额保证的额度和期间，适用于一定期间内连续发生的债权。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (41, '保证合同', 10, '保证人的资格 ：确保保证人具有合法的保证资格，如机关法人一般不得为保证人，以公益为目的的非营利法人、非法人组织不得为保证人。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (42, '保证合同', 11, '保证责任的免除或减轻情形 ：明确在何种情况下保证人可以免除或减轻保证责任，如债权人未在保证期间内主张权利、债权人和债务人变更主债权债务合同未经保证人同意等。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (43, '保证合同', 12, '多个保证人时的责任分担 ：规定多个保证人之间的责任分担方式，明确各自的责任份额或连带责任。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (44, '保证合同', 13, '保证人的追偿权 ：保证人在承担保证责任后，有权向债务人追偿，确保保证人的权益得到保护。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (45, '保证合同', 14, '法律、行政法规的特别规定 ：遵循法律、行政法规对保证合同的特别规定，确保合同的合法性和有效性。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (46, '租赁合同', 1, '出租人和承租人的名称或者姓名和住所 ：明确合同双方的身份信息，确保双方能够相互识别并承担相应的权利义务。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (47, '租赁合同', 2, '租赁物的名称、数量、用途、质量 ：详细描述租赁物的基本情况，包括其名称、数量、用途以及质量状况等，以便双方明确租赁物的具体情况，避免后续因租赁物的状况产生纠纷。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (48, '租赁合同', 3, '租赁物的交付 ：出租人需按约定将租赁物交付承租人，并在租赁期间保持租赁物符合约定用途，这是出租人的重要义务。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (49, '租赁合同', 4, '租赁期限的约定 ：明确租赁的具体起止日期，若未约定或约定不明，依据相关法律规定确定。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (50, '租赁合同', 5, '租赁期限的限制 ：租赁期限不得超过二十年，超过部分无效，这是法律对租赁期限的强制性规定，旨在维护租赁市场的稳定和公平。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (51, '租赁合同', 6, '租金的确定 ：租金是租赁合同的核心内容之一，双方应明确约定租金的金额。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (52, '租赁合同', 7, '租金的支付期限和方式 ：明确租金支付的时间和方式，如按月、按季度支付，还是通过银行转账等特定方式支付，以确保租金的支付符合双方预期，避免因支付问题产生纠纷。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (53, '租赁合同', 8, '其他费用的承担 ：明确租赁期间产生的其他费用（如物业费、水电费等）由哪一方承担。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (54, '租赁合同', 9, '维修责任的分配 ：一般由出租人承担租赁物的维修义务，但双方可另行约定。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (55, '租赁合同', 10, '承租人通知义务 ：若租赁物需要维修，承租人应及时通知出租人，以便出租人履行维修义务。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (56, '租赁合同', 11, '维修影响租赁物使用的处理 ：维修期间影响承租人使用的，应相应减少租金或延长租期。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (57, '租赁合同', 12, '转租条款 ：明确承租人是否可以将租赁物转租给第三人，若允许转租，需明确转租的条件和程序。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (58, '租赁合同', 13, '合同解除的条件 ：明确双方可以解除合同的具体情形，如承租人拖欠租金、出租人未履行维修义务等。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (59, '租赁合同', 14, '合同终止后的处理 ：租赁期限届满或合同解除后，承租人应返还租赁物，且返还的租赁物应符合约定或根据其性质使用后的状态。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (60, '租赁合同', 15, '优先购买权 ：在出租人出卖租赁房屋时，承租人在同等条件下享有优先购买的权利，但法律规定的特殊情形除外。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (61, '租赁合同', 16, '优先承租权 ：租赁期限届满后，承租人在同等条件下享有优先承租的权利。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (62, '租赁合同', 17, '出租人违约责任 ：明确出租人未按约定交付租赁物、未履行维修义务等违约行为应承担的责任。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (63, '租赁合同', 18, '承租人违约责任 ：明确承租人未按约定支付租金、未妥善保管租赁物等违约行为应承担的责任。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (64, '租赁合同', 19, '合同变更和解除的条件 ：明确双方在何种情况下可以变更或解除合同，以及变更或解除合同的程序和手续。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (65, '租赁合同', 20, '争议解决方式 ：约定双方在履行合同过程中如发生争议，是通过协商、仲裁还是诉讼等方式解决。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (66, '租赁合同', 21, '特殊约定 ：双方可以根据租赁物的特殊性质或租赁用途，在合同中约定其他必要的条款，如装修条款、租赁物的改良条款等。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (67, '融资租赁合同', 1, '出租人、承租人和出卖人的名称或者姓名和住所 ：明确合同主体，确定各方的权利义务归属。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (68, '融资租赁合同', 2, '租赁物的名称、数量、规格、技术性能 ：详细描述租赁物的基本情况，确保各方对租赁物有清晰的认识。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (69, '融资租赁合同', 3, '租赁物的购买 ：出租人根据承租人对出卖人、租赁物的选择订立买卖合同，出卖人应向承租人交付标的物，承租人享有与受领标的物有关的买受人的权利。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (70, '融资租赁合同', 4, '租赁期限的约定 ：明确租赁的具体起止日期，若未约定或约定不明，依据相关法律规定确定。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (71, '融资租赁合同', 5, '租赁期限届满租赁物的归属 ：约定租赁期限届满后租赁物的所有权归属，若未约定或约定不明，租赁物的所有权归出租人。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (72, '融资租赁合同', 6, '租金的构成及支付期限和方式、币种 ：明确租金的计算方式、支付时间、支付方式及所使用的货币，这是融资租赁合同的重要条款。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (73, '融资租赁合同', 7, '租金的确定 ：除当事人另有约定外，租金应当根据购买租赁物的大部分或者全部成本以及出租人的合理利润确定。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (74, '融资租赁合同', 8, '出租人对租赁物的所有权 ：出租人享有租赁物的所有权，未经登记，不得对抗善意第三人。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (75, '融资租赁合同', 9, '承租人对租赁物的占有和使用 ：出租人应保证承租人对租赁物的占有和使用，不得无正当理由收回或妨碍承租人使用租赁物。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (76, '融资租赁合同', 10, '租赁物的毁损、灭失 ：租赁物在承租人占有期间毁损、灭失的，出租人有权请求承租人继续支付租金，除非法律另有规定或当事人另有约定。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (77, '融资租赁合同', 11, '租赁物的交付 ：出卖人应按照约定向承租人交付标的物，承租人应及时受领标的物。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (78, '融资租赁合同', 12, '租赁物的检验 ：承租人有权检验租赁物，若租赁物不符合约定或使用目的，出租人不承担责任，除非承租人依赖出租人的技能确定租赁物或出租人干预选择租赁物。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (79, '融资租赁合同', 13, '合同解除的条件 ：明确各方可以解除合同的具体情形，如出租人与出卖人订立的买卖合同解除、租赁物毁损灭失等不可归责于当事人的原因、出卖人的原因致使融资租赁合同目的不能实现等。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (80, '融资租赁合同', 14, '合同终止后的处理 ：租赁期限届满或合同解除后，租赁物的归属及补偿问题。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (81, '融资租赁合同', 15, '出租人的违约责任 ：出租人未按约定履行义务或因出租人的原因导致承租人损失的，应承担赔偿责任。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (82, '融资租赁合同', 16, '承租人的违约责任 ：承租人未按约定支付租金或擅自处分租赁物的，出租人可以解除合同、收回租赁物，并要求承租人支付全部租金或赔偿损失。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (83, '融资租赁合同', 17, '合同变更的限制 ：未经承租人同意，出租人不得变更与承租人有关的买卖合同内容。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (84, '融资租赁合同', 18, '索赔条款 ：出租人、出卖人、承租人可以约定出卖人不履行买卖合同义务时由承租人行使索赔权利，出租人应提供必要协助。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (85, '融资租赁合同', 19, '争议解决方式 ：约定各方在履行合同过程中如发生争议，是通过协商、仲裁还是诉讼等方式解决。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (86, '保理合同', 1, '应收账款债权人、保理人的名称或者姓名和住所 ：明确合同主体，确定双方的权利义务归属。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (87, '保理合同', 2, '业务类型 ：具体说明保理业务的类型，如融资保理、服务保理等，以明确保理人的服务内容。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (88, '保理合同', 3, '服务范围 ：详细描述保理人提供的服务内容，如资金融通、应收账款管理、催收、付款担保等。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (89, '保理合同', 4, '服务期限 ：明确保理服务的起止时间，确保双方对服务时间有清晰的认识。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (90, '保理合同', 5, '基础交易合同情况 ：提供基础交易合同的基本信息，以证明应收账款的真实存在和合法性。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (91, '保理合同', 6, '应收账款信息 ：详细描述应收账款的具体信息，包括应收账款的金额、账期、债务人信息等，以便保理人评估和管理风险。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (92, '保理合同', 7, '保理融资款或者服务报酬 ：明确保理人提供资金融通或服务的报酬金额，这是保理合同的核心条款之一。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (93, '保理合同', 8, '保理融资款或者服务报酬的支付方式 ：规定报酬的支付时间和方式，如一次性支付、分期支付等。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (94, '保理合同', 9, '虚构应收账款的法律后果 ：明确如果应收账款债权人与债务人虚构应收账款，债务人不得以此对抗保理人，除非保理人明知虚构。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (95, '保理合同', 10, '保理人发出应收账款转让通知的要求 ：保理人向债务人发出应收账款转让通知时，应表明身份并附必要凭证，以确保通知的有效性。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (96, '保理合同', 11, '基础交易合同变更或终止对保理人的影响 ：规定基础交易合同的变更或终止对保理人的影响，通常情况下，无正当理由的变更或终止对保理人不生效。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (97, '保理合同', 12, '有追索权保理的保理人权利 ：在有追索权保理中，保理人有权向应收账款债权人主张还款或回购应收账款债权，同时也可以向债务人主张应收账款债权。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (98, '保理合同', 13, '有追索权保理的剩余款项返还 ：保理人向债务人主张应收账款债权后，如有剩余款项，应返还给应收账款债权人。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (99, '保理合同', 14, '无追索权保理的保理人权利和义务 ：在无追索权保理中，保理人自行承担应收账款的坏账风险，取得超过保理融资款本息和相关费用的部分，无需向应收账款债权人返还。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (100, '保理合同', 15, '多个保理合同的权利优先顺序 ：如果应收账款债权人就同一应收账款订立多个保理合同，已登记的保理合同优先于未登记的取得应收账款；均已经登记的，按照登记时间的先后顺序取得应收账款；均未登记的，由最先到达应收账款债务人的转让通知中载明的保理人取得应收账款；既未登记也未通知的，按照保理融资款或者服务报酬的比例取得应收账款。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (101, '承揽合同', 1, '承揽人和定作人的名称或者姓名和住所 ：明确合同主体，确定双方的权利义务归属。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (102, '承揽合同', 2, '承揽的标的、数量、质量、报酬 ：详细描述承揽工作的具体内容、数量、质量标准和报酬金额。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (103, '承揽合同', 3, '承揽方式 ：明确承揽人完成工作的方式，包括使用自己的设备、技术和劳力等。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (104, '承揽合同', 4, '材料的提供 ：确定材料由承揽人提供还是定作人提供。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (105, '承揽合同', 5, '履行期限 ：明确承揽人完成工作的时间要求。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (106, '承揽合同', 6, '验收标准和方法 ：规定验收工作的标准和方法，确保工作成果符合定作人的要求。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (107, '承揽合同', 7, '承揽人完成主要工作的要求 ：承揽人应以自己的设备、技术和劳力完成主要工作，除非另有约定。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (108, '承揽合同', 8, '承揽人将主要工作交由第三人完成的责任 ：承揽人将主要工作交由第三人完成时，应对该第三人完成的工作成果负责；未经定作人同意的，定作人可解除合同。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (109, '承揽合同', 9, '辅助工作交由第三人完成的规定 ：承揽人可将辅助工作交由第三人完成，但仍需对该第三人完成的工作成果负责。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (110, '承揽合同', 10, '材料选用和检验 ：承揽人提供材料时，应按约定选用材料并接受定作人检验；定作人提供材料时，承揽人应及时检验并通知定作人更换不符合要求的材料。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (111, '承揽合同', 11, '图纸或技术要求的合理性 ：承揽人发现定作人提供的图纸或技术要求不合理时，应及时通知定作人。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (112, '承揽合同', 12, '中途变更工作要求的责任 ：定作人中途变更工作要求导致承揽人损失的，应赔偿损失。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (113, '承揽合同', 13, '协助义务 ：承揽工作需要定作人协助的，定作人有协助的义务；未履行协助义务致使工作不能完成的，承揽人可催告并顺延履行期限，逾期不履行的，承揽人可解除合同。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (114, '承揽合同', 14, '监督检验 ：承揽人在工作期间应接受定作人必要的监督检验，但定作人不得妨碍承揽人的正常工作。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (115, '承揽合同', 15, '交付工作成果和验收 ：承揽人完成工作后，应向定作人交付工作成果并提交必要的技术资料和质量证明，定作人应进行验收。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (116, '承揽合同', 16, '质量不符合要求的违约责任 ：承揽人交付的工作成果不符合质量要求的，定作人可合理选择请求承揽人承担修理、重作、减少报酬、赔偿损失等责任。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (117, '承揽合同', 17, '报酬的支付期限 ：定作人应按照约定的期限支付报酬；未约定或约定不明确的，应在承揽人交付工作成果时支付。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (118, '承揽合同', 18, '留置权或拒绝交付的权利 ：定作人未支付报酬或材料费等价款的，承揽人对完成的工作成果享有留置权或有权拒绝交付，除非另有约定。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (119, '承揽合同', 19, '保管责任 ：承揽人应妥善保管定作人提供的材料及完成的工作成果，因保管不善造成毁损、灭失的，应承担赔偿责任。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (120, '承揽合同', 20, '保密义务 ：承揽人应按照定作人的要求保守秘密，未经许可不得留存复制品或技术资料。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (121, '承揽合同', 21, '共同承揽人的连带责任 ：共同承揽人对定作人承担连带责任，除非另有约定。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (122, '承揽合同', 22, '定作人随时解除合同的权利 ：定作人在承揽人完成工作前可随时解除合同，但造成承揽人损失的，应赔偿损失。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (123, '建设工程合同', 1, '合同主体（发包人和承包人的名称或者姓名和住所） ：明确合同主体，确定双方的权利义务归属。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (124, '建设工程合同', 2, '合同类型（工程勘察、设计、施工合同） ：建设工程合同涵盖工程勘察、设计、施工等多个阶段，需明确具体合同类型。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (125, '建设工程合同', 3, '招标投标活动的法律要求 ：建设工程的招标投标活动应遵循相关法律规定，确保公开、公平、公正进行。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (126, '建设工程合同', 4, '发包方式 ：发包人可与总承包人订立合同，或分别与勘察人、设计人、施工人订立合同，但不得将应由一个承包人完成的工程支解发包。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (127, '建设工程合同', 5, '分包规定 ：承包人经发包人同意可将部分工作交由第三人完成，第三人与承包人承担连带责任；禁止转包和违法分包，主体结构施工必须由承包人自行完成。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (128, '建设工程合同', 6, '国家重大建设工程合同的订立依据 ：国家重大建设工程合同应按照国家规定的程序和批准的投资计划、可行性研究报告等文件订立。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (129, '建设工程合同', 7, '合同无效时的处理 ：合同无效但工程验收合格的，可参照合同约定折价补偿承包人；工程验收不合格的，按情形分别处理，修复合格的发包人可请求承包人承担修复费用，修复不合格的承包人无权请求折价补偿，发包人有过错的应承担责任。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (130, '建设工程合同', 8, '勘察、设计合同的内容 ：包括提交基础资料和概预算文件的期限、质量要求、费用及其他协作条件等。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (131, '建设工程合同', 9, '施工合同的内容 ：涵盖工程范围、工期、中间交工工程的开工和竣工时间、工程质量、工程造价、技术资料交付时间、材料和设备供应责任、拨款和结算、竣工验收、质量保修范围和保证期、相互协作等条款。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (132, '建设工程合同', 10, '监理合同 ：建设工程实行监理的，发包人应与监理人订立书面委托监理合同，权利义务及法律责任依照委托合同及其他相关规定。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (133, '建设工程合同', 11, '发包人的检查权 ：发包人在不妨碍承包人正常作业的情况下，可随时检查作业进度和质量。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (134, '建设工程合同', 12, '隐蔽工程的检查 ：隐蔽工程隐蔽前，承包人应通知发包人检查，发包人未及时检查的，承包人可顺延工期并请求赔偿损失。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (135, '建设工程合同', 13, '工程验收 ：建设工程竣工后，发包人应依据施工图纸、说明书、施工验收规范和质量检验标准及时验收；验收合格的，发包人应支付价款并接收工程；未经验收或验收不合格的，不得交付使用。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (136, '建设工程合同', 14, '质量不符合要求的责任 ：勘察、设计质量不符要求或拖延工期造成损失的，勘察人、设计人应继续完善工作、减收或免收费用并赔偿损失；施工原因导致质量不符约定的，发包人可请求施工人在合理期限内无偿修理、返工或改建，造成逾期交付的，施工人应承担违约责任；因承包人原因导致工程在合理使用期限内造成人身和财产损害的，承包人应承担赔偿责任。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (137, '建设工程合同', 15, '发包人未履行义务的责任 ：发包人未按约定提供原材料、设备、场地、资金、技术资料的，承包人可顺延工期并请求赔偿损失；因发包人原因导致工程中途停建、缓建的，发包人应采取弥补措施并赔偿承包人损失；因发包人变更计划、提供资料不准确或未按期限提供勘察、设计工作条件导致勘察、设计返工、停工或修改设计的，发包人应增付费用。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (138, '建设工程合同', 16, '合同解除 ：承包人转包、违法分包的，发包人可解除合同；发包人未履行协助义务致使承包人无法施工的，经催告后在合理期限内仍未履行的，承包人可解除合同；合同解除后，已完工程质量合格的，发包人应支付相应价款，质量不合格的参照相关法律规定处理。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (139, '建设工程合同', 17, '发包人未支付价款的后果 ：发包人未按约定支付价款的，承包人可催告发包人在合理期限内支付；逾期不支付的，承包人可与发包人协议将工程折价或请求法院拍卖，建设工程价款就该工程折价或拍卖的价款优先受偿。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (140, '客运合同', 1, '运输合同的定义 ：运输合同是承运人将旅客或货物从起运地点运输到约定地点，旅客、托运人或收货人支付票款或运输费用的合同。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (141, '客运合同', 2, '公共运输承运人的义务 ：从事公共运输的承运人不得拒绝旅客、托运人通常、合理的运输要求。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (142, '客运合同', 3, '承运人的安全运输义务 ：承运人应在约定期限或合理期限内将旅客、货物安全运输到约定地点。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (143, '客运合同', 4, '运输路线 ：承运人应按照约定或通常的运输路线将旅客、货物运输到约定地点。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (144, '客运合同', 5, '支付票款或运输费用 ：旅客、托运人或收货人应当支付票款或运输费用。承运人未按约定路线或通常路线运输而增加票款或运输费用的，旅客、托运人或收货人可拒绝支付增加部分的费用。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (145, '客运合同', 6, '客运合同的成立 ：客运合同自承运人向旅客出具客票时成立，但当事人另有约定或另有交易习惯的除外。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (146, '客运合同', 7, '旅客的乘坐义务 ：旅客应按照有效客票记载的时间、班次和座位号乘坐。无票乘坐、超程乘坐、越级乘坐或持不符合减价条件的优惠客票乘坐的，旅客应补交票款，承运人可按规定加收票款；旅客不支付票款的，承运人可拒绝运输。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (147, '客运合同', 8, '实名制客运合同的客票丢失 ：实名制客运合同的旅客丢失客票的，可请求承运人挂失补办，承运人不得再次收取票款和其他不合理费用。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (148, '客运合同', 9, '旅客的退票或变更手续 ：旅客因自身原因不能按客票记载时间乘坐的，应在约定期限内办理退票或变更手续；逾期办理的，承运人可不退票款，并不再承担运输义务。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (149, '客运合同', 10, '旅客行李携带要求 ：旅客随身携带行李应符合约定的限量和品类要求；超过限量或违反品类要求携带行李的，应办理托运手续。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (150, '客运合同', 11, '禁止携带危险物品 ：旅客不得随身携带或在行李中夹带易燃、易爆、有毒、有腐蚀性、有放射性以及可能危及运输工具上人身和财产安全的危险物品或违禁物品。违反此规定的，承运人可将危险物品或违禁物品卸下、销毁或送交有关部门；旅客坚持携带或夹带的，承运人应拒绝运输。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (151, '客运合同', 12, '承运人的安全运输义务和旅客的协助义务 ：承运人应严格履行安全运输义务，及时告知旅客安全运输应注意的事项；旅客对承运人为安全运输所作的合理安排应积极协助和配合。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (152, '客运合同', 13, '承运人的迟延运输责任 ：承运人迟延运输或有其他不能正常运输情形的，应及时告知和提醒旅客，采取必要安置措施，并根据旅客要求安排改乘其他班次或退票；造成旅客损失的，承运人应承担赔偿责任，但不可归责于承运人的除外。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (153, '客运合同', 14, '服务标准变更的处理 ：承运人擅自降低服务标准的，应根据旅客请求退票或减收票款；提高服务标准的，不得加收票款。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (154, '客运合同', 15, '承运人的救助义务 ：承运人在运输过程中应尽力救助患有急病、分娩、遇险的旅客。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (155, '客运合同', 16, '承运人对旅客伤亡的赔偿责任 ：承运人应对运输过程中旅客的伤亡承担赔偿责任，但伤亡是旅客自身健康原因造成的或承运人证明是旅客故意、重大过失造成的除外。该规定适用于按规定免票、持优待票或经承运人许可搭乘的无票旅客。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (156, '客运合同', 17, '承运人对旅客携带物品毁损、灭失的责任 ：在运输过程中，旅客随身携带物品毁损、灭失，承运人有过错的，应承担赔偿责任；旅客托运的行李毁损、灭失的，适用货物运输的有关规定。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (157, '货运合同', 1, '托运人提供必要信息义务 ：托运人办理货物运输时，需向承运人准确表明收货人信息、货物名称、性质、重量、数量、收货地点等必要情况；因申报不实或遗漏造成承运人损失的，托运人应承担赔偿责任。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (158, '货运合同', 2, '托运人办理手续义务 ：货物运输需办理审批、检验等手续的，托运人应提交相关文件。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (159, '货运合同', 3, '货物包装要求 ：托运人应按约定方式包装货物', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (160, '货运合同', 4, '危险物品运输要求 ：托运人托运危险物品应按国家规定妥善包装、标记、标识，并提供书面材料；违反规定时，承运人可拒绝运输或采取措施避免损失，费用由托运人承担。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (161, '货运合同', 5, '托运人对运输的干预权利 ：在承运人交付货物前，托运人可要求中止运输、返还货物、变更到达地或更换收货人，但需赔偿承运人因此遭受的损失。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (162, '货运合同', 6, '货物到达通知与提货 ：货物到达后，承运人知悉收货人时应及时通知提货，收货人应按时提货，逾期则支付保管费等费用。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (163, '货运合同', 7, '货物检验 ：收货人提货时应在约定期限或合理期限内检验货物，未检验或未提异议视为承运人按运输单证记载交付的初步证据。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (164, '货运合同', 8, '承运人赔偿责任 ：承运人对运输中货物毁损、灭失承担赔偿责任，但不可抗力、货物自然属性或合理损耗、托运人或收货人过错导致的除外。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (165, '货运合同', 9, '赔偿额计算 ：货物毁损、灭失赔偿额有约定从约定，无约定或不明时按交付或应交付时货物到达地市场价格计算，法律、行政法规另有规定的依其规定。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (166, '货运合同', 10, '联运责任 ：两个以上承运人以同一运输方式联运的，订立合同的承运人对全程运输负责；损失发生在特定区段的，订立合同的承运人与该区段承运人承担连带责任。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (167, '货运合同', 11, '不可抗力灭失处理 ：货物运输中因不可抗力灭失，未收取运费的，承运人不得要求支付；已收取的，托运人可要求返还，法律另有规定除外。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (168, '货运合同', 12, '承运人留置权 ：托运人或收货人不支付运费、保管费等费用时，承运人对货物享有留置权，除非另有约定。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (169, '货运合同', 13, '承运人提存货物权利 ：收货人不明或无正当理由拒绝受领货物时，承运人可依法提存货物。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (170, '多式联运合同', 1, '多式联运经营人的责任与权利 ：多式联运经营人负责履行或组织履行多式联运合同，对全程运输享有承运人的权利，承担承运人的义务。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (171, '多式联运合同', 2, '各区段承运人之间的责任约定 ：多式联运经营人可与各区段承运人就各区段运输约定相互之间的责任，但该约定不影响多式联运经营人对全程运输承担的义务。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (172, '多式联运合同', 3, '多式联运单据的签发 ：多式联运经营人收到托运人交付的货物时，应签发多式联运单据。根据托运人要求，单据可以是可转让或不可转让的。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (173, '多式联运合同', 4, '托运人过错导致的赔偿责任 ：因托运人过错造成多式联运经营人损失的，即使托运人已转让多式联运单据，仍需承担赔偿责任。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (174, '多式联运合同', 5, '货物毁损、灭失的责任确定 ：货物毁损、灭失发生于某一运输区段的，多式联运经营人的赔偿责任和限额适用该区段运输方式的法律规定；若无法确定发生区段，则依照本章规定承担责任。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (175, '技术合同一般规定', 1, '订立技术合同的目的 ：应有利于知识产权保护和科技进步，促进科技成果的研发、转化、应用和推广。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (176, '技术合同一般规定', 2, '项目名称 ：', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (177, '技术合同一般规定', 3, '标的的内容、范围和要求 ：', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (178, '技术合同一般规定', 4, '履行计划、地点和方式 ：', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (179, '技术合同一般规定', 5, '技术信息和资料的保密 ：', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (180, '技术合同一般规定', 6, '技术成果的归属和收益分配办法 ：', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (181, '技术合同一般规定', 7, '验收标准和方法 ：', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (182, '技术合同一般规定', 8, '名词和术语的解释 ：', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (183, '技术合同一般规定', 9, '技术文档作为合同组成部分 ：与履行合同有关的技术背景资料、可行性论证报告、技术评价报告、项目任务书、计划书、技术标准、规范、原始设计文件、工艺文件等，可依当事人约定作为合同组成部分。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (184, '技术合同一般规定', 10, '专利相关事项的约定 ：技术合同涉及专利的，应注明发明创造的名称、专利申请人、专利权人、申请日期、申请号、专利号及专利权的有效期限。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (185, '技术合同一般规定', 11, '价款、报酬或使用费的支付方式 ：由当事人约定，可采取一次总算、一次总付，或一次总算、分期支付，也可采取提成支付或提成支付附加预付入门费的方式。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (186, '技术合同一般规定', 12, '提成支付的具体方式 ：按产品价格、实施专利和使用技术秘密后的新增产值、利润或产品销售额的一定比例提成，比例可固定、逐年递增或递减，当事人还可约定查阅会计账目的办法。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (187, '技术合同一般规定', 13, '职务技术成果的权利归属和合同订立 ：职务技术成果的使用权、转让权属于法人或非法人组织，其可就该项职务技术成果订立技术合同；转让时，成果完成人有优先受让权。职务技术成果是指执行法人或非法人组织工作任务，或主要利用其物质技术条件完成的技术成果。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (188, '技术合同一般规定', 14, '非职务技术成果的权利归属和合同订立 ：非职务技术成果的使用权、转让权属于完成技术成果的个人，个人可就其订立技术合同。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (189, '技术合同一般规定', 15, '技术成果完成者的权利 ：完成技术成果的个人有权在相关文件上写明自己是完成者，并取得荣誉证书和奖励。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (190, '技术合同一般规定', 16, '技术合同的有效性 ：非法垄断技术或侵害他人技术成果的技术合同无效。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (191, '技术开发合同', 1, '项目名称 ：', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (192, '技术开发合同', 2, '标的的内容、范围和要求 ：', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (193, '技术开发合同', 3, '履行计划、地点和方式 ：', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (194, '技术开发合同', 4, '技术信息和资料的保密 ：', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (195, '技术开发合同', 5, '技术成果的归属和收益分配办法 ：', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (196, '技术开发合同', 6, '验收标准和方法 ：', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (197, '技术开发合同', 7, '名词和术语的解释 ：', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (198, '技术开发合同', 8, '技术文档作为合同组成部分 ：与履行合同有关的技术背景资料、可行性论证报告、技术评价报告、项目任务书、计划书、技术标准、规范、原始设计文件、工艺文件等，可依当事人约定作为合同组成部分。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (199, '技术开发合同', 9, '专利相关事项的约定 ：技术合同涉及专利的，应注明发明创造的名称、专利申请人、专利权人、申请日期、申请号、专利号及专利权的有效期限。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (200, '技术开发合同', 10, '价款、报酬或使用费的支付方式 ：由当事人约定，可采取一次总算、一次总付，或一次总算、分期支付，也可采取提成支付或提成支付附加预付入门费的方式。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (201, '技术开发合同', 11, '提成支付的具体方式 ：按产品价格、实施专利和使用技术秘密后的新增产值、利润或产品销售额的一定比例提成，比例可固定、逐年递增或递减，当事人还可约定查阅会计账目的办法。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (202, '技术开发合同', 12, '职务技术成果的权利归属和合同订立 ：职务技术成果的使用权、转让权属于法人或非法人组织，其可就该项职务技术成果订立技术合同；转让时，成果完成人有优先受让权。职务技术成果是指执行法人或非法人组织工作任务，或主要利用其物质技术条件完成的技术成果。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (203, '技术开发合同', 13, '非职务技术成果的权利归属和合同订立 ：非职务技术成果的使用权、转让权属于完成技术成果的个人，个人可就其订立技术合同。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (204, '技术开发合同', 14, '技术成果完成者的权利 ：完成技术成果的个人有权在相关文件上写明自己是完成者，并取得荣誉证书和奖励。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (205, '技术开发合同', 15, '技术合同的有效性 ：非法垄断技术或侵害他人技术成果的技术合同无效。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (206, '技术开发合同', 16, '技术开发合同的定义 ：技术开发合同是当事人之间就新技术、新产品、新工艺、新品种或者新材料及其系统的研究开发所订立的合同。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (207, '技术开发合同', 17, '技术开发合同的类型 ：包括委托开发合同和合作开发合同。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (208, '技术开发合同', 18, '委托开发合同委托人的义务 ：按照约定支付研究开发经费和报酬，提供技术资料，提出研究开发要求，完成协作事项，接受研究开发成果。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (209, '技术开发合同', 19, '委托开发合同研究开发人的义务 ：按照约定制定和实施研究开发计划，合理使用研究开发经费，按期完成研究开发工作，交付研究开发成果，提供有关技术资料和必要技术指导，帮助委托人掌握成果。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (210, '技术开发合同', 20, '违约责任 ：当事人违反约定造成研究开发工作停滞、延误或失败的，应承担违约责任。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (211, '技术开发合同', 21, '合作开发合同当事人的义务 ：按照约定进行投资，包括以技术投资，分工参与研究开发工作，协作配合研究开发工作。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (212, '技术开发合同', 22, '合作开发合同违约责任 ：当事人违反约定造成研究开发工作停滞、延误或失败的，应承担违约责任。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (213, '技术开发合同', 23, '技术公开致合同解除 ：作为合同标的的技术已由他人公开，致使合同履行无意义的，当事人可解除合同。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (214, '技术开发合同', 24, '风险分担 ：合同履行过程中因不可克服的技术困难导致失败或部分失败的风险由当事人约定；未约定或约定不明的，依据《民法典》第510条仍不能确定的，风险由当事人合理分担。当事人发现可能致失败情形时，应及时通知另一方并采取措施减少损失；未及时通知并采取措施，致损失扩大的，应承担扩大的损失责任。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (215, '技术开发合同', 25, '委托开发的专利申请权 ：除法律另有规定或当事人另有约定外，委托开发完成的发明创造的专利申请权属于研究开发人。研究开发人取得专利权的，委托人可依法实施该专利。研究开发人转让专利申请权的，委托人有优先受让权。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (216, '技术开发合同', 26, '合作开发的专利申请权 ：合作开发完成的发明创造的专利申请权属于合作开发的当事人共有。当事人转让其共有的专利申请权的，其他各方有优先受让权。一方声明放弃专利申请权的，可由另一方单独申请或由其他各方共同申请，取得专利权的，放弃申请权的一方可免费实施该专利。一方不同意申请专利的，其他各方不得申请。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (217, '技术开发合同', 27, '技术秘密成果的权利分配 ：委托开发或合作开发完成的技术秘密成果的使用权、转让权及收益分配办法由当事人约定；未约定或约定不明的，依据《民法典》第510条仍不能确定的，在未被授予专利权前，当事人均有使用和转让的权利。委托开发的，研究开发人在向委托人交付成果前不得将成果转让给第三人。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (218, '技术咨询合同', 1, '技术咨询合同委托人的义务 ：委托人应按约定阐明咨询问题，提供技术背景材料及有关技术资料，接受受托人的工作成果，并支付报酬。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (219, '技术咨询合同', 2, '技术咨询合同受托人的义务 ：受托人应按约定的期限完成咨询报告或解答问题，提出的咨询报告应达到约定的要求。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (220, '技术咨询合同', 3, '委托人未履行义务的后果 ：技术咨询合同的委托人未按约定提供必要资料，影响工作进度和质量，不接受或逾期接受工作成果的，已支付的报酬不得追回，未支付的报酬仍需支付。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (221, '技术咨询合同', 4, '受托人未履行义务的后果 ：技术咨询合同的受托人未按期提出咨询报告或提出的报告不符合约定的，应承担减收或免收报酬等违约责任。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (222, '技术咨询合同', 5, '决策风险承担 ：委托人按照受托人符合约定要求的咨询报告和意见作出决策所造成的损失，由委托人承担，除非另有约定。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (223, '技术咨询合同', 6, '技术服务合同委托人的义务 ：委托人应按约定提供工作条件，完成配合事项，接受工作成果并支付报酬。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (224, '技术咨询合同', 7, '技术服务合同受托人的义务 ：受托人应按约定完成服务项目，解决技术问题，保证工作质量，并传授解决技术问题的知识。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (225, '技术咨询合同', 8, '技术服务合同违约责任 ：委托人不履行合同义务或履行义务不符合约定，影响工作进度和质量，不接受或逾期接受工作成果的，已支付的报酬不得追回，未支付的报酬仍需支付；受托人未按约定完成服务工作的，应承担免收报酬等违约责任。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (226, '技术咨询合同', 9, '新成果归属 ：在技术咨询合同和技术服务合同履行过程中，受托人利用委托人提供的技术资料和工作条件完成的新技术成果，属于受托人；委托人利用受托人的工作成果完成的新技术成果，属于委托人，另有约定的除外。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (227, '技术咨询合同', 10, '费用负担 ：若技术咨询合同和技术服务合同未明确约定受托人正常开展工作所需费用的负担方，则该费用由受托人承担。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (228, '技术咨询合同', 11, '特殊合同的规定 ：法律、行政法规对技术中介合同、技术培训合同有特别规定的，依照其规定。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (229, '技术服务合同', 1, '技术咨询合同委托人的义务 ：委托人应按约定阐明咨询问题，提供技术背景材料及有关技术资料，接受受托人的工作成果，并支付报酬。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (230, '技术服务合同', 2, '技术咨询合同受托人的义务 ：受托人应按约定的期限完成咨询报告或解答问题，提出的咨询报告应达到约定的要求。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (231, '技术服务合同', 3, '委托人未履行义务的后果 ：技术咨询合同的委托人未按约定提供必要资料，影响工作进度和质量，不接受或逾期接受工作成果的，已支付的报酬不得追回，未支付的报酬仍需支付。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (232, '技术服务合同', 4, '受托人未履行义务的后果 ：技术咨询合同的受托人未按期提出咨询报告或提出的报告不符合约定的，应承担减收或免收报酬等违约责任。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (233, '技术服务合同', 5, '决策风险承担 ：委托人按照受托人符合约定要求的咨询报告和意见作出决策所造成的损失，由委托人承担，除非另有约定。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (234, '技术服务合同', 6, '技术服务合同委托人的义务 ：委托人应按约定提供工作条件，完成配合事项，接受工作成果并支付报酬。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (235, '技术服务合同', 7, '技术服务合同受托人的义务 ：受托人应按约定完成服务项目，解决技术问题，保证工作质量，并传授解决技术问题的知识。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (236, '技术服务合同', 8, '技术服务合同违约责任 ：委托人不履行合同义务或履行义务不符合约定，影响工作进度和质量，不接受或逾期接受工作成果的，已支付的报酬不得追回，未支付的报酬仍需支付；受托人未按约定完成服务工作的，应承担免收报酬等违约责任。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (237, '技术服务合同', 9, '新成果归属 ：在技术咨询合同和技术服务合同履行过程中，受托人利用委托人提供的技术资料和工作条件完成的新技术成果，属于受托人；委托人利用受托人的工作成果完成的新技术成果，属于委托人，另有约定的除外。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (238, '技术服务合同', 10, '费用负担 ：若技术咨询合同和技术服务合同未明确约定受托人正常开展工作所需费用的负担方，则该费用由受托人承担。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (239, '技术服务合同', 11, '特殊合同的规定 ：法律、行政法规对技术中介合同、技术培训合同有特别规定的，依照其规定。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (240, '保管合同', 1, '合同主体 ：明确保管人和寄存人的名称或者姓名和住所。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (241, '保管合同', 2, '保管物交付 ：合同自保管物交付时成立，除非另有约定。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (242, '保管合同', 3, '保管凭证 ：寄存人交付保管物时，保管人应出具凭证，除非交易习惯另有规定。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (243, '保管合同', 4, '妥善保管义务 ：保管人需妥善保管保管物，按约定方式或场所进行保管。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (244, '保管合同', 5, '保管物瑕疵告知 ：寄存人交付有瑕疵或需特殊保管的保管物时，应告知保管人相关情况。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (245, '保管合同', 6, '保管物转交限制 ：保管人不得擅自将保管物转交第三人保管，否则需承担赔偿责任。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (246, '保管合同', 7, '保管物使用限制 ：保管人不得使用或许可第三人使用保管物，除非另有约定。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (247, '保管合同', 8, '第三人主张权利的处理 ：第三人对保管物主张权利时，保管人应及时通知寄存人，并履行返还义务。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (248, '保管合同', 9, '保管人责任 ：因保管人保管不善导致保管物毁损、灭失的，应承担赔偿责任；无偿保管人若无故意或重大过失则不承担责任。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (249, '保管合同', 10, '贵重物品声明 ：寄存人寄存贵重物品时应声明，未声明的按一般物品赔偿。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (250, '保管合同', 11, '领取保管物 ：寄存人可随时领取保管物，保管人不得无故拒绝。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (251, '保管合同', 12, '保管期限 ：明确约定保管期限，若未约定或约定不明，双方可随时请求领取保管物。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (252, '保管合同', 13, '保管物返还 ：保管期限届满或寄存人提前领取时，保管人应返还保管物及孳息。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (253, '保管合同', 14, '货币及可替代物的特殊规定 ：保管货币时可返还同种类、数量的货币，其他可替代物按约定返还。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (254, '保管合同', 15, '保管费支付 ：有偿保管合同中，寄存人应按约定支付保管费；未约定或约定不明确时，在领取保管物时支付。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (255, '保管合同', 16, '未支付费用的后果 ：未支付保管费或其他费用的，保管人对保管物享有留置权，除非另有约定。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (256, '仓储合同', 1, '合同主体 ：明确保管人和存货人的名称或者姓名和住所。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (257, '仓储合同', 2, '合同成立时间 ：仓储合同自保管人和存货人意思表示一致时成立。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (258, '仓储合同', 3, '危险物品储存要求 ：储存危险物品或易变质物品时，存货人需说明物品性质并提供资料，保管人需具备相应保管条件。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (259, '仓储合同', 4, '物品验收义务 ：保管人应按约定对入库仓储物进行验收，发现问题及时通知存货人，否则发生不符情况需承担责任。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (260, '仓储合同', 5, '仓单出具及内容 ：保管人需出具仓单、入库单等凭证，仓单应包括存货人信息、仓储物详情、损耗标准、储存场所及期限、仓储费、保险情况等。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (261, '仓储合同', 6, '仓单的转让 ：存货人或仓单持有人可在仓单上背书并经保管人签章后，转让提取仓储物的权利。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (262, '仓储合同', 7, '检查提取样品权利 ：保管人应同意存货人或仓单持有人检查仓储物或提取样品。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (263, '仓储合同', 8, '物品变质或损坏的处理 ：保管人发现仓储物变质或损坏时，应及时通知相关人员；情况紧急时可自行处置，但事后需及时通知。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (264, '仓储合同', 9, '储存期限约定 ：明确储存期限，未约定或约定不明时，双方可随时要求提取仓储物，但需给予必要准备时间。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (265, '仓储合同', 10, '提取仓储物及费用 ：储存期限届满，存货人或仓单持有人应凭单据提取仓储物，逾期提取加收仓储费，提前提取不减收。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (266, '仓储合同', 11, '未提取仓储物的处理 ：保管人可催告提取，逾期不提可提存仓储物。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (267, '仓储合同', 12, '保管人责任 ：因保管不善导致仓储物毁损、灭失的，保管人承担赔偿责任；因物品自然性质、包装问题或超过储存期造成损失的，保管人不承担责任。', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (268, '物业服务合同', 1, '物业服务人和业主的名称或者姓名和住所 ：明确合同主体及服务对象。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (269, '物业服务合同', 2, '服务事项、服务质量、服务费用的标准和收取办法、维修资金的使用、服务用房的管理和使用、服务期限、服务交接等 ：规定物业服务的核心内容及双方主要权利义务。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (270, '物业服务合同', 3, '物业的管理方式及标准 ：保障物业服务质量及业主权益。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (271, '物业服务合同', 4, '违约责任 ：', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (272, '物业服务合同', 5, '解决争议的方法 ：', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (273, '行纪合同', 1, '行纪人和委托人的名称或者姓名和住所 ：确定合同主体及责任承担。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (274, '行纪合同', 2, '委托物的名称、数量、质量、价格等 ：明确行纪事务涉及的标的物情况。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (275, '行纪合同', 3, '行纪事务的处理方式及要求 ：确保行纪人按委托要求处理事务。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (276, '行纪合同', 4, '行纪报酬及支付方式 ：', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (277, '行纪合同', 5, '违约责任 ：', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (278, '行纪合同', 6, '解决争议的方法 ：', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (279, '中介合同', 1, '中介人和委托人的名称或者姓名和住所 ：确定合同主体及责任归属。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (280, '中介合同', 2, '中介服务的内容及范围 ：明确中介人需提供的具体服务。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (281, '中介合同', 3, '中介服务的方式及期限 ：保障中介服务的有效进行。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (282, '中介合同', 4, '中介报酬及支付方式 ：', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (283, '中介合同', 5, '违约责任 ：', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (284, '中介合同', 6, '解决争议的方法 ：', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (285, '合伙合同', 1, '合伙人的名称或者姓名和住所 ：确定合伙主体及权利义务承担。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (286, '合伙合同', 2, '合伙的宗旨、合伙经营项目和范围 ：明确合伙的核心目标及业务领域。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (287, '合伙合同', 3, '合伙人的出资方式、数额和缴付期限 ：保障合伙资金或资源的投入。', '高风险');
INSERT INTO `constract_rule_cfg` VALUES (288, '合伙合同', 4, '利润分配和亏损分担 ：涉及合伙人利益分配及风险承担。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (289, '合伙合同', 5, '合伙事务的执行方式和决策机制 ：确保合伙事务的顺利开展。', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (290, '合伙合同', 6, '违约责任 ：', '中风险');
INSERT INTO `constract_rule_cfg` VALUES (291, '合伙合同', 7, '解决争议的方法 ：', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (997, '测试合同', 9, '测试测试', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (998, '测试合同', 9, '测试测试', '低风险');
INSERT INTO `constract_rule_cfg` VALUES (999, '测试合同', 9, '测试测试', '低风险');

-- ----------------------------
-- Table structure for customer
-- ----------------------------
DROP TABLE IF EXISTS `customer`;
CREATE TABLE `customer`  (
  `customer_id` bigint NULL DEFAULT NULL,
  `customer_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `customer_manager_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `customer_manager_account` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of customer
-- ----------------------------
INSERT INTO `customer` VALUES (6666, 'zs', '张三', '电脑电脑');

-- ----------------------------
-- Table structure for notificationtest
-- ----------------------------
DROP TABLE IF EXISTS `notificationtest`;
CREATE TABLE `notificationtest`  (
  `id` int NOT NULL COMMENT '用户ID',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '标题',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '内容',
  `category` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '菜单',
  `status` enum('UNREAD','READ') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '状态',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '通知公告表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of notificationtest
-- ----------------------------

SET FOREIGN_KEY_CHECKS = 1;

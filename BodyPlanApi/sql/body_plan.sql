/*
 Navicat Premium Dump SQL

 Source Server         : mysql
 Source Server Type    : MySQL
 Source Server Version : 80042 (8.0.42)
 Source Host           : localhost:3306
 Source Schema         : body_plan

 Target Server Type    : MySQL
 Target Server Version : 80042 (8.0.42)
 File Encoding         : 65001

 Date: 20/11/2026 23:45:03
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for body_data
-- ----------------------------
DROP TABLE IF EXISTS `body_data`;
CREATE TABLE `body_data`  (
  `id` bigint NOT NULL COMMENT '主键',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `height_cm` decimal(5, 1) NULL DEFAULT NULL COMMENT '身高（cm）',
  `weight_kg` decimal(5, 1) NULL DEFAULT NULL COMMENT '体重（kg）',
  `bmi` decimal(4, 1) NULL DEFAULT NULL COMMENT 'BMI',
  `body_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '身体类型',
  `score` int NULL DEFAULT NULL COMMENT '身体评分 0-100（复测时重新计算）',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `recorded_at` datetime NOT NULL COMMENT '记录时间（复测时间）',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `deleted` tinyint NOT NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_body_data_user_time`(`user_id` ASC, `recorded_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '身体数据记录（含复测）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of body_data
-- ----------------------------
INSERT INTO `body_data` VALUES (5001, 2, 175.0, 78.0, 25.5, 'APPLE', 62, '首次建档数据', '2026-07-01 09:00:00', '2026-09-16 20:56:13', 0);
INSERT INTO `body_data` VALUES (5002, 2, 175.0, 76.5, 25.0, 'APPLE', 68, '两周后复测', '2026-07-15 09:00:00', '2026-09-16 20:56:13', 0);
INSERT INTO `body_data` VALUES (5003, 3, 163.0, 52.0, 19.6, 'PEAR', 74, '首次建档数据', '2026-07-05 20:00:00', '2026-09-16 20:56:13', 0);
INSERT INTO `body_data` VALUES (941003, 940002, 175.0, 70.0, 22.9, 'STRAIGHT', 80, '新功能演示档案', '2026-11-15 04:07:15', '2026-11-15 04:07:15', 0);
INSERT INTO `body_data` VALUES (2100264979314884611, 2100264976882188290, 175.0, 78.0, 25.5, 'APPLE', 86, '建档数据', '2026-09-17 00:46:07', '2026-09-17 00:46:06', 0);
INSERT INTO `body_data` VALUES (2100264979763675138, 2100264976882188290, 175.0, 76.5, 25.0, 'APPLE', 89, '两周后复测', '2026-09-17 00:46:07', '2026-09-17 00:46:06', 0);
INSERT INTO `body_data` VALUES (2100267912957902850, 2100267910680395777, 175.0, 78.0, 25.5, 'APPLE', 86, '建档数据', '2026-09-17 00:57:46', '2026-09-17 00:57:46', 0);
INSERT INTO `body_data` VALUES (2100270103303041026, 2100270099523973122, 175.0, 78.0, 25.5, 'APPLE', 86, '建档数据', '2026-09-17 01:06:28', '2026-09-17 01:06:28', 0);
INSERT INTO `body_data` VALUES (2108204660006424577, 2108204657347235841, 172.0, 80.0, 27.0, 'APPLE', 78, '档案更新', '2026-10-08 22:35:34', '2026-10-08 22:35:34', 0);
INSERT INTO `body_data` VALUES (2108204660329385986, 2108204657347235841, 172.0, 78.5, 26.5, 'APPLE', 80, '实时核验复测', '2026-10-08 22:35:34', '2026-10-08 22:35:34', 0);

-- ----------------------------
-- Table structure for checkin_record
-- ----------------------------
DROP TABLE IF EXISTS `checkin_record`;
CREATE TABLE `checkin_record`  (
  `id` bigint NOT NULL COMMENT '主键',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `plan_id` bigint NULL DEFAULT NULL COMMENT '计划ID（自由训练可为空）',
  `plan_item_id` bigint NULL DEFAULT NULL COMMENT '计划明细ID（自由训练可为空）',
  `exercise_id` bigint NULL DEFAULT NULL COMMENT '具体运动ID',
  `exercise_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '打卡时运动名称快照',
  `training_date` date NOT NULL COMMENT '训练日期',
  `finished` tinyint NOT NULL DEFAULT 1 COMMENT '是否完成计划任务：1 是、0 否',
  `duration_min` int NULL DEFAULT NULL COMMENT '本次训练时长（分钟）',
  `feeling` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '训练感受：EASY / NORMAL / HARD',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `deleted` tinyint NOT NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_checkin_item_date`(`user_id` ASC, `plan_item_id` ASC, `training_date` ASC) USING BTREE,
  INDEX `idx_checkin_user_date`(`user_id` ASC, `training_date` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '每日打卡记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of checkin_record
-- ----------------------------
INSERT INTO `checkin_record` VALUES (2100210695114067970, 2, 2100210647387082753, 2100210647387082759, NULL, NULL, '2026-09-16', 1, 9, 'EASY', NULL, '2026-09-16 21:24:10', 0);
INSERT INTO `checkin_record` VALUES (2100210695369920513, 2, 2100210647387082753, 2100210647458385921, NULL, NULL, '2026-09-16', 1, NULL, 'EASY', NULL, '2026-09-16 21:10:24', 0);
INSERT INTO `checkin_record` VALUES (2100264980602535938, 2100264976882188290, 2100264980019527682, NULL, NULL, NULL, '2026-09-17', 1, 32, 'NORMAL', '冒烟测试打卡', '2026-09-17 00:46:07', 0);
INSERT INTO `checkin_record` VALUES (2100267917840072705, 2100267910680395777, 2100267915109580802, 2100267915235409927, NULL, NULL, '2026-09-18', 1, 30, 'NORMAL', NULL, '2026-09-17 00:57:47', 0);
INSERT INTO `checkin_record` VALUES (2100269229830844417, 2, 2100269228782268418, NULL, NULL, NULL, '2026-09-17', 1, NULL, 'EASY', '接口验证', '2026-09-17 01:03:00', 0);
INSERT INTO `checkin_record` VALUES (2100270105815429122, 2100270099523973122, 2100270104095764482, NULL, NULL, NULL, '2026-09-17', 1, NULL, 'EASY', '自由训练', '2026-09-17 01:06:29', 0);
INSERT INTO `checkin_record` VALUES (2108204662078410753, 2108204657347235841, 2108204660849479681, NULL, NULL, NULL, '2026-10-08', 1, 30, 'NORMAL', '实时核验打卡', '2026-10-08 22:35:35', 1);
INSERT INTO `checkin_record` VALUES (2120940345465266178, 2, 2120940255338061825, 2120940255665217538, NULL, NULL, '2026-11-13', 1, 30, 'NORMAL', NULL, '2026-11-13 02:02:38', 0);
INSERT INTO `checkin_record` VALUES (2120942449244266497, 2, 2120940255338061825, 2120940255665217539, NULL, NULL, '2026-11-13', 1, 50, 'EASY', NULL, '2026-11-13 02:11:00', 0);
INSERT INTO `checkin_record` VALUES (2120942937415114753, 2, 2120942824194072577, NULL, NULL, NULL, '2026-11-13', 1, 50, 'NORMAL', NULL, '2026-11-13 02:12:56', 0);

-- ----------------------------
-- Table structure for coach_student
-- ----------------------------
DROP TABLE IF EXISTS `coach_student`;
CREATE TABLE `coach_student`  (
  `student_id` bigint NOT NULL,
  `coach_id` bigint NOT NULL,
  `assigned_by` bigint NOT NULL,
  `assigned_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`student_id`) USING BTREE,
  INDEX `idx_coach_students`(`coach_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '当前教练学员关系' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of coach_student
-- ----------------------------
INSERT INTO `coach_student` VALUES (940002, 940001, 1, '2026-11-15 04:07:15');

-- ----------------------------
-- Table structure for diet_entry
-- ----------------------------
DROP TABLE IF EXISTS `diet_entry`;
CREATE TABLE `diet_entry`  (
  `id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `entry_date` date NOT NULL,
  `meal` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `food_id` bigint NOT NULL,
  `food_name` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `grams` decimal(9, 2) NOT NULL,
  `kcal` decimal(10, 2) NOT NULL,
  `protein` decimal(10, 2) NOT NULL,
  `fat` decimal(10, 2) NOT NULL,
  `carbohydrate` decimal(10, 2) NOT NULL,
  `fiber` decimal(10, 2) NULL DEFAULT NULL,
  `source` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_diet_user_date`(`user_id` ASC, `entry_date` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '饮食记录及营养快照' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of diet_entry
-- ----------------------------
INSERT INTO `diet_entry` VALUES (943001, 940002, '2026-11-15', 'BREAKFAST', 810002, '燕麦片（干）', 40.00, 151.60, 5.28, 2.60, 27.08, 4.04, '演示食谱 · 基础示例库：近似参考值，实际以包装为准', '2026-11-15 04:28:06');
INSERT INTO `diet_entry` VALUES (943002, 940002, '2026-11-15', 'BREAKFAST', 810005, '牛奶（全脂）', 250.00, 152.50, 8.00, 8.25, 12.00, 0.00, '演示食谱 · 基础示例库：近似参考值，实际以包装为准', '2026-11-15 04:28:06');
INSERT INTO `diet_entry` VALUES (943003, 940002, '2026-11-15', 'BREAKFAST', 810008, '香蕉（可食部）', 100.00, 89.00, 1.10, 0.30, 22.80, 2.60, '演示食谱 · 基础示例库：近似参考值，实际以包装为准', '2026-11-15 04:28:06');
INSERT INTO `diet_entry` VALUES (943004, 940002, '2026-11-15', 'LUNCH', 810001, '米饭（熟）', 150.00, 174.00, 3.90, 0.45, 38.85, 0.45, '演示食谱 · 基础示例库：近似参考值，实际以包装为准', '2026-11-15 04:28:06');
INSERT INTO `diet_entry` VALUES (943005, 940002, '2026-11-15', 'LUNCH', 810003, '鸡胸肉（熟、去皮）', 120.00, 198.00, 37.20, 4.32, 0.00, 0.00, '演示食谱 · 基础示例库：近似参考值，实际以包装为准', '2026-11-15 04:28:06');
INSERT INTO `diet_entry` VALUES (943006, 940002, '2026-11-15', 'LUNCH', 810006, '芹菜（生）', 100.00, 14.00, 0.70, 0.20, 3.00, 1.60, '演示食谱 · 基础示例库：近似参考值，实际以包装为准', '2026-11-15 04:28:06');

-- ----------------------------
-- Table structure for exercise
-- ----------------------------
DROP TABLE IF EXISTS `exercise`;
CREATE TABLE `exercise`  (
  `id` bigint NOT NULL COMMENT '主键',
  `name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '动作名称',
  `part` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '目标部位：ABDOMEN/LEG/HIP/ARM/BACK/SHOULDER_NECK/FULL_BODY',
  `sport_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '运动类型：CARDIO/STRENGTH/STRETCH/RUNNING/HIIT/YOGA',
  `difficulty` tinyint NOT NULL DEFAULT 1 COMMENT '难度：1 入门、2 进阶、3 挑战',
  `scene` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'HOME' COMMENT '场景：HOME 居家 / DORM 宿舍 / GYM 健身房 / OUTDOOR 户外',
  `equipment` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'NONE' COMMENT '器械：NONE/DUMBBELL/MAT/BAND',
  `flags` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '附加属性：JUMP 跳跃 / NOISE 噪音 / HIGH_IMPACT 高冲击',
  `contra_flags` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '禁忌标签：KNEE,WAIST,SHOULDER,WRIST,CARDIO（命中用户伤病则排除）',
  `video_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '视频地址（占位，替换为真实素材）',
  `cover_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '封面地址（占位，替换为真实素材）',
  `key_points` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '动作要点',
  `cautions` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '注意事项',
  `suitable_for` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '适用人群说明',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1 上架、0 下架',
  `sort_no` int NOT NULL DEFAULT 0 COMMENT '排序号',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NOT NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_exercise_filter`(`part` ASC, `sport_type` ASC, `difficulty` ASC, `status` ASC) USING BTREE,
  INDEX `idx_exercise_scene`(`scene` ASC, `equipment` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '动作视频' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of exercise
-- ----------------------------
INSERT INTO `exercise` VALUES (2001, '开合跳', 'FULL_BODY', 'CARDIO', 1, 'HOME', 'NONE', 'JUMP,NOISE,HIGH_IMPACT', 'KNEE,CARDIO', 'static/video/open-jump.mp4', 'static/cover/open-jump.jpg', '落地时膝盖微屈缓冲，手臂在头顶合拢，节奏均匀。', '膝关节不适或心肺较弱者不做；避免在硬地面长时间连续跳。', '需要快速提升心率的有氧入门者', 1, 1, '2026-09-16 20:56:13', '2026-09-17 00:44:04', 0);
INSERT INTO `exercise` VALUES (2002, '原地高抬腿', 'LEG', 'CARDIO', 1, 'HOME', 'NONE', 'NOISE', 'KNEE,CARDIO', 'static/video/high-knee.mp4', 'static/cover/high-knee.jpg', '大腿抬至与地面平行，核心收紧，前脚掌落地。', '膝关节不适者降低抬腿高度或改为原地踏步。', '居家有氧、热身激活', 1, 2, '2026-09-16 20:56:13', '2026-09-17 00:44:04', 0);
INSERT INTO `exercise` VALUES (2003, '深蹲', 'LEG', 'STRENGTH', 1, 'HOME', 'NONE', NULL, 'KNEE', 'static/video/squat.mp4', 'static/cover/squat.jpg', '臀部向后坐，膝盖不超过脚尖，背部保持挺直。', '膝关节疼痛时改为靠墙静蹲或半程深蹲。', '腿部力量入门训练', 1, 3, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2004, '箭步蹲', 'LEG', 'STRENGTH', 2, 'HOME', 'NONE', NULL, 'KNEE', 'static/video/lunge.mp4', 'static/cover/lunge.jpg', '前后脚距离约一腿长，下蹲时两膝均呈 90 度。', '膝关节不稳者不做；重心保持在前脚脚跟。', '腿部力量与平衡进阶', 1, 4, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2005, '臀桥', 'HIP', 'STRENGTH', 1, 'HOME', 'MAT', NULL, NULL, 'static/video/glute-bridge.mp4', 'static/cover/glute-bridge.jpg', '脚跟发力顶髋，最高点停 1 秒，肩髋膝成一条线。', '避免用腰部代偿，动作全程匀速。', '久坐人群、臀部激活', 1, 5, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2006, '跪姿俯卧撑', 'ARM', 'STRENGTH', 1, 'HOME', 'MAT', NULL, 'WRIST,SHOULDER', 'static/video/kneeling-push-up.mp4', 'static/cover/kneeling-push-up.jpg', '双手略宽于肩，肘部约 45 度，胸口贴近地面。', '手腕或肩部不适者不做；核心收紧避免塌腰。', '上肢力量入门（女性友好）', 1, 6, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2007, '标准俯卧撑', 'ARM', 'STRENGTH', 2, 'HOME', 'MAT', NULL, 'WRIST,SHOULDER', 'static/video/push-up.mp4', 'static/cover/push-up.jpg', '身体成一条直线，下放至胸口离地一拳，推起时呼气。', '手腕、肩部不适者改为跪姿俯卧撑。', '有一定基础的增肌塑形人群', 1, 7, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2008, '卷腹', 'ABDOMEN', 'STRENGTH', 1, 'HOME', 'MAT', NULL, 'WAIST', 'static/video/crunch.mp4', 'static/cover/crunch.jpg', '下背贴地，用腹部发力卷起肩胛骨离开地面，颈部放松。', '腰部不适者不做；不要用手抱头猛拉颈部。', '腹部塑形入门', 1, 8, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2009, '平板支撑', 'ABDOMEN', 'STRENGTH', 2, 'HOME', 'MAT', NULL, 'WAIST,SHOULDER', 'static/video/plank.mp4', 'static/cover/plank.jpg', '肘关节在肩正下方，臀部不塌不翘，保持均匀呼吸。', '腰部或肩部不适者不做，改用跪姿平板支撑。', '核心稳定性训练', 1, 9, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2010, '登山跑', 'ABDOMEN', 'HIIT', 2, 'HOME', 'NONE', 'NOISE', 'WRIST,KNEE', 'static/video/mountain-climber.mp4', 'static/cover/mountain-climber.jpg', '手臂垂直支撑，膝盖交替快速向胸口收，臀部保持稳定。', '手腕、膝关节不适者不做；速度服从动作质量。', '核心与心肺综合进阶', 1, 10, '2026-09-16 20:56:13', '2026-09-17 00:44:04', 0);
INSERT INTO `exercise` VALUES (2011, '波比跳', 'FULL_BODY', 'HIIT', 3, 'HOME', 'NONE', 'JUMP,NOISE,HIGH_IMPACT', 'KNEE,CARDIO,SHOULDER', 'static/video/burpee.mp4', 'static/cover/burpee.jpg', '下蹲撑地、后跳成平板、收腿起跳，全程连贯。', '膝关节、心肺或肩部不适者不做；初学者去掉跳跃环节。', '体能较好的燃脂挑战人群', 1, 11, '2026-09-16 20:56:13', '2026-09-17 00:44:04', 0);
INSERT INTO `exercise` VALUES (2012, '靠墙静蹲', 'LEG', 'STRENGTH', 1, 'HOME', 'NONE', NULL, NULL, 'static/video/wall-sit.mp4', 'static/cover/wall-sit.jpg', '背部贴墙，大腿与地面平行，膝盖约 90 度，保持呼吸。', '膝盖不超过脚尖；出现刺痛立即停止。', '膝关节康复期、腿部耐力入门', 1, 12, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2013, '侧卧抬腿', 'HIP', 'STRENGTH', 1, 'HOME', 'MAT', NULL, NULL, 'static/video/side-leg-raise.mp4', 'static/cover/side-leg-raise.jpg', '侧卧身体成直线，上侧腿抬起时脚尖朝前，慢起慢落。', '避免骨盆前后翻转，幅度以稳定为准。', '臀部塑形、髋部稳定', 1, 13, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2014, '站姿提踵', 'LEG', 'STRENGTH', 1, 'HOME', 'NONE', NULL, NULL, 'static/video/calf-raise.mp4', 'static/cover/calf-raise.jpg', '前脚掌踩实，脚跟尽量抬高，顶点停 1 秒。', '踝关节不适者减幅或扶墙完成。', '小腿线条、跑步辅助训练', 1, 14, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2015, '弹力带划船', 'BACK', 'STRENGTH', 2, 'HOME', 'BAND', NULL, 'SHOULDER', 'static/video/band-row.mp4', 'static/cover/band-row.jpg', '肩胛骨先收紧再拉，肘部贴身向后，躯干保持稳定。', '肩部不适者不做；弹力带固定点必须牢靠。', '改善圆肩驼背、背部力量', 1, 15, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2016, '哑铃俯身划船', 'BACK', 'STRENGTH', 2, 'HOME', 'DUMBBELL', NULL, 'WAIST,SHOULDER', 'static/video/dumbbell-row.mp4', 'static/cover/dumbbell-row.jpg', '俯身约 45 度，背部挺直，哑铃拉至腹部两侧。', '腰部不适者不做；重量从小到大循序渐进。', '背部增肌进阶', 1, 16, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2017, '哑铃弯举', 'ARM', 'STRENGTH', 2, 'HOME', 'DUMBBELL', NULL, 'WRIST', 'static/video/dumbbell-curl.mp4', 'static/cover/dumbbell-curl.jpg', '大臂固定贴身，肘关节为轴心，下放时控制速度。', '手腕不适者不做；避免用身体摆动借力。', '手臂塑形进阶', 1, 17, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2018, '肩颈拉伸', 'SHOULDER_NECK', 'STRETCH', 1, 'HOME', 'NONE', NULL, NULL, 'static/video/neck-stretch.mp4', 'static/cover/neck-stretch.jpg', '头部侧屈找到轻微牵拉感，保持 20 秒后换侧。', '出现头晕、手麻立即停止；不要用力按压颈椎。', '久坐办公、肩颈紧张人群', 1, 18, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2019, '猫牛式拉伸', 'BACK', 'STRETCH', 1, 'HOME', 'MAT', NULL, 'WAIST', 'static/video/cat-cow.mp4', 'static/cover/cat-cow.jpg', '四点支撑，随呼吸塌腰抬头与拱背低头交替。', '腰部急性疼痛期不做；动作缓慢配合呼吸。', '腰背放松、训练后收操', 1, 19, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2020, '下肢拉伸', 'LEG', 'STRETCH', 1, 'HOME', 'MAT', NULL, NULL, 'static/video/leg-stretch.mp4', 'static/cover/leg-stretch.jpg', '大腿前后侧分别拉伸，每侧保持 20-30 秒。', '拉伸到轻微紧绷即可，不要弹震式拉伸。', '跑步、腿部训练后放松', 1, 20, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2021, '慢跑', 'LEG', 'RUNNING', 1, 'OUTDOOR', 'NONE', NULL, 'KNEE,CARDIO', 'static/video/jogging.mp4', 'static/cover/jogging.jpg', '身体稍前倾，步幅自然，呼吸与步频配合。', '膝关节或心肺不适者改为快走；注意跑前热身。', '有氧减脂、提升心肺', 1, 21, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2022, '跳绳', 'FULL_BODY', 'CARDIO', 2, 'OUTDOOR', 'NONE', 'JUMP,NOISE,HIGH_IMPACT', 'KNEE,CARDIO', 'static/video/jump-rope.mp4', 'static/cover/jump-rope.jpg', '手腕摇绳，前脚掌轻落地，跳起高度 3-5 厘米。', '膝关节不适者不做；宿舍环境注意噪音与层高。', '高效有氧燃脂', 1, 22, '2026-09-16 20:56:13', '2026-09-17 00:44:04', 0);
INSERT INTO `exercise` VALUES (2023, '瑜伽拜日式', 'FULL_BODY', 'YOGA', 2, 'HOME', 'MAT', NULL, 'SHOULDER,WRIST', 'static/video/sun-salutation.mp4', 'static/cover/sun-salutation.jpg', '动作跟随呼吸串联，前屈时脊柱延展而非弓背。', '肩腕不适者减少支撑类体式；经期避免倒置体式。', '柔韧性与体态改善', 1, 23, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `exercise` VALUES (2024, '徒手深蹲跳', 'LEG', 'HIIT', 3, 'HOME', 'NONE', 'JUMP,NOISE,HIGH_IMPACT', 'KNEE,CARDIO', 'static/video/squat-jump.mp4', 'static/cover/squat-jump.jpg', '深蹲后爆发起跳，落地时屈膝缓冲，连续进行。', '膝关节不适者不做；落地要轻，避免关节锁死。', '下肢爆发力挑战训练', 1, 24, '2026-09-16 20:56:13', '2026-09-17 00:44:04', 0);

-- ----------------------------
-- Table structure for exercise_tag
-- ----------------------------
DROP TABLE IF EXISTS `exercise_tag`;
CREATE TABLE `exercise_tag`  (
  `id` bigint NOT NULL COMMENT '主键',
  `tag_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '标签类型：PART/SPORT_TYPE/SCENE/EQUIPMENT/DIFFICULTY',
  `tag_code` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '标签编码',
  `tag_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '标签名称',
  `sort_no` int NOT NULL DEFAULT 0 COMMENT '排序号',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1 启用、0 停用',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_exercise_tag`(`tag_type` ASC, `tag_code` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '动作标签字典' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of exercise_tag
-- ----------------------------
INSERT INTO `exercise_tag` VALUES (3001, 'PART', 'ABDOMEN', '腹部', 1, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3002, 'PART', 'LEG', '腿部', 2, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3003, 'PART', 'HIP', '臀部', 3, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3004, 'PART', 'ARM', '手臂', 4, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3005, 'PART', 'BACK', '背部', 5, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3006, 'PART', 'SHOULDER_NECK', '肩颈', 6, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3007, 'PART', 'FULL_BODY', '全身综合', 7, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3011, 'SPORT_TYPE', 'CARDIO', '有氧训练', 1, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3012, 'SPORT_TYPE', 'STRENGTH', '力量训练', 2, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3013, 'SPORT_TYPE', 'STRETCH', '拉伸放松', 3, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3014, 'SPORT_TYPE', 'RUNNING', '跑步', 4, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3015, 'SPORT_TYPE', 'HIIT', '高强度间歇', 5, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3016, 'SPORT_TYPE', 'YOGA', '瑜伽/低强度', 6, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3021, 'SCENE', 'HOME', '居家', 1, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3022, 'SCENE', 'DORM', '宿舍', 2, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3023, 'SCENE', 'GYM', '健身房', 3, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3024, 'SCENE', 'OUTDOOR', '户外', 4, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3031, 'EQUIPMENT', 'NONE', '无器械', 1, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3032, 'EQUIPMENT', 'MAT', '瑜伽垫', 2, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3033, 'EQUIPMENT', 'DUMBBELL', '哑铃', 3, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3034, 'EQUIPMENT', 'BAND', '弹力带', 4, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3041, 'DIFFICULTY', '1', '入门', 1, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3042, 'DIFFICULTY', '2', '进阶', 2, 1, '2026-09-16 20:56:13');
INSERT INTO `exercise_tag` VALUES (3043, 'DIFFICULTY', '3', '挑战', 3, 1, '2026-09-16 20:56:13');

-- ----------------------------
-- Table structure for fitness_test
-- ----------------------------
DROP TABLE IF EXISTS `fitness_test`;
CREATE TABLE `fitness_test`  (
  `id` bigint NOT NULL COMMENT '主键',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `push_up` int NULL DEFAULT NULL COMMENT '一次可完成俯卧撑个数',
  `squat` int NULL DEFAULT NULL COMMENT '一次可完成深蹲个数',
  `crunch` int NULL DEFAULT NULL COMMENT '一次可完成卷腹个数',
  `stair_status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '上五楼状态：EASY / SLIGHT_HARD / HARD / FAIL',
  `level` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '体能等级：L1 入门 / L2 进阶 / L3 挑战',
  `tested_at` datetime NOT NULL COMMENT '测试时间',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_fitness_test_user_time`(`user_id` ASC, `tested_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '体能测试记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of fitness_test
-- ----------------------------
INSERT INTO `fitness_test` VALUES (6001, 2, 15, 25, 20, 'SLIGHT_HARD', 'L2', '2026-07-01 09:10:00', '2026-09-16 20:56:13');
INSERT INTO `fitness_test` VALUES (6002, 3, 5, 30, 25, 'EASY', 'L2', '2026-07-05 20:10:00', '2026-09-16 20:56:13');
INSERT INTO `fitness_test` VALUES (941002, 940002, 15, 25, 20, 'SLIGHT_HARD', 'L2', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `fitness_test` VALUES (2100264979637846018, 2100264976882188290, 15, 25, 20, 'SLIGHT_HARD', 'L2', '2026-09-17 00:46:07', '2026-09-17 00:46:06');
INSERT INTO `fitness_test` VALUES (2100267913679323138, 2100267910680395777, 15, 25, 20, 'SLIGHT_HARD', 'L2', '2026-09-17 00:57:46', '2026-09-17 00:57:46');
INSERT INTO `fitness_test` VALUES (2100270103764414465, 2100270099523973122, 15, 25, 20, 'SLIGHT_HARD', 'L2', '2026-09-17 01:06:29', '2026-09-17 01:06:28');
INSERT INTO `fitness_test` VALUES (2108204660132253697, 2108204657347235841, 12, 20, 18, 'SLIGHT_HARD', 'L2', '2026-10-08 22:35:34', '2026-10-08 22:35:34');

-- ----------------------------
-- Table structure for nutrition_food
-- ----------------------------
DROP TABLE IF EXISTS `nutrition_food`;
CREATE TABLE `nutrition_food`  (
  `id` bigint NOT NULL,
  `name` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `category` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `kcal` decimal(9, 2) NOT NULL,
  `protein` decimal(9, 2) NOT NULL,
  `fat` decimal(9, 2) NOT NULL,
  `carbohydrate` decimal(9, 2) NOT NULL,
  `fiber` decimal(9, 2) NULL DEFAULT NULL,
  `source` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `enabled` tinyint NOT NULL DEFAULT 1,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '每100克食物营养参考值' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of nutrition_food
-- ----------------------------
INSERT INTO `nutrition_food` VALUES (810001, '米饭（熟）', '主食', 116.00, 2.60, 0.30, 25.90, 0.30, '基础示例库：近似参考值，实际以包装为准', 1, '2026-11-15 03:55:15');
INSERT INTO `nutrition_food` VALUES (810002, '燕麦片（干）', '主食', 379.00, 13.20, 6.50, 67.70, 10.10, '基础示例库：近似参考值，实际以包装为准', 1, '2026-11-15 03:55:15');
INSERT INTO `nutrition_food` VALUES (810003, '鸡胸肉（熟、去皮）', '肉蛋', 165.00, 31.00, 3.60, 0.00, 0.00, '基础示例库：近似参考值，实际以包装为准', 1, '2026-11-15 03:55:15');
INSERT INTO `nutrition_food` VALUES (810004, '鸡蛋（煮）', '肉蛋', 155.00, 12.60, 10.60, 1.10, 0.00, '基础示例库：近似参考值，实际以包装为准', 1, '2026-11-15 03:55:15');
INSERT INTO `nutrition_food` VALUES (810005, '牛奶（全脂）', '乳品', 61.00, 3.20, 3.30, 4.80, 0.00, '基础示例库：近似参考值，实际以包装为准', 1, '2026-11-15 03:55:15');
INSERT INTO `nutrition_food` VALUES (810006, '芹菜（生）', '蔬菜', 14.00, 0.70, 0.20, 3.00, 1.60, '基础示例库：近似参考值，实际以包装为准', 1, '2026-11-15 03:55:15');
INSERT INTO `nutrition_food` VALUES (810007, '西兰花（生）', '蔬菜', 34.00, 2.80, 0.40, 6.60, 2.60, '基础示例库：近似参考值，实际以包装为准', 1, '2026-11-15 03:55:15');
INSERT INTO `nutrition_food` VALUES (810008, '香蕉（可食部）', '水果', 89.00, 1.10, 0.30, 22.80, 2.60, '基础示例库：近似参考值，实际以包装为准', 1, '2026-11-15 03:55:15');
INSERT INTO `nutrition_food` VALUES (810009, '苹果（带皮可食部）', '水果', 52.00, 0.30, 0.20, 13.80, 2.40, '基础示例库：近似参考值，实际以包装为准', 1, '2026-11-15 03:55:15');
INSERT INTO `nutrition_food` VALUES (810010, '豆腐（北豆腐）', '豆制品', 98.00, 12.20, 4.80, 2.00, NULL, '基础示例库：近似参考值，纤维暂缺，实际以包装为准', 1, '2026-11-15 03:55:15');

-- ----------------------------
-- Table structure for nutrition_target
-- ----------------------------
DROP TABLE IF EXISTS `nutrition_target`;
CREATE TABLE `nutrition_target`  (
  `user_id` bigint NOT NULL,
  `target_date` date NOT NULL,
  `goal` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `kcal` int NOT NULL,
  `protein` int NOT NULL,
  `fat` int NOT NULL,
  `carbohydrate` int NOT NULL,
  `fiber` int NOT NULL,
  PRIMARY KEY (`user_id`, `target_date`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '按日期保存的用户自定营养目标' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of nutrition_target
-- ----------------------------
INSERT INTO `nutrition_target` VALUES (940002, '2026-11-15', 'MAINTAIN', 2000, 100, 60, 250, 25);

-- ----------------------------
-- Table structure for recommend_log
-- ----------------------------
DROP TABLE IF EXISTS `recommend_log`;
CREATE TABLE `recommend_log`  (
  `id` bigint NOT NULL COMMENT '主键',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `plan_id` bigint NULL DEFAULT NULL COMMENT '生成的计划ID',
  `input_snapshot` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '参与匹配的输入快照（JSON：目标/体能等级/重点部位/伤病/限制/每周天数）',
  `matched_rule` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '命中的匹配规则说明',
  `excluded_count` int NOT NULL DEFAULT 0 COMMENT '因伤病或场地限制被排除的动作数',
  `reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '推荐原因',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_recommend_log_user`(`user_id` ASC, `created_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '推荐记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of recommend_log
-- ----------------------------
INSERT INTO `recommend_log` VALUES (2100209437242343425, 2, 2100209437099737089, '{\"goal\":\"LOSE_FAT\",\"level\":\"L2\",\"maxDifficulty\":2,\"focusParts\":[\"ABDOMEN\",\"LEG\"],\"preferredSportTypes\":[\"CARDIO\",\"HIIT\",\"STRENGTH\",\"STRETCH\"],\"injuries\":[\"KNEE\"],\"trainLimits\":[\"DORM\",\"NO_JUMP\",\"NO_EQUIPMENT\"],\"weeklyDays\":[1,3,5],\"dailyMinutes\":30,\"actionsPerDay\":4,\"exerciseTotal\":24,\"injuryExcluded\":9,\"limitExcluded\":12,\"difficultyExcluded\":0,\"candidateTotal\":3}', 'GOAL_LOSE_FAT+LEVEL_L2+FOCUS_ABDOMEN_LEG', 21, '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 12 个，难度超限排除 0 个，最终从 3 个可用动作中选出 3 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-09-16 21:05:24');
INSERT INTO `recommend_log` VALUES (2100210647521300481, 2, 2100210647387082753, '{\"goal\":\"LOSE_FAT\",\"level\":\"L2\",\"maxDifficulty\":2,\"focusParts\":[\"ABDOMEN\",\"LEG\"],\"preferredSportTypes\":[\"CARDIO\",\"HIIT\",\"STRENGTH\",\"STRETCH\"],\"injuries\":[\"KNEE\"],\"trainLimits\":[\"DORM\",\"NO_JUMP\",\"NO_EQUIPMENT\"],\"weeklyDays\":[1,3,5],\"dailyMinutes\":30,\"actionsPerDay\":4,\"exerciseTotal\":24,\"injuryExcluded\":9,\"limitExcluded\":3,\"difficultyExcluded\":0,\"candidateTotal\":12}', 'GOAL_LOSE_FAT+LEVEL_L2+FOCUS_ABDOMEN_LEG', 12, '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-09-16 21:10:13');
INSERT INTO `recommend_log` VALUES (2100264980149551106, 2100264976882188290, 2100264980019527682, '{\"goal\":\"LOSE_FAT\",\"level\":\"L2\",\"maxDifficulty\":2,\"focusParts\":[\"ABDOMEN\",\"LEG\"],\"preferredSportTypes\":[\"CARDIO\",\"HIIT\",\"STRENGTH\",\"STRETCH\"],\"injuries\":[\"KNEE\"],\"trainLimits\":[\"DORM\",\"NO_JUMP\",\"NO_EQUIPMENT\"],\"weeklyDays\":[1,3,5],\"dailyMinutes\":30,\"actionsPerDay\":4,\"exerciseTotal\":24,\"injuryExcluded\":9,\"limitExcluded\":3,\"difficultyExcluded\":0,\"candidateTotal\":12}', 'GOAL_LOSE_FAT+LEVEL_L2+FOCUS_ABDOMEN_LEG', 12, '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-09-17 00:46:07');
INSERT INTO `recommend_log` VALUES (2100267915302518787, 2100267910680395777, 2100267915109580802, '{\"goal\":\"LOSE_FAT\",\"level\":\"L2\",\"maxDifficulty\":2,\"focusParts\":[\"ABDOMEN\",\"LEG\"],\"preferredSportTypes\":[\"CARDIO\",\"HIIT\",\"STRENGTH\",\"STRETCH\"],\"injuries\":[\"KNEE\"],\"trainLimits\":[\"DORM\",\"NO_JUMP\",\"NO_EQUIPMENT\"],\"weeklyDays\":[1,3,5],\"dailyMinutes\":30,\"actionsPerDay\":4,\"exerciseTotal\":24,\"injuryExcluded\":9,\"limitExcluded\":3,\"difficultyExcluded\":0,\"candidateTotal\":12}', 'GOAL_LOSE_FAT+LEVEL_L2+FOCUS_ABDOMEN_LEG', 12, '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-09-17 00:57:47');
INSERT INTO `recommend_log` VALUES (2100269229109424133, 2, 2100269228782268418, '{\"goal\":\"LOSE_FAT\",\"level\":\"L2\",\"maxDifficulty\":2,\"focusParts\":[\"ABDOMEN\",\"LEG\"],\"preferredSportTypes\":[\"CARDIO\",\"HIIT\",\"STRENGTH\",\"STRETCH\"],\"injuries\":[\"KNEE\"],\"trainLimits\":[\"DORM\",\"NO_JUMP\",\"NO_EQUIPMENT\"],\"weeklyDays\":[1,3,5],\"dailyMinutes\":30,\"actionsPerDay\":4,\"exerciseTotal\":24,\"injuryExcluded\":9,\"limitExcluded\":3,\"difficultyExcluded\":0,\"candidateTotal\":12}', 'GOAL_LOSE_FAT+LEVEL_L2+FOCUS_ABDOMEN_LEG', 12, '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-09-17 01:03:00');
INSERT INTO `recommend_log` VALUES (2100270104733298692, 2100270099523973122, 2100270104095764482, '{\"goal\":\"LOSE_FAT\",\"level\":\"L2\",\"maxDifficulty\":2,\"focusParts\":[\"ABDOMEN\",\"LEG\"],\"preferredSportTypes\":[\"CARDIO\",\"HIIT\",\"STRENGTH\",\"STRETCH\"],\"injuries\":[\"KNEE\"],\"trainLimits\":[\"DORM\",\"NO_JUMP\",\"NO_EQUIPMENT\"],\"weeklyDays\":[1,3,5],\"dailyMinutes\":30,\"actionsPerDay\":4,\"exerciseTotal\":24,\"injuryExcluded\":9,\"limitExcluded\":3,\"difficultyExcluded\":0,\"candidateTotal\":12}', 'GOAL_LOSE_FAT+LEVEL_L2+FOCUS_ABDOMEN_LEG', 12, '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-09-17 01:06:29');
INSERT INTO `recommend_log` VALUES (2108204661499596802, 2108204657347235841, 2108204660849479681, '{\"goal\":\"LOSE_FAT\",\"level\":\"L2\",\"maxDifficulty\":2,\"focusParts\":[\"ABDOMEN\",\"HIP\"],\"preferredSportTypes\":[\"CARDIO\",\"HIIT\",\"STRENGTH\",\"STRETCH\"],\"injuries\":[\"KNEE\"],\"trainLimits\":[\"DORM\",\"NO_JUMP\",\"NO_EQUIPMENT\"],\"weeklyDays\":[2,4,6],\"dailyMinutes\":30,\"actionsPerDay\":4,\"exerciseTotal\":24,\"injuryExcluded\":9,\"limitExcluded\":3,\"difficultyExcluded\":0,\"candidateTotal\":12}', 'GOAL_LOSE_FAT+LEVEL_L2+FOCUS_ABDOMEN_HIP', 12, '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、HIP，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-10-08 22:35:34');
INSERT INTO `recommend_log` VALUES (2120940221410336773, 2, 2120940220982517762, '{\"goal\":\"LOSE_FAT\",\"level\":\"L2\",\"maxDifficulty\":2,\"focusParts\":[\"ABDOMEN\",\"LEG\"],\"preferredSportTypes\":[\"CARDIO\",\"HIIT\",\"STRENGTH\",\"STRETCH\"],\"injuries\":[\"KNEE\"],\"trainLimits\":[\"DORM\",\"NO_JUMP\",\"NO_EQUIPMENT\"],\"weeklyDays\":[1,3,5],\"dailyMinutes\":30,\"actionsPerDay\":4,\"exerciseTotal\":24,\"injuryExcluded\":9,\"limitExcluded\":3,\"difficultyExcluded\":0,\"candidateTotal\":12}', 'GOAL_LOSE_FAT+LEVEL_L2+FOCUS_ABDOMEN_LEG', 12, '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-11-13 02:02:08');
INSERT INTO `recommend_log` VALUES (2120940255795240972, 2, 2120940255338061825, '{\"goal\":\"LOSE_FAT\",\"level\":\"L2\",\"maxDifficulty\":2,\"focusParts\":[\"ABDOMEN\",\"LEG\"],\"preferredSportTypes\":[\"CARDIO\",\"HIIT\",\"STRENGTH\",\"STRETCH\"],\"injuries\":[\"KNEE\"],\"trainLimits\":[\"DORM\",\"NO_JUMP\",\"NO_EQUIPMENT\"],\"weeklyDays\":[1,3,5],\"dailyMinutes\":30,\"actionsPerDay\":4,\"exerciseTotal\":24,\"injuryExcluded\":9,\"limitExcluded\":3,\"difficultyExcluded\":0,\"candidateTotal\":12}', 'GOAL_LOSE_FAT+LEVEL_L2+FOCUS_ABDOMEN_LEG', 12, '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-11-13 02:02:17');
INSERT INTO `recommend_log` VALUES (2120942824517033986, 2, 2120942824194072577, '{\"goal\":\"LOSE_FAT\",\"level\":\"L2\",\"maxDifficulty\":2,\"focusParts\":[\"ABDOMEN\",\"LEG\"],\"preferredSportTypes\":[\"CARDIO\",\"HIIT\",\"STRENGTH\",\"STRETCH\"],\"injuries\":[\"KNEE\"],\"trainLimits\":[\"DORM\",\"NO_JUMP\",\"NO_EQUIPMENT\"],\"weeklyDays\":[1,3,5],\"dailyMinutes\":30,\"actionsPerDay\":4,\"exerciseTotal\":24,\"injuryExcluded\":9,\"limitExcluded\":3,\"difficultyExcluded\":0,\"candidateTotal\":12}', 'GOAL_LOSE_FAT+LEVEL_L2+FOCUS_ABDOMEN_LEG', 12, '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-11-13 02:12:29');

-- ----------------------------
-- Table structure for running_record
-- ----------------------------
DROP TABLE IF EXISTS `running_record`;
CREATE TABLE `running_record`  (
  `id` bigint NOT NULL COMMENT '主键',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `distance_km` decimal(6, 2) NOT NULL COMMENT '跑步距离（公里）',
  `duration_sec` int NOT NULL COMMENT '用时（秒）',
  `pace_sec_per_km` int NULL DEFAULT NULL COMMENT '配速（秒/公里，后端计算写入）',
  `kcal` int NULL DEFAULT NULL COMMENT '消耗估算（千卡）',
  `run_date` date NOT NULL COMMENT '跑步日期',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `deleted` tinyint NOT NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_running_user_date`(`user_id` ASC, `run_date` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '跑步记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of running_record
-- ----------------------------

-- ----------------------------
-- Table structure for sport_session
-- ----------------------------
DROP TABLE IF EXISTS `sport_session`;
CREATE TABLE `sport_session`  (
  `id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `client_record_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `request_hash` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `sport_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `training_mode` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `target_distance_m` int NULL DEFAULT NULL,
  `target_pace_sec` int NULL DEFAULT NULL,
  `started_at` bigint NOT NULL,
  `ended_at` bigint NOT NULL,
  `duration_sec` int NOT NULL,
  `distance_m` decimal(12, 2) NOT NULL,
  `pace_sec_per_km` int NULL DEFAULT NULL,
  `average_speed_kmh` decimal(8, 2) NULL DEFAULT NULL,
  `route_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `point_count` int NOT NULL,
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_sport_client`(`user_id` ASC, `client_record_id` ASC) USING BTREE,
  INDEX `idx_sport_user_time`(`user_id` ASC, `started_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '运动记录，路线仅本人可见' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sport_session
-- ----------------------------
INSERT INTO `sport_session` VALUES (2121708018788757505, 940002, '89735ea7-512b-4853-8d2e-9573d6157228', 'ff504173a3f0b9fe5cbcd2024d0181b5da04b0970bab49333ce2eb9abe825e7b', 'STRENGTH', 'STRENGTH', NULL, NULL, 1794689491796, 1794689497415, 4, 0.00, NULL, 0.00, '[]', 0, '模拟定位验证记录', '2026-11-15 04:53:05');
INSERT INTO `sport_session` VALUES (2121708490215944193, 940002, '22fd1883-7221-46c9-80cf-8b7c5bd99985', '28f04b9119c89b95bc42552192539c1d00709a4dbf5fe888b1b74f470357a063', 'RUN', 'AEROBIC', 100, NULL, 1794689549903, 1794689608659, 55, 104.37, 527, 6.83, '[{\"latitude\":39.99,\"longitude\":116.32,\"timestampMs\":1794689552049,\"segment\":0,\"accuracy\":5.0},{\"latitude\":39.990030000000004,\"longitude\":116.32,\"timestampMs\":1794689555907,\"segment\":0,\"accuracy\":5.0},{\"latitude\":39.99006,\"longitude\":116.32,\"timestampMs\":1794689560136,\"segment\":0,\"accuracy\":5.0},{\"latitude\":39.99009,\"longitude\":116.32,\"timestampMs\":1794689564442,\"segment\":0,\"accuracy\":5.0},{\"latitude\":39.99045,\"longitude\":116.32,\"timestampMs\":1794689571694,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.990500000000004,\"longitude\":116.32,\"timestampMs\":1794689573808,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99055,\"longitude\":116.32,\"timestampMs\":1794689575919,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9906,\"longitude\":116.32,\"timestampMs\":1794689578034,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99065,\"longitude\":116.32,\"timestampMs\":1794689580129,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.990700000000004,\"longitude\":116.32,\"timestampMs\":1794689582242,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99075,\"longitude\":116.32,\"timestampMs\":1794689584350,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9908,\"longitude\":116.32,\"timestampMs\":1794689586456,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99085,\"longitude\":116.32,\"timestampMs\":1794689588558,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9909,\"longitude\":116.32,\"timestampMs\":1794689590670,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.990950000000005,\"longitude\":116.32,\"timestampMs\":1794689593842,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.991,\"longitude\":116.32,\"timestampMs\":1794689595959,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99105,\"longitude\":116.32,\"timestampMs\":1794689598075,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9911,\"longitude\":116.32,\"timestampMs\":1794689600201,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.991150000000005,\"longitude\":116.32,\"timestampMs\":1794689602300,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9912,\"longitude\":116.32,\"timestampMs\":1794689604449,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99125,\"longitude\":116.32,\"timestampMs\":1794689606538,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9913,\"longitude\":116.32,\"timestampMs\":1794689608645,\"segment\":1,\"accuracy\":5.0}]', 22, '模拟定位验证记录', '2026-11-15 04:54:58');
INSERT INTO `sport_session` VALUES (2121709275188326401, 940002, 'd49c4c1a-b33f-408b-842d-ee156e98ccdb', 'ffbb12bc080c6fd7715e46647c67cbd760ae3b5c10b7a71cd99f9fc2efd00be2', 'STRENGTH', 'STRENGTH', NULL, NULL, 1794689793974, 1794689798068, 3, 0.00, NULL, 0.00, '[]', 0, '模拟定位验证记录', '2026-11-15 04:58:05');
INSERT INTO `sport_session` VALUES (2121709696879456257, 940002, '251cf01a-ed11-4b6c-a807-eeafddf74222', '89cb2f197452cf3d713d1746ad8d616c8c1664a90482b7692859680d8f554ee5', 'RUN', 'AEROBIC', 100, NULL, 1794689838306, 1794689896279, 54, 104.37, 517, 6.96, '[{\"latitude\":39.99,\"longitude\":116.32,\"timestampMs\":1794689839864,\"segment\":0,\"accuracy\":5.0},{\"latitude\":39.990030000000004,\"longitude\":116.32,\"timestampMs\":1794689843852,\"segment\":0,\"accuracy\":5.0},{\"latitude\":39.99006,\"longitude\":116.32,\"timestampMs\":1794689848075,\"segment\":0,\"accuracy\":5.0},{\"latitude\":39.99009,\"longitude\":116.32,\"timestampMs\":1794689852283,\"segment\":0,\"accuracy\":5.0},{\"latitude\":39.99045,\"longitude\":116.32,\"timestampMs\":1794689859421,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.990500000000004,\"longitude\":116.32,\"timestampMs\":1794689861518,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99055,\"longitude\":116.32,\"timestampMs\":1794689863628,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9906,\"longitude\":116.32,\"timestampMs\":1794689865738,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99065,\"longitude\":116.32,\"timestampMs\":1794689867853,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.990700000000004,\"longitude\":116.32,\"timestampMs\":1794689869964,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99075,\"longitude\":116.32,\"timestampMs\":1794689872068,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9908,\"longitude\":116.32,\"timestampMs\":1794689874176,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99085,\"longitude\":116.32,\"timestampMs\":1794689876288,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9909,\"longitude\":116.32,\"timestampMs\":1794689878405,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.990950000000005,\"longitude\":116.32,\"timestampMs\":1794689881497,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.991,\"longitude\":116.32,\"timestampMs\":1794689883608,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99105,\"longitude\":116.32,\"timestampMs\":1794689885721,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9911,\"longitude\":116.32,\"timestampMs\":1794689887834,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.991150000000005,\"longitude\":116.32,\"timestampMs\":1794689889947,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9912,\"longitude\":116.32,\"timestampMs\":1794689892053,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99125,\"longitude\":116.32,\"timestampMs\":1794689894169,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9913,\"longitude\":116.32,\"timestampMs\":1794689896272,\"segment\":1,\"accuracy\":5.0}]', 22, '模拟定位验证记录', '2026-11-15 04:59:45');
INSERT INTO `sport_session` VALUES (2121718944925511681, 940002, 'dfe04800-3f65-4a98-bdec-0db0a7c9e34a', '05add12de362f90e80f1e54b791d00df1c5a57d1a0d52eea16e45ab1e273a8a4', 'STRENGTH', 'STRENGTH', NULL, NULL, 1794692101064, 1794692103563, 2, 0.00, NULL, 0.00, '[]', 0, '模拟定位验证记录', '2026-11-15 05:36:30');
INSERT INTO `sport_session` VALUES (2121719305539186690, 940002, 'a893716b-8c49-4317-95a1-b8bb1c11e76a', 'acfd2a31bad0b221b99dd7d5d03e47ff4fb101be18337478951527cdc93d57bf', 'RUN', 'AEROBIC', 100, NULL, 1794692128267, 1794692187197, 56, 104.37, 537, 6.71, '[{\"latitude\":39.99,\"longitude\":116.32,\"timestampMs\":1794692129060,\"segment\":0,\"accuracy\":5.0},{\"latitude\":39.990030000000004,\"longitude\":116.32,\"timestampMs\":1794692133081,\"segment\":0,\"accuracy\":5.0},{\"latitude\":39.99006,\"longitude\":116.32,\"timestampMs\":1794692137303,\"segment\":0,\"accuracy\":5.0},{\"latitude\":39.99009,\"longitude\":116.32,\"timestampMs\":1794692141532,\"segment\":0,\"accuracy\":5.0},{\"latitude\":39.99045,\"longitude\":116.32,\"timestampMs\":1794692150075,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.990500000000004,\"longitude\":116.32,\"timestampMs\":1794692152180,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99055,\"longitude\":116.32,\"timestampMs\":1794692154293,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9906,\"longitude\":116.32,\"timestampMs\":1794692156403,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99065,\"longitude\":116.32,\"timestampMs\":1794692158514,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.990700000000004,\"longitude\":116.32,\"timestampMs\":1794692160629,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99075,\"longitude\":116.32,\"timestampMs\":1794692162744,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9908,\"longitude\":116.32,\"timestampMs\":1794692164861,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99085,\"longitude\":116.32,\"timestampMs\":1794692166981,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9909,\"longitude\":116.32,\"timestampMs\":1794692169095,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.990950000000005,\"longitude\":116.32,\"timestampMs\":1794692172406,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.991,\"longitude\":116.32,\"timestampMs\":1794692174517,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99105,\"longitude\":116.32,\"timestampMs\":1794692176622,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9911,\"longitude\":116.32,\"timestampMs\":1794692178739,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.991150000000005,\"longitude\":116.32,\"timestampMs\":1794692180844,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9912,\"longitude\":116.32,\"timestampMs\":1794692182958,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.99125,\"longitude\":116.32,\"timestampMs\":1794692185072,\"segment\":1,\"accuracy\":5.0},{\"latitude\":39.9913,\"longitude\":116.32,\"timestampMs\":1794692187182,\"segment\":1,\"accuracy\":5.0}]', 22, '模拟定位验证记录', '2026-11-15 05:37:56');

-- ----------------------------
-- Table structure for training_plan
-- ----------------------------
DROP TABLE IF EXISTS `training_plan`;
CREATE TABLE `training_plan`  (
  `id` bigint NOT NULL COMMENT '主键',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `name` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '计划名称',
  `goal` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '计划目标',
  `level` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '计划难度：L1/L2/L3',
  `days_per_week` int NOT NULL COMMENT '每周训练天数',
  `minutes_per_session` int NOT NULL COMMENT '每次训练时长（分钟）',
  `start_date` date NOT NULL COMMENT '开始日期',
  `end_date` date NULL DEFAULT NULL COMMENT '结束日期',
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'ACTIVE' COMMENT '状态：ACTIVE 执行中 / FINISHED 已完成 / REPLACED 已替换',
  `reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '推荐依据（展示给用户）',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NOT NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_training_plan_user_status`(`user_id` ASC, `status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '训练计划' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of training_plan
-- ----------------------------
INSERT INTO `training_plan` VALUES (942001, 940002, '新功能演示 · 每日轻量训练', 'DAILY_FITNESS', 'L2', 7, 30, '2026-11-15', '2026-11-21', 'ACTIVE', '独立演示计划，用于教练督促与任务进度验收', '2026-11-15 04:07:15', '2026-11-15 04:07:15', 0);
INSERT INTO `training_plan` VALUES (2100209437099737089, 2, '减脂塑形 · 3 天/周 · L2', 'LOSE_FAT', 'L2', 3, 30, '2026-09-14', '2026-10-11', 'REPLACED', '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 12 个，难度超限排除 0 个，最终从 3 个可用动作中选出 3 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-09-16 21:05:24', '2026-09-16 21:10:13', 0);
INSERT INTO `training_plan` VALUES (2100210647387082753, 2, '减脂塑形 · 3 天/周 · L2', 'LOSE_FAT', 'L2', 3, 30, '2026-09-14', '2026-10-11', 'REPLACED', '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-09-16 21:10:13', '2026-09-17 01:03:00', 0);
INSERT INTO `training_plan` VALUES (2100264980019527682, 2100264976882188290, '减脂塑形 · 3 天/周 · L2', 'LOSE_FAT', 'L2', 3, 30, '2026-09-14', '2026-10-11', 'ACTIVE', '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-09-17 00:46:07', '2026-09-17 00:46:07', 0);
INSERT INTO `training_plan` VALUES (2100267915109580802, 2100267910680395777, '减脂塑形 · 3 天/周 · L2', 'LOSE_FAT', 'L2', 3, 30, '2026-09-14', '2026-10-11', 'ACTIVE', '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-09-17 00:57:47', '2026-09-17 00:57:47', 0);
INSERT INTO `training_plan` VALUES (2100269228782268418, 2, '减脂塑形 · 3 天/周 · L2', 'LOSE_FAT', 'L2', 3, 30, '2026-09-14', '2026-10-11', 'REPLACED', '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-09-17 01:03:00', '2026-11-13 02:02:08', 0);
INSERT INTO `training_plan` VALUES (2100270104095764482, 2100270099523973122, '减脂塑形 · 3 天/周 · L2', 'LOSE_FAT', 'L2', 3, 30, '2026-09-14', '2026-10-11', 'ACTIVE', '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-09-17 01:06:29', '2026-09-17 01:06:29', 0);
INSERT INTO `training_plan` VALUES (2108204660849479681, 2108204657347235841, '减脂塑形 · 3 天/周 · L2', 'LOSE_FAT', 'L2', 3, 30, '2026-10-05', '2026-11-01', 'ACTIVE', '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、HIP，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-10-08 22:35:34', '2026-10-08 22:35:34', 0);
INSERT INTO `training_plan` VALUES (2120940220982517762, 2, '减脂塑形 · 3 天/周 · L2', 'LOSE_FAT', 'L2', 3, 30, '2026-11-09', '2026-12-06', 'REPLACED', '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-11-13 02:02:08', '2026-11-13 02:02:17', 0);
INSERT INTO `training_plan` VALUES (2120940255338061825, 2, '减脂塑形 · 3 天/周 · L2', 'LOSE_FAT', 'L2', 3, 30, '2026-11-09', '2026-12-06', 'REPLACED', '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-11-13 02:02:17', '2026-11-13 02:12:29', 0);
INSERT INTO `training_plan` VALUES (2120942824194072577, 2, '减脂塑形 · 3 天/周 · L2', 'LOSE_FAT', 'L2', 3, 30, '2026-11-09', '2026-12-06', 'ACTIVE', '目标为 LOSE_FAT，体能等级 L2（动作难度上限 2 级）；重点部位 ABDOMEN、LEG，优先匹配 CARDIO > HIIT > STRENGTH > STRETCH 类动作。按三步排除法：伤病（KNEE）排除 9 个动作，场地与器械限制（DORM、NO_JUMP、NO_EQUIPMENT）排除 3 个，难度超限排除 0 个，最终从 12 个可用动作中选出 12 个组成每周 3 天、每天 4 个动作的计划（每天含拉伸收操）。', '2026-11-13 02:12:29', '2026-11-13 02:12:29', 0);

-- ----------------------------
-- Table structure for training_plan_item
-- ----------------------------
DROP TABLE IF EXISTS `training_plan_item`;
CREATE TABLE `training_plan_item`  (
  `id` bigint NOT NULL COMMENT '主键',
  `plan_id` bigint NOT NULL COMMENT '计划ID',
  `day_index` int NOT NULL COMMENT '计划第几天：1-7',
  `training_date` date NULL DEFAULT NULL COMMENT '对应日期（按 start_date 推算）',
  `exercise_id` bigint NOT NULL COMMENT '动作ID',
  `exercise_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '动作名称快照（避免列表页联表）',
  `sets` int NOT NULL DEFAULT 1 COMMENT '组数',
  `reps` int NULL DEFAULT NULL COMMENT '每组次数',
  `duration_sec` int NULL DEFAULT NULL COMMENT '每组时长（秒，计时类动作）',
  `rest_sec` int NOT NULL DEFAULT 30 COMMENT '组间休息（秒）',
  `sort_no` int NOT NULL DEFAULT 0 COMMENT '动作顺序',
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'PENDING' COMMENT '状态：PENDING 未完成 / DONE 已完成 / SKIPPED 跳过',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_training_plan_item_plan`(`plan_id` ASC, `day_index` ASC, `sort_no` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '训练计划明细' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of training_plan_item
-- ----------------------------
INSERT INTO `training_plan_item` VALUES (942101, 942001, 7, '2026-11-15', 2005, '臀桥', 2, 12, NULL, 45, 1, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942102, 942001, 7, '2026-11-15', 2012, '靠墙静蹲', 2, 12, NULL, 45, 2, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942103, 942001, 7, '2026-11-15', 2013, '侧卧抬腿', 2, 12, NULL, 45, 3, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942111, 942001, 1, '2026-11-16', 2005, '臀桥', 2, 12, NULL, 45, 1, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942112, 942001, 1, '2026-11-16', 2012, '靠墙静蹲', 2, 12, NULL, 45, 2, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942113, 942001, 1, '2026-11-16', 2013, '侧卧抬腿', 2, 12, NULL, 45, 3, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942121, 942001, 2, '2026-11-17', 2005, '臀桥', 2, 12, NULL, 45, 1, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942122, 942001, 2, '2026-11-17', 2012, '靠墙静蹲', 2, 12, NULL, 45, 2, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942123, 942001, 2, '2026-11-17', 2013, '侧卧抬腿', 2, 12, NULL, 45, 3, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942131, 942001, 3, '2026-11-18', 2005, '臀桥', 2, 12, NULL, 45, 1, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942132, 942001, 3, '2026-11-18', 2012, '靠墙静蹲', 2, 12, NULL, 45, 2, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942133, 942001, 3, '2026-11-18', 2013, '侧卧抬腿', 2, 12, NULL, 45, 3, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942141, 942001, 4, '2026-11-19', 2005, '臀桥', 2, 12, NULL, 45, 1, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942142, 942001, 4, '2026-11-19', 2012, '靠墙静蹲', 2, 12, NULL, 45, 2, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942143, 942001, 4, '2026-11-19', 2013, '侧卧抬腿', 2, 12, NULL, 45, 3, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942151, 942001, 5, '2026-11-20', 2005, '臀桥', 2, 12, NULL, 45, 1, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942152, 942001, 5, '2026-11-20', 2012, '靠墙静蹲', 2, 12, NULL, 45, 2, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942153, 942001, 5, '2026-11-20', 2013, '侧卧抬腿', 2, 12, NULL, 45, 3, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942161, 942001, 6, '2026-11-21', 2005, '臀桥', 2, 12, NULL, 45, 1, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942162, 942001, 6, '2026-11-21', 2012, '靠墙静蹲', 2, 12, NULL, 45, 2, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (942163, 942001, 6, '2026-11-21', 2013, '侧卧抬腿', 2, 12, NULL, 45, 3, 'PENDING', '2026-11-15 04:07:15', '2026-11-15 04:07:15');
INSERT INTO `training_plan_item` VALUES (2100209437112320002, 2100209437099737089, 1, '2026-09-14', 2012, '靠墙静蹲', 3, 12, NULL, 45, 1, 'PENDING', '2026-09-16 21:05:24', '2026-09-16 21:05:24');
INSERT INTO `training_plan_item` VALUES (2100209437112320003, 2100209437099737089, 1, '2026-09-14', 2014, '站姿提踵', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-16 21:05:24', '2026-09-16 21:05:24');
INSERT INTO `training_plan_item` VALUES (2100209437175234561, 2100209437099737089, 1, '2026-09-14', 2018, '肩颈拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-09-16 21:05:24', '2026-09-16 21:05:24');
INSERT INTO `training_plan_item` VALUES (2100209437175234562, 2100209437099737089, 1, '2026-09-14', 2012, '靠墙静蹲', 3, 12, NULL, 45, 4, 'PENDING', '2026-09-16 21:05:24', '2026-09-16 21:05:24');
INSERT INTO `training_plan_item` VALUES (2100209437175234563, 2100209437099737089, 3, '2026-09-16', 2014, '站姿提踵', 3, 12, NULL, 45, 1, 'PENDING', '2026-09-16 21:05:24', '2026-09-16 21:05:24');
INSERT INTO `training_plan_item` VALUES (2100209437175234564, 2100209437099737089, 3, '2026-09-16', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-09-16 21:05:24', '2026-09-16 21:05:24');
INSERT INTO `training_plan_item` VALUES (2100209437175234565, 2100209437099737089, 3, '2026-09-16', 2012, '靠墙静蹲', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-16 21:05:24', '2026-09-16 21:05:24');
INSERT INTO `training_plan_item` VALUES (2100209437175234566, 2100209437099737089, 3, '2026-09-16', 2014, '站姿提踵', 3, 12, NULL, 45, 4, 'PENDING', '2026-09-16 21:05:24', '2026-09-16 21:05:24');
INSERT INTO `training_plan_item` VALUES (2100209437175234567, 2100209437099737089, 5, '2026-09-18', 2018, '肩颈拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-09-16 21:05:24', '2026-09-16 21:05:24');
INSERT INTO `training_plan_item` VALUES (2100209437175234568, 2100209437099737089, 5, '2026-09-18', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-16 21:05:24', '2026-09-16 21:05:24');
INSERT INTO `training_plan_item` VALUES (2100209437175234569, 2100209437099737089, 5, '2026-09-18', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-16 21:05:24', '2026-09-16 21:05:24');
INSERT INTO `training_plan_item` VALUES (2100209437175234570, 2100209437099737089, 5, '2026-09-18', 2018, '肩颈拉伸', 2, NULL, 30, 15, 4, 'PENDING', '2026-09-16 21:05:24', '2026-09-16 21:05:24');
INSERT INTO `training_plan_item` VALUES (2100210647387082754, 2100210647387082753, 1, '2026-09-14', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-09-16 21:10:13', '2026-09-16 21:10:13');
INSERT INTO `training_plan_item` VALUES (2100210647387082755, 2100210647387082753, 1, '2026-09-14', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-16 21:10:13', '2026-09-16 21:10:13');
INSERT INTO `training_plan_item` VALUES (2100210647387082756, 2100210647387082753, 1, '2026-09-14', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-16 21:10:13', '2026-09-16 21:10:13');
INSERT INTO `training_plan_item` VALUES (2100210647387082757, 2100210647387082753, 1, '2026-09-14', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-09-16 21:10:13', '2026-09-16 21:10:13');
INSERT INTO `training_plan_item` VALUES (2100210647387082758, 2100210647387082753, 1, '2026-09-14', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-09-16 21:10:13', '2026-09-16 21:10:13');
INSERT INTO `training_plan_item` VALUES (2100210647387082759, 2100210647387082753, 3, '2026-09-16', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'DONE', '2026-09-16 21:10:13', '2026-09-16 21:24:10');
INSERT INTO `training_plan_item` VALUES (2100210647458385921, 2100210647387082753, 3, '2026-09-16', 2005, '臀桥', 3, 12, NULL, 45, 2, 'DONE', '2026-09-16 21:10:13', '2026-09-16 21:10:24');
INSERT INTO `training_plan_item` VALUES (2100210647458385922, 2100210647387082753, 3, '2026-09-16', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-16 21:10:13', '2026-09-16 21:10:13');
INSERT INTO `training_plan_item` VALUES (2100210647458385923, 2100210647387082753, 3, '2026-09-16', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-09-16 21:10:13', '2026-09-16 21:10:13');
INSERT INTO `training_plan_item` VALUES (2100210647458385924, 2100210647387082753, 5, '2026-09-18', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-09-16 21:10:13', '2026-09-16 21:10:13');
INSERT INTO `training_plan_item` VALUES (2100210647458385925, 2100210647387082753, 5, '2026-09-18', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-09-16 21:10:13', '2026-09-16 21:10:13');
INSERT INTO `training_plan_item` VALUES (2100210647458385926, 2100210647387082753, 5, '2026-09-18', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-09-16 21:10:13', '2026-09-16 21:10:13');
INSERT INTO `training_plan_item` VALUES (2100210647458385927, 2100210647387082753, 5, '2026-09-18', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-09-16 21:10:13', '2026-09-16 21:10:13');
INSERT INTO `training_plan_item` VALUES (2100264980019527683, 2100264980019527682, 1, '2026-09-14', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-09-17 00:46:07', '2026-09-17 00:46:07');
INSERT INTO `training_plan_item` VALUES (2100264980019527684, 2100264980019527682, 1, '2026-09-14', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 00:46:07', '2026-09-17 00:46:07');
INSERT INTO `training_plan_item` VALUES (2100264980082442241, 2100264980019527682, 1, '2026-09-14', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 00:46:07', '2026-09-17 00:46:07');
INSERT INTO `training_plan_item` VALUES (2100264980082442242, 2100264980019527682, 1, '2026-09-14', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-09-17 00:46:07', '2026-09-17 00:46:07');
INSERT INTO `training_plan_item` VALUES (2100264980082442243, 2100264980019527682, 1, '2026-09-14', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-09-17 00:46:07', '2026-09-17 00:46:07');
INSERT INTO `training_plan_item` VALUES (2100264980082442244, 2100264980019527682, 3, '2026-09-16', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-09-17 00:46:07', '2026-09-17 00:46:07');
INSERT INTO `training_plan_item` VALUES (2100264980082442245, 2100264980019527682, 3, '2026-09-16', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 00:46:07', '2026-09-17 00:46:07');
INSERT INTO `training_plan_item` VALUES (2100264980082442246, 2100264980019527682, 3, '2026-09-16', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 00:46:07', '2026-09-17 00:46:07');
INSERT INTO `training_plan_item` VALUES (2100264980082442247, 2100264980019527682, 3, '2026-09-16', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-09-17 00:46:07', '2026-09-17 00:46:07');
INSERT INTO `training_plan_item` VALUES (2100264980082442248, 2100264980019527682, 5, '2026-09-18', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-09-17 00:46:07', '2026-09-17 00:46:07');
INSERT INTO `training_plan_item` VALUES (2100264980082442249, 2100264980019527682, 5, '2026-09-18', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-09-17 00:46:07', '2026-09-17 00:46:07');
INSERT INTO `training_plan_item` VALUES (2100264980082442250, 2100264980019527682, 5, '2026-09-18', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-09-17 00:46:07', '2026-09-17 00:46:07');
INSERT INTO `training_plan_item` VALUES (2100264980149551105, 2100264980019527682, 5, '2026-09-18', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-09-17 00:46:07', '2026-09-17 00:46:07');
INSERT INTO `training_plan_item` VALUES (2100267915172495361, 2100267915109580802, 1, '2026-09-14', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-09-17 00:57:47', '2026-09-17 00:57:47');
INSERT INTO `training_plan_item` VALUES (2100267915172495362, 2100267915109580802, 1, '2026-09-14', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 00:57:47', '2026-09-17 00:57:47');
INSERT INTO `training_plan_item` VALUES (2100267915172495363, 2100267915109580802, 1, '2026-09-14', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 00:57:47', '2026-09-17 00:57:47');
INSERT INTO `training_plan_item` VALUES (2100267915172495364, 2100267915109580802, 1, '2026-09-14', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-09-17 00:57:47', '2026-09-17 00:57:47');
INSERT INTO `training_plan_item` VALUES (2100267915235409922, 2100267915109580802, 1, '2026-09-14', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-09-17 00:57:47', '2026-09-17 00:57:47');
INSERT INTO `training_plan_item` VALUES (2100267915235409923, 2100267915109580802, 3, '2026-09-16', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-09-17 00:57:47', '2026-09-17 00:57:47');
INSERT INTO `training_plan_item` VALUES (2100267915235409924, 2100267915109580802, 3, '2026-09-16', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 00:57:47', '2026-09-17 00:57:47');
INSERT INTO `training_plan_item` VALUES (2100267915235409925, 2100267915109580802, 3, '2026-09-16', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 00:57:47', '2026-09-17 00:57:47');
INSERT INTO `training_plan_item` VALUES (2100267915235409926, 2100267915109580802, 3, '2026-09-16', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-09-17 00:57:47', '2026-09-17 00:57:47');
INSERT INTO `training_plan_item` VALUES (2100267915235409927, 2100267915109580802, 5, '2026-09-18', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'DONE', '2026-09-17 00:57:47', '2026-09-17 00:57:47');
INSERT INTO `training_plan_item` VALUES (2100267915235409928, 2100267915109580802, 5, '2026-09-18', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-09-17 00:57:47', '2026-09-17 00:57:47');
INSERT INTO `training_plan_item` VALUES (2100267915302518785, 2100267915109580802, 5, '2026-09-18', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-09-17 00:57:47', '2026-09-17 00:57:47');
INSERT INTO `training_plan_item` VALUES (2100267915302518786, 2100267915109580802, 5, '2026-09-18', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-09-17 00:57:47', '2026-09-17 00:57:47');
INSERT INTO `training_plan_item` VALUES (2100269228782268419, 2100269228782268418, 1, '2026-09-14', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228782268420, 2100269228782268418, 1, '2026-09-14', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228782268421, 2100269228782268418, 1, '2026-09-14', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228782268422, 2100269228782268418, 1, '2026-09-14', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228782268423, 2100269228782268418, 1, '2026-09-14', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228782268424, 2100269228782268418, 3, '2026-09-16', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228782268425, 2100269228782268418, 3, '2026-09-16', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228782268426, 2100269228782268418, 3, '2026-09-16', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228853571586, 2100269228782268418, 3, '2026-09-16', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228853571587, 2100269228782268418, 5, '2026-09-18', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228853571588, 2100269228782268418, 5, '2026-09-18', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228853571589, 2100269228782268418, 5, '2026-09-18', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228853571590, 2100269228782268418, 5, '2026-09-18', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228853571591, 2100269228782268418, 1, '2026-09-21', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228853571592, 2100269228782268418, 1, '2026-09-21', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228853571593, 2100269228782268418, 1, '2026-09-21', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228853571594, 2100269228782268418, 1, '2026-09-21', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228853571595, 2100269228782268418, 1, '2026-09-21', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228916486145, 2100269228782268418, 3, '2026-09-23', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228916486146, 2100269228782268418, 3, '2026-09-23', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228916486147, 2100269228782268418, 3, '2026-09-23', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228916486148, 2100269228782268418, 3, '2026-09-23', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228916486149, 2100269228782268418, 5, '2026-09-25', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228916486150, 2100269228782268418, 5, '2026-09-25', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228916486151, 2100269228782268418, 5, '2026-09-25', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228916486152, 2100269228782268418, 5, '2026-09-25', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228916486153, 2100269228782268418, 1, '2026-09-28', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228916486154, 2100269228782268418, 1, '2026-09-28', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228916486155, 2100269228782268418, 1, '2026-09-28', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228979400705, 2100269228782268418, 1, '2026-09-28', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228979400706, 2100269228782268418, 1, '2026-09-28', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228979400707, 2100269228782268418, 3, '2026-09-30', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228979400708, 2100269228782268418, 3, '2026-09-30', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228979400709, 2100269228782268418, 3, '2026-09-30', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228979400710, 2100269228782268418, 3, '2026-09-30', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228979400711, 2100269228782268418, 5, '2026-10-02', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228979400712, 2100269228782268418, 5, '2026-10-02', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228979400713, 2100269228782268418, 5, '2026-10-02', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269228979400714, 2100269228782268418, 5, '2026-10-02', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269229046509569, 2100269228782268418, 1, '2026-10-05', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269229046509570, 2100269228782268418, 1, '2026-10-05', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269229046509571, 2100269228782268418, 1, '2026-10-05', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269229046509572, 2100269228782268418, 1, '2026-10-05', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269229046509573, 2100269228782268418, 1, '2026-10-05', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269229046509574, 2100269228782268418, 3, '2026-10-07', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269229046509575, 2100269228782268418, 3, '2026-10-07', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269229046509576, 2100269228782268418, 3, '2026-10-07', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269229046509577, 2100269228782268418, 3, '2026-10-07', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269229109424129, 2100269228782268418, 5, '2026-10-09', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269229109424130, 2100269228782268418, 5, '2026-10-09', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269229109424131, 2100269228782268418, 5, '2026-10-09', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100269229109424132, 2100269228782268418, 5, '2026-10-09', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-09-17 01:03:00', '2026-09-17 01:03:00');
INSERT INTO `training_plan_item` VALUES (2100270104095764483, 2100270104095764482, 1, '2026-09-14', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104095764484, 2100270104095764482, 1, '2026-09-14', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104162873345, 2100270104095764482, 1, '2026-09-14', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104162873346, 2100270104095764482, 1, '2026-09-14', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104162873347, 2100270104095764482, 1, '2026-09-14', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104162873348, 2100270104095764482, 3, '2026-09-16', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104162873349, 2100270104095764482, 3, '2026-09-16', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104162873350, 2100270104095764482, 3, '2026-09-16', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104242565122, 2100270104095764482, 3, '2026-09-16', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104242565123, 2100270104095764482, 5, '2026-09-18', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104242565124, 2100270104095764482, 5, '2026-09-18', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104242565125, 2100270104095764482, 5, '2026-09-18', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104242565126, 2100270104095764482, 5, '2026-09-18', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104242565127, 2100270104095764482, 1, '2026-09-21', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104305479681, 2100270104095764482, 1, '2026-09-21', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104305479682, 2100270104095764482, 1, '2026-09-21', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104305479683, 2100270104095764482, 1, '2026-09-21', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104305479684, 2100270104095764482, 1, '2026-09-21', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104360005634, 2100270104095764482, 3, '2026-09-23', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104360005635, 2100270104095764482, 3, '2026-09-23', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104360005636, 2100270104095764482, 3, '2026-09-23', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104360005637, 2100270104095764482, 3, '2026-09-23', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104360005638, 2100270104095764482, 5, '2026-09-25', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104414531586, 2100270104095764482, 5, '2026-09-25', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104414531587, 2100270104095764482, 5, '2026-09-25', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104414531588, 2100270104095764482, 5, '2026-09-25', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104414531589, 2100270104095764482, 1, '2026-09-28', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104473251842, 2100270104095764482, 1, '2026-09-28', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104473251843, 2100270104095764482, 1, '2026-09-28', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104473251844, 2100270104095764482, 1, '2026-09-28', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104473251845, 2100270104095764482, 1, '2026-09-28', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104473251846, 2100270104095764482, 3, '2026-09-30', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104473251847, 2100270104095764482, 3, '2026-09-30', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104536166401, 2100270104095764482, 3, '2026-09-30', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104536166402, 2100270104095764482, 3, '2026-09-30', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104536166403, 2100270104095764482, 5, '2026-10-02', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104536166404, 2100270104095764482, 5, '2026-10-02', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104599080962, 2100270104095764482, 5, '2026-10-02', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104599080963, 2100270104095764482, 5, '2026-10-02', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104599080964, 2100270104095764482, 1, '2026-10-05', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104599080965, 2100270104095764482, 1, '2026-10-05', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104599080966, 2100270104095764482, 1, '2026-10-05', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104599080967, 2100270104095764482, 1, '2026-10-05', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104599080968, 2100270104095764482, 1, '2026-10-05', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104661995521, 2100270104095764482, 3, '2026-10-07', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104661995522, 2100270104095764482, 3, '2026-10-07', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104661995523, 2100270104095764482, 3, '2026-10-07', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104661995524, 2100270104095764482, 3, '2026-10-07', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104661995525, 2100270104095764482, 5, '2026-10-09', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104733298689, 2100270104095764482, 5, '2026-10-09', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104733298690, 2100270104095764482, 5, '2026-10-09', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2100270104733298691, 2100270104095764482, 5, '2026-10-09', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-09-17 01:06:29', '2026-09-17 01:06:29');
INSERT INTO `training_plan_item` VALUES (2108204660849479682, 2108204660849479681, 2, '2026-10-06', 2005, '臀桥', 3, 12, NULL, 45, 1, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204660912394241, 2108204660849479681, 2, '2026-10-06', 2008, '卷腹', 3, 12, NULL, 45, 2, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204660912394242, 2108204660849479681, 2, '2026-10-06', 2013, '侧卧抬腿', 3, 12, NULL, 45, 3, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204660912394243, 2108204660849479681, 2, '2026-10-06', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204660912394244, 2108204660849479681, 2, '2026-10-06', 2018, '肩颈拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204660979503106, 2108204660849479681, 4, '2026-10-08', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 1, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204660979503107, 2108204660849479681, 4, '2026-10-08', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204660979503108, 2108204660849479681, 4, '2026-10-08', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204660979503109, 2108204660849479681, 4, '2026-10-08', 2007, '标准俯卧撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204660979503110, 2108204660849479681, 4, '2026-10-08', 2018, '肩颈拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204660979503111, 2108204660849479681, 6, '2026-10-10', 2018, '肩颈拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204660979503112, 2108204660849479681, 6, '2026-10-10', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661042417665, 2108204660849479681, 6, '2026-10-10', 2020, '下肢拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661042417666, 2108204660849479681, 6, '2026-10-10', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661042417667, 2108204660849479681, 2, '2026-10-13', 2005, '臀桥', 3, 12, NULL, 45, 1, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661042417668, 2108204660849479681, 2, '2026-10-13', 2008, '卷腹', 3, 12, NULL, 45, 2, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661042417669, 2108204660849479681, 2, '2026-10-13', 2013, '侧卧抬腿', 3, 12, NULL, 45, 3, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661042417670, 2108204660849479681, 2, '2026-10-13', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661042417671, 2108204660849479681, 2, '2026-10-13', 2018, '肩颈拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661042417672, 2108204660849479681, 4, '2026-10-15', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 1, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661105332226, 2108204660849479681, 4, '2026-10-15', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661105332227, 2108204660849479681, 4, '2026-10-15', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661105332228, 2108204660849479681, 4, '2026-10-15', 2007, '标准俯卧撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661105332229, 2108204660849479681, 4, '2026-10-15', 2018, '肩颈拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661105332230, 2108204660849479681, 6, '2026-10-17', 2018, '肩颈拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661105332231, 2108204660849479681, 6, '2026-10-17', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661105332232, 2108204660849479681, 6, '2026-10-17', 2020, '下肢拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661168246786, 2108204660849479681, 6, '2026-10-17', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661168246787, 2108204660849479681, 2, '2026-10-20', 2005, '臀桥', 3, 12, NULL, 45, 1, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661168246788, 2108204660849479681, 2, '2026-10-20', 2008, '卷腹', 3, 12, NULL, 45, 2, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661168246789, 2108204660849479681, 2, '2026-10-20', 2013, '侧卧抬腿', 3, 12, NULL, 45, 3, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661168246790, 2108204660849479681, 2, '2026-10-20', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661168246791, 2108204660849479681, 2, '2026-10-20', 2018, '肩颈拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661235355649, 2108204660849479681, 4, '2026-10-22', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 1, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661235355650, 2108204660849479681, 4, '2026-10-22', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661235355651, 2108204660849479681, 4, '2026-10-22', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661235355652, 2108204660849479681, 4, '2026-10-22', 2007, '标准俯卧撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661235355653, 2108204660849479681, 4, '2026-10-22', 2018, '肩颈拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661235355654, 2108204660849479681, 6, '2026-10-24', 2018, '肩颈拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661235355655, 2108204660849479681, 6, '2026-10-24', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661302464513, 2108204660849479681, 6, '2026-10-24', 2020, '下肢拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661302464514, 2108204660849479681, 6, '2026-10-24', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661302464515, 2108204660849479681, 2, '2026-10-27', 2005, '臀桥', 3, 12, NULL, 45, 1, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661302464516, 2108204660849479681, 2, '2026-10-27', 2008, '卷腹', 3, 12, NULL, 45, 2, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661365379074, 2108204660849479681, 2, '2026-10-27', 2013, '侧卧抬腿', 3, 12, NULL, 45, 3, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661365379075, 2108204660849479681, 2, '2026-10-27', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661365379076, 2108204660849479681, 2, '2026-10-27', 2018, '肩颈拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661365379077, 2108204660849479681, 4, '2026-10-29', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 1, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661365379078, 2108204660849479681, 4, '2026-10-29', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661432487937, 2108204660849479681, 4, '2026-10-29', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661432487938, 2108204660849479681, 4, '2026-10-29', 2007, '标准俯卧撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661432487939, 2108204660849479681, 4, '2026-10-29', 2018, '肩颈拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661432487940, 2108204660849479681, 6, '2026-10-31', 2018, '肩颈拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661432487941, 2108204660849479681, 6, '2026-10-31', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661432487942, 2108204660849479681, 6, '2026-10-31', 2020, '下肢拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2108204661499596801, 2108204660849479681, 6, '2026-10-31', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-10-08 22:35:34', '2026-10-08 22:35:34');
INSERT INTO `training_plan_item` VALUES (2120940221024460801, 2120940220982517762, 1, '2026-11-09', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221024460802, 2120940220982517762, 1, '2026-11-09', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221024460803, 2120940220982517762, 1, '2026-11-09', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221024460804, 2120940220982517762, 1, '2026-11-09', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221024460805, 2120940220982517762, 1, '2026-11-09', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221087375362, 2120940220982517762, 3, '2026-11-11', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221087375363, 2120940220982517762, 3, '2026-11-11', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221087375364, 2120940220982517762, 3, '2026-11-11', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221087375365, 2120940220982517762, 3, '2026-11-11', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221087375366, 2120940220982517762, 5, '2026-11-13', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221087375367, 2120940220982517762, 5, '2026-11-13', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221087375368, 2120940220982517762, 5, '2026-11-13', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221087375369, 2120940220982517762, 5, '2026-11-13', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221087375370, 2120940220982517762, 1, '2026-11-16', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221154484225, 2120940220982517762, 1, '2026-11-16', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221154484226, 2120940220982517762, 1, '2026-11-16', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221154484227, 2120940220982517762, 1, '2026-11-16', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221154484228, 2120940220982517762, 1, '2026-11-16', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221154484229, 2120940220982517762, 3, '2026-11-18', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221154484230, 2120940220982517762, 3, '2026-11-18', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221154484231, 2120940220982517762, 3, '2026-11-18', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221154484232, 2120940220982517762, 3, '2026-11-18', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221154484233, 2120940220982517762, 5, '2026-11-20', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221213204482, 2120940220982517762, 5, '2026-11-20', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221213204483, 2120940220982517762, 5, '2026-11-20', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221213204484, 2120940220982517762, 5, '2026-11-20', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221213204485, 2120940220982517762, 1, '2026-11-23', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221213204486, 2120940220982517762, 1, '2026-11-23', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221213204487, 2120940220982517762, 1, '2026-11-23', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221280313345, 2120940220982517762, 1, '2026-11-23', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221280313346, 2120940220982517762, 1, '2026-11-23', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221280313347, 2120940220982517762, 3, '2026-11-25', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221280313348, 2120940220982517762, 3, '2026-11-25', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221280313349, 2120940220982517762, 3, '2026-11-25', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221280313350, 2120940220982517762, 3, '2026-11-25', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221280313351, 2120940220982517762, 5, '2026-11-27', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221280313352, 2120940220982517762, 5, '2026-11-27', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221280313353, 2120940220982517762, 5, '2026-11-27', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221280313354, 2120940220982517762, 5, '2026-11-27', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221280313355, 2120940220982517762, 1, '2026-11-30', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221347422210, 2120940220982517762, 1, '2026-11-30', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221347422211, 2120940220982517762, 1, '2026-11-30', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221347422212, 2120940220982517762, 1, '2026-11-30', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221347422213, 2120940220982517762, 1, '2026-11-30', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221347422214, 2120940220982517762, 3, '2026-12-02', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221347422215, 2120940220982517762, 3, '2026-12-02', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221347422216, 2120940220982517762, 3, '2026-12-02', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221347422217, 2120940220982517762, 3, '2026-12-02', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221347422218, 2120940220982517762, 5, '2026-12-04', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221410336770, 2120940220982517762, 5, '2026-12-04', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221410336771, 2120940220982517762, 5, '2026-12-04', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940221410336772, 2120940220982517762, 5, '2026-12-04', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-11-13 02:02:08', '2026-11-13 02:02:08');
INSERT INTO `training_plan_item` VALUES (2120940255338061826, 2120940255338061825, 1, '2026-11-09', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255338061827, 2120940255338061825, 1, '2026-11-09', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255338061828, 2120940255338061825, 1, '2026-11-09', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255338061829, 2120940255338061825, 1, '2026-11-09', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255338061830, 2120940255338061825, 1, '2026-11-09', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255338061831, 2120940255338061825, 3, '2026-11-11', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255409364994, 2120940255338061825, 3, '2026-11-11', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255409364995, 2120940255338061825, 3, '2026-11-11', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255539388417, 2120940255338061825, 3, '2026-11-11', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255665217538, 2120940255338061825, 5, '2026-11-13', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'DONE', '2026-11-13 02:02:17', '2026-11-13 02:02:38');
INSERT INTO `training_plan_item` VALUES (2120940255665217539, 2120940255338061825, 5, '2026-11-13', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'DONE', '2026-11-13 02:02:17', '2026-11-13 02:11:00');
INSERT INTO `training_plan_item` VALUES (2120940255665217540, 2120940255338061825, 5, '2026-11-13', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255665217541, 2120940255338061825, 5, '2026-11-13', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255665217542, 2120940255338061825, 1, '2026-11-16', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255665217543, 2120940255338061825, 1, '2026-11-16', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255665217544, 2120940255338061825, 1, '2026-11-16', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255665217545, 2120940255338061825, 1, '2026-11-16', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255665217546, 2120940255338061825, 1, '2026-11-16', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255665217547, 2120940255338061825, 3, '2026-11-18', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255665217548, 2120940255338061825, 3, '2026-11-18', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255665217549, 2120940255338061825, 3, '2026-11-18', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255665217550, 2120940255338061825, 3, '2026-11-18', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255665217551, 2120940255338061825, 5, '2026-11-20', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255665217552, 2120940255338061825, 5, '2026-11-20', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255665217553, 2120940255338061825, 5, '2026-11-20', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255728132098, 2120940255338061825, 5, '2026-11-20', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255728132099, 2120940255338061825, 1, '2026-11-23', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255728132100, 2120940255338061825, 1, '2026-11-23', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255728132101, 2120940255338061825, 1, '2026-11-23', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255728132102, 2120940255338061825, 1, '2026-11-23', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255728132103, 2120940255338061825, 1, '2026-11-23', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255728132104, 2120940255338061825, 3, '2026-11-25', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255728132105, 2120940255338061825, 3, '2026-11-25', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255728132106, 2120940255338061825, 3, '2026-11-25', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255728132107, 2120940255338061825, 3, '2026-11-25', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255728132108, 2120940255338061825, 5, '2026-11-27', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255728132109, 2120940255338061825, 5, '2026-11-27', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255728132110, 2120940255338061825, 5, '2026-11-27', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255728132111, 2120940255338061825, 5, '2026-11-27', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255728132112, 2120940255338061825, 1, '2026-11-30', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255728132113, 2120940255338061825, 1, '2026-11-30', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255728132114, 2120940255338061825, 1, '2026-11-30', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255795240962, 2120940255338061825, 1, '2026-11-30', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255795240963, 2120940255338061825, 1, '2026-11-30', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255795240964, 2120940255338061825, 3, '2026-12-02', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255795240965, 2120940255338061825, 3, '2026-12-02', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255795240966, 2120940255338061825, 3, '2026-12-02', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255795240967, 2120940255338061825, 3, '2026-12-02', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255795240968, 2120940255338061825, 5, '2026-12-04', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255795240969, 2120940255338061825, 5, '2026-12-04', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255795240970, 2120940255338061825, 5, '2026-12-04', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120940255795240971, 2120940255338061825, 5, '2026-12-04', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-11-13 02:02:17', '2026-11-13 02:02:17');
INSERT INTO `training_plan_item` VALUES (2120942824261181441, 2120942824194072577, 1, '2026-11-09', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824261181442, 2120942824194072577, 1, '2026-11-09', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824261181443, 2120942824194072577, 1, '2026-11-09', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824261181444, 2120942824194072577, 1, '2026-11-09', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824261181445, 2120942824194072577, 1, '2026-11-09', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824261181446, 2120942824194072577, 3, '2026-11-11', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824261181447, 2120942824194072577, 3, '2026-11-11', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824261181448, 2120942824194072577, 3, '2026-11-11', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824261181449, 2120942824194072577, 3, '2026-11-11', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824261181450, 2120942824194072577, 5, '2026-11-13', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824261181451, 2120942824194072577, 5, '2026-11-13', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824261181452, 2120942824194072577, 5, '2026-11-13', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824261181453, 2120942824194072577, 5, '2026-11-13', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824261181454, 2120942824194072577, 1, '2026-11-16', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824324096001, 2120942824194072577, 1, '2026-11-16', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824324096002, 2120942824194072577, 1, '2026-11-16', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824324096003, 2120942824194072577, 1, '2026-11-16', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824324096004, 2120942824194072577, 1, '2026-11-16', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824324096005, 2120942824194072577, 3, '2026-11-18', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824324096006, 2120942824194072577, 3, '2026-11-18', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824324096007, 2120942824194072577, 3, '2026-11-18', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824324096008, 2120942824194072577, 3, '2026-11-18', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824324096009, 2120942824194072577, 5, '2026-11-20', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824324096010, 2120942824194072577, 5, '2026-11-20', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824324096011, 2120942824194072577, 5, '2026-11-20', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824324096012, 2120942824194072577, 5, '2026-11-20', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824387010561, 2120942824194072577, 1, '2026-11-23', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824387010562, 2120942824194072577, 1, '2026-11-23', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824387010563, 2120942824194072577, 1, '2026-11-23', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824387010564, 2120942824194072577, 1, '2026-11-23', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824387010565, 2120942824194072577, 1, '2026-11-23', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824387010566, 2120942824194072577, 3, '2026-11-25', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824387010567, 2120942824194072577, 3, '2026-11-25', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824387010568, 2120942824194072577, 3, '2026-11-25', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824387010569, 2120942824194072577, 3, '2026-11-25', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824387010570, 2120942824194072577, 5, '2026-11-27', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824387010571, 2120942824194072577, 5, '2026-11-27', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824387010572, 2120942824194072577, 5, '2026-11-27', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824387010573, 2120942824194072577, 5, '2026-11-27', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824449925122, 2120942824194072577, 1, '2026-11-30', 2008, '卷腹', 3, 12, NULL, 45, 1, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824449925123, 2120942824194072577, 1, '2026-11-30', 2012, '靠墙静蹲', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824449925124, 2120942824194072577, 1, '2026-11-30', 2014, '站姿提踵', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824449925125, 2120942824194072577, 1, '2026-11-30', 2009, '平板支撑', 3, 10, NULL, 45, 4, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824449925126, 2120942824194072577, 1, '2026-11-30', 2020, '下肢拉伸', 2, NULL, 30, 15, 5, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824449925127, 2120942824194072577, 3, '2026-12-02', 2020, '下肢拉伸', 2, NULL, 30, 15, 1, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824449925128, 2120942824194072577, 3, '2026-12-02', 2005, '臀桥', 3, 12, NULL, 45, 2, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824449925129, 2120942824194072577, 3, '2026-12-02', 2006, '跪姿俯卧撑', 3, 12, NULL, 45, 3, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824449925130, 2120942824194072577, 3, '2026-12-02', 2013, '侧卧抬腿', 3, 12, NULL, 45, 4, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824449925131, 2120942824194072577, 5, '2026-12-04', 2007, '标准俯卧撑', 3, 10, NULL, 45, 1, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824449925132, 2120942824194072577, 5, '2026-12-04', 2018, '肩颈拉伸', 2, NULL, 30, 15, 2, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824449925133, 2120942824194072577, 5, '2026-12-04', 2019, '猫牛式拉伸', 2, NULL, 30, 15, 3, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');
INSERT INTO `training_plan_item` VALUES (2120942824517033985, 2120942824194072577, 5, '2026-12-04', 2023, '瑜伽拜日式', 2, NULL, 45, 20, 4, 'PENDING', '2026-11-13 02:12:29', '2026-11-13 02:12:29');

-- ----------------------------
-- Table structure for user_account
-- ----------------------------
DROP TABLE IF EXISTS `user_account`;
CREATE TABLE `user_account`  (
  `id` bigint NOT NULL COMMENT '主键',
  `username` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '登录账号',
  `password_hash` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'BCrypt 密码散列',
  `nickname` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '' COMMENT '昵称',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '手机号',
  `role` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'USER' COMMENT '角色：USER / ADMIN',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1 启用、0 禁用',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NOT NULL DEFAULT 0 COMMENT '逻辑删除：0 正常、1 删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_user_account_username`(`username` ASC) USING BTREE,
  INDEX `idx_user_account_role`(`role` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户账号' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user_account
-- ----------------------------
INSERT INTO `user_account` VALUES (1, 'admin', '$2a$10$YzHrUnbQhVJ9Aza4tEdqQuUtVMhGr6iy.5WHZFLO1Bqun9SH2Eaxa', '系统管理员', '13800000000', 'ADMIN', 1, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `user_account` VALUES (2, 'demo', '$2a$10$YzHrUnbQhVJ9Aza4tEdqQuUtVMhGr6iy.5WHZFLO1Bqun9SH2Eaxa', '演示用户', '13900000000', 'USER', 1, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `user_account` VALUES (3, 'demo02', '$2a$10$YzHrUnbQhVJ9Aza4tEdqQuUtVMhGr6iy.5WHZFLO1Bqun9SH2Eaxa', '演示用户二', '13700000000', 'USER', 1, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `user_account` VALUES (940001, 'coach_demo', '$2a$10$YzHrUnbQhVJ9Aza4tEdqQuUtVMhGr6iy.5WHZFLO1Bqun9SH2Eaxa', '林教练', NULL, 'COACH', 1, '2026-11-15 04:07:14', '2026-11-15 04:07:14', 0);
INSERT INTO `user_account` VALUES (940002, 'wellness_demo', '$2a$10$YzHrUnbQhVJ9Aza4tEdqQuUtVMhGr6iy.5WHZFLO1Bqun9SH2Eaxa', '运动演示用户', NULL, 'USER', 1, '2026-11-15 04:07:14', '2026-11-15 04:07:14', 0);
INSERT INTO `user_account` VALUES (2100264976882188290, 'e2e004604', '$2a$10$R3OJrjc0fItpWK34VBdpR.4/XArnapwzICHn1IyqCuG.bT/5vnYIG', '端到端测试', '13600000001', 'USER', 1, '2026-09-17 00:46:06', '2026-09-17 00:46:06', 0);
INSERT INTO `user_account` VALUES (2100267910680395777, 'apptest165648', '$2a$10$5HrOSzKcSOKRDQr.ryoMfuIdHhpSNQXsIldO0Q1wuRuM9nB.K8cqW', 'App 闭环测试', '13500000000', 'USER', 1, '2026-09-17 00:57:46', '2026-09-17 00:57:46', 0);
INSERT INTO `user_account` VALUES (2100270099523973122, 'apptest170625', '$2a$10$UNshcGP0D0Yq/qbx.7dlP.Tl15eBsPzYqXhY4STolwHkpHlZcK3VC', 'App 闭环测试', '13500000000', 'USER', 1, '2026-09-17 01:06:27', '2026-09-17 01:06:27', 0);
INSERT INTO `user_account` VALUES (2100270763390021634, 'bpuiy', '$2a$10$SdMHTMRRXdMg6gVWALjp2OZmFCBa8ORDsOQraTMF6VmhZ2luwOhzC', 'bpuiy', NULL, 'USER', 1, '2026-09-17 01:09:06', '2026-09-17 01:09:06', 0);
INSERT INTO `user_account` VALUES (2108204657347235841, 'live223533', '$2a$10$q7650/boZJQGX58XPKZseOWbktcnLjoYMhtAPhPyFws2VlrWcntF6', '实时核验', '13100000000', 'USER', 1, '2026-10-08 22:35:34', '2026-10-08 22:35:34', 0);

-- ----------------------------
-- Table structure for user_message
-- ----------------------------
DROP TABLE IF EXISTS `user_message`;
CREATE TABLE `user_message`  (
  `id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `sender_id` bigint NOT NULL,
  `task_date` date NOT NULL,
  `title` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `content` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `is_read` tinyint NOT NULL DEFAULT 0,
  `read_at` datetime NULL DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_message_user_time`(`user_id` ASC, `created_at` ASC) USING BTREE,
  INDEX `idx_message_sender_student`(`sender_id` ASC, `user_id` ASC, `created_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '教练站内任务提醒' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user_message
-- ----------------------------
INSERT INTO `user_message` VALUES (2121719016526475266, 940002, 940001, '2026-11-15', '今日训练提醒', '新功能验收：记得完成今天的训练', 1, '2026-11-15 05:36:49', '2026-11-15 05:36:47');

-- ----------------------------
-- Table structure for user_profile
-- ----------------------------
DROP TABLE IF EXISTS `user_profile`;
CREATE TABLE `user_profile`  (
  `id` bigint NOT NULL COMMENT '主键',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `gender` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'UNKNOWN' COMMENT '性别：MALE / FEMALE / UNKNOWN',
  `age` int NULL DEFAULT NULL COMMENT '年龄',
  `height_cm` decimal(5, 1) NULL DEFAULT NULL COMMENT '身高（cm）',
  `weight_kg` decimal(5, 1) NULL DEFAULT NULL COMMENT '体重（kg）',
  `body_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '身体类型：STRAIGHT / PEAR / HOURGLASS / APPLE',
  `primary_goal` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '主目标：LOSE_FAT / BUILD_MUSCLE / CARDIO / POSTURE / LOCAL_STRENGTH / DAILY_FITNESS',
  `sub_goals` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '次目标，逗号分隔',
  `focus_parts` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '重点部位，逗号分隔：ABDOMEN,LEG,HIP,ARM,BACK,SHOULDER_NECK,FULL_BODY',
  `sport_types` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '偏好运动类型，逗号分隔：CARDIO,STRENGTH,STRETCH,RUNNING,HIIT,YOGA',
  `weekly_days` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '每周训练日，逗号分隔：1,3,5 表示周一三五',
  `daily_minutes` int NULL DEFAULT NULL COMMENT '每日运动时长（分钟）',
  `remind_enabled` tinyint NOT NULL DEFAULT 0 COMMENT '是否开启训练提醒：1 开、0 关',
  `remind_time` varchar(5) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '提醒时间 HH:mm',
  `injuries` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '伤病：KNEE,WAIST,SHOULDER,WRIST,CARDIO,NONE',
  `train_limits` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '训练限制：SMALL_SPACE,NO_NOISE,NO_JUMP,NO_EQUIPMENT,DORM',
  `profile_completed` tinyint NOT NULL DEFAULT 0 COMMENT '建档是否完成：1 完成、0 未完成',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NOT NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_user_profile_user`(`user_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户档案（建档问卷合并表）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user_profile
-- ----------------------------
INSERT INTO `user_profile` VALUES (4001, 2, 'MALE', 28, 175.0, 78.0, 'APPLE', 'LOSE_FAT', 'CARDIO,DAILY_FITNESS', 'ABDOMEN,LEG', 'CARDIO,STRENGTH,STRETCH', '1,3,5', 30, 1, '20:30', 'KNEE', 'DORM,NO_JUMP,NO_EQUIPMENT', 1, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `user_profile` VALUES (4002, 3, 'FEMALE', 24, 163.0, 52.0, 'PEAR', 'BUILD_MUSCLE', 'POSTURE', 'HIP,ARM', 'STRENGTH,STRETCH', '2,4,6', 40, 0, NULL, 'NONE', 'HOME', 1, '2026-09-16 20:56:13', '2026-09-16 20:56:13', 0);
INSERT INTO `user_profile` VALUES (941001, 940002, 'MALE', 25, 175.0, 70.0, 'STRAIGHT', 'DAILY_FITNESS', NULL, 'FULL_BODY', 'RUNNING,STRENGTH', '1,2,3,4,5,6,7', 30, 0, NULL, 'NONE', NULL, 1, '2026-11-15 04:07:15', '2026-11-15 04:07:15', 0);
INSERT INTO `user_profile` VALUES (2100264979314884610, 2100264976882188290, 'MALE', 28, 175.0, 76.5, 'APPLE', 'LOSE_FAT', 'DAILY_FITNESS', 'ABDOMEN,LEG', 'CARDIO,STRENGTH,STRETCH', '1,3,5', 30, 1, '20:30', 'KNEE', 'DORM,NO_JUMP,NO_EQUIPMENT', 1, '2026-09-17 00:46:06', '2026-09-17 00:46:06', 0);
INSERT INTO `user_profile` VALUES (2100267912890793986, 2100267910680395777, 'MALE', 28, 175.0, 78.0, 'APPLE', 'LOSE_FAT', 'DAILY_FITNESS', 'ABDOMEN,LEG', 'CARDIO,STRENGTH,STRETCH', '1,3,5', 30, 1, '20:30', 'KNEE', 'DORM,NO_JUMP,NO_EQUIPMENT', 1, '2026-09-17 00:57:46', '2026-09-17 00:57:46', 0);
INSERT INTO `user_profile` VALUES (2100270103084937218, 2100270099523973122, 'MALE', 28, 175.0, 78.0, 'APPLE', 'LOSE_FAT', 'DAILY_FITNESS', 'ABDOMEN,LEG', 'CARDIO,STRENGTH,STRETCH', '1,3,5', 30, 1, '20:30', 'KNEE', 'DORM,NO_JUMP,NO_EQUIPMENT', 1, '2026-09-17 01:06:28', '2026-09-17 01:06:28', 0);
INSERT INTO `user_profile` VALUES (2100270764765753346, 2100270763390021634, 'UNKNOWN', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, 0, '2026-09-17 01:09:06', '2026-09-17 01:09:06', 0);
INSERT INTO `user_profile` VALUES (2108204659121426433, 2108204657347235841, 'MALE', 30, 172.0, 78.5, 'APPLE', 'LOSE_FAT', 'DAILY_FITNESS', 'ABDOMEN,HIP', 'CARDIO,STRENGTH,STRETCH', '2,4,6', 30, 1, '21:00', 'KNEE', 'DORM,NO_JUMP,NO_EQUIPMENT', 1, '2026-10-08 22:35:33', '2026-10-08 22:35:33', 0);

SET FOREIGN_KEY_CHECKS = 1;

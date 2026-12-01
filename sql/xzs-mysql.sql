-- ============================================================================
-- 学之思开源考试系统（xzs）MySQL 版数据库脚本
-- 适用版本：MySQL 5.7 / 8.0 / 8.4   字符集：utf8mb4   存储引擎：InnoDB
-- 说明：本脚本由 sql/xzs-postgresql.sql 转换而来，表结构与字段顺序保持一致。
--
-- Navicat 使用步骤：
--   1) 先建库：CREATE DATABASE `xzs` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
--   2) 双击打开 xzs 库 → 右键 → “运行 SQL 文件” → 选择本文件 → 开始
--   3) 刷新后应看到 13 张 t_ 开头的表
-- ============================================================================

-- 如果还没有建库，可以取消下面两行注释，让脚本一次性完成“建库 + 建表 + 初始数据”
-- CREATE DATABASE IF NOT EXISTS `xzs` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
-- USE `xzs`;

SET NAMES utf8mb4;

-- ----------------------------
-- 试卷表
-- ----------------------------
DROP TABLE IF EXISTS `t_exam_paper`;
CREATE TABLE `t_exam_paper` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '试卷id',
  `name` varchar(255) DEFAULT NULL COMMENT '试卷名称',
  `subject_id` int DEFAULT NULL COMMENT '学科id，对应 t_subject.id',
  `paper_type` int DEFAULT NULL COMMENT '试卷类型：1固定试卷 4时段试卷 6任务试卷',
  `grade_level` int DEFAULT NULL COMMENT '年级',
  `score` int DEFAULT NULL COMMENT '试卷总分',
  `question_count` int DEFAULT NULL COMMENT '题目数量',
  `suggest_time` int DEFAULT NULL COMMENT '建议时长（分钟）',
  `limit_start_time` datetime DEFAULT NULL COMMENT '时段试卷开始时间',
  `limit_end_time` datetime DEFAULT NULL COMMENT '时段试卷结束时间',
  `frame_text_content_id` int DEFAULT NULL COMMENT '试卷框架内容，对应 t_text_content.id',
  `create_user` int DEFAULT NULL COMMENT '创建人id',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `deleted` tinyint(1) DEFAULT 0 COMMENT '是否删除：0否 1是',
  `task_exam_id` int DEFAULT NULL COMMENT '所属任务id，对应 t_task_exam.id',
  PRIMARY KEY (`id`),
  KEY `idx_exam_paper_subject` (`subject_id`),
  KEY `idx_exam_paper_task` (`task_exam_id`),
  KEY `idx_exam_paper_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='试卷表';

-- ----------------------------
-- 试卷答题表（一次答卷）
-- ----------------------------
DROP TABLE IF EXISTS `t_exam_paper_answer`;
CREATE TABLE `t_exam_paper_answer` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '答卷id',
  `exam_paper_id` int DEFAULT NULL COMMENT '试卷id',
  `paper_name` varchar(255) DEFAULT NULL COMMENT '试卷名称（冗余）',
  `paper_type` int DEFAULT NULL COMMENT '试卷类型',
  `subject_id` int DEFAULT NULL COMMENT '学科id',
  `system_score` int DEFAULT NULL COMMENT '系统判分',
  `user_score` int DEFAULT NULL COMMENT '用户得分',
  `paper_score` int DEFAULT NULL COMMENT '试卷总分',
  `question_correct` int DEFAULT NULL COMMENT '答对题数',
  `question_count` int DEFAULT NULL COMMENT '题目总数',
  `do_time` int DEFAULT NULL COMMENT '作答时长（秒）',
  `status` int DEFAULT NULL COMMENT '状态：1待批改 2完成',
  `create_user` int DEFAULT NULL COMMENT '作答用户id',
  `create_time` datetime DEFAULT NULL COMMENT '交卷时间',
  `task_exam_id` int DEFAULT NULL COMMENT '所属任务id',
  PRIMARY KEY (`id`),
  KEY `idx_exam_paper_answer_paper` (`exam_paper_id`),
  KEY `idx_exam_paper_answer_user` (`create_user`),
  KEY `idx_exam_paper_answer_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='试卷答题表';

-- ----------------------------
-- 试卷题目作答表（每道题的作答明细）
-- ----------------------------
DROP TABLE IF EXISTS `t_exam_paper_question_customer_answer`;
CREATE TABLE `t_exam_paper_question_customer_answer` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `question_id` int DEFAULT NULL COMMENT '题目id',
  `exam_paper_id` int DEFAULT NULL COMMENT '试卷id',
  `exam_paper_answer_id` int DEFAULT NULL COMMENT '答卷id，对应 t_exam_paper_answer.id',
  `question_type` int DEFAULT NULL COMMENT '题目类型：1单选 2多选 3判断 4填空 5简答',
  `subject_id` int DEFAULT NULL COMMENT '学科id',
  `customer_score` int DEFAULT NULL COMMENT '该题得分',
  `question_score` int DEFAULT NULL COMMENT '该题分值',
  `question_text_content_id` int DEFAULT NULL COMMENT '题目内容id',
  `answer` varchar(255) DEFAULT NULL COMMENT '用户作答内容（客观题）',
  `text_content_id` int DEFAULT NULL COMMENT '主观题作答内容id，对应 t_text_content.id',
  `do_right` tinyint(1) DEFAULT 0 COMMENT '是否答对：0否 1是',
  `create_user` int DEFAULT NULL COMMENT '作答用户id',
  `create_time` datetime DEFAULT NULL COMMENT '作答时间',
  `item_order` int DEFAULT NULL COMMENT '题目顺序',
  PRIMARY KEY (`id`),
  KEY `idx_qca_paper_answer` (`exam_paper_answer_id`),
  KEY `idx_qca_question` (`question_id`),
  KEY `idx_qca_user` (`create_user`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='试卷题目作答明细表';

-- ----------------------------
-- 消息表
-- ----------------------------
DROP TABLE IF EXISTS `t_message`;
CREATE TABLE `t_message` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '消息id',
  `title` varchar(255) DEFAULT NULL COMMENT '标题',
  `content` varchar(500) DEFAULT NULL COMMENT '内容',
  `send_user_id` int DEFAULT NULL COMMENT '发送人id',
  `send_user_name` varchar(255) DEFAULT NULL COMMENT '发送人用户名',
  `send_real_name` varchar(255) DEFAULT NULL COMMENT '发送人姓名',
  `read_count` int DEFAULT NULL COMMENT '已读人数',
  `receive_user_count` int DEFAULT NULL COMMENT '接收人数',
  `create_time` datetime DEFAULT NULL COMMENT '发送时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='消息表';

-- ----------------------------
-- 消息接收表
-- ----------------------------
DROP TABLE IF EXISTS `t_message_user`;
CREATE TABLE `t_message_user` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `message_id` int DEFAULT NULL COMMENT '消息id',
  `receive_user_id` int DEFAULT NULL COMMENT '接收人id',
  `receive_user_name` varchar(255) DEFAULT NULL COMMENT '接收人用户名',
  `receive_real_name` varchar(255) DEFAULT NULL COMMENT '接收人姓名',
  `readed` tinyint(1) DEFAULT 0 COMMENT '是否已读：0否 1是',
  `read_time` datetime DEFAULT NULL COMMENT '阅读时间',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_message_user_message` (`message_id`),
  KEY `idx_message_user_receive` (`receive_user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='消息接收表';

-- ----------------------------
-- 题目表
-- ----------------------------
DROP TABLE IF EXISTS `t_question`;
CREATE TABLE `t_question` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '题目id',
  `question_type` int DEFAULT NULL COMMENT '题目类型：1单选 2多选 3判断 4填空 5简答',
  `subject_id` int DEFAULT NULL COMMENT '学科id',
  `score` int DEFAULT NULL COMMENT '分值',
  `grade_level` int DEFAULT NULL COMMENT '年级',
  `difficult` int DEFAULT NULL COMMENT '难度：1~5',
  `correct` text COMMENT '正确答案',
  `info_text_content_id` int DEFAULT NULL COMMENT '题干内容id，对应 t_text_content.id',
  `create_user` int DEFAULT NULL COMMENT '创建人id',
  `status` int DEFAULT NULL COMMENT '状态：1正常 2发布',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `deleted` tinyint(1) DEFAULT 0 COMMENT '是否删除：0否 1是',
  PRIMARY KEY (`id`),
  KEY `idx_question_subject` (`subject_id`),
  KEY `idx_question_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='题目表';

-- ----------------------------
-- 学科表
-- ----------------------------
DROP TABLE IF EXISTS `t_subject`;
CREATE TABLE `t_subject` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '学科id',
  `name` varchar(255) DEFAULT NULL COMMENT '学科名称',
  `level` int DEFAULT NULL COMMENT '学段',
  `level_name` varchar(255) DEFAULT NULL COMMENT '学段名称',
  `item_order` int DEFAULT NULL COMMENT '排序',
  `deleted` tinyint(1) DEFAULT 0 COMMENT '是否删除：0否 1是',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='学科表';

-- ----------------------------
-- 任务表
-- ----------------------------
DROP TABLE IF EXISTS `t_task_exam`;
CREATE TABLE `t_task_exam` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '任务id',
  `title` varchar(255) DEFAULT NULL COMMENT '任务标题',
  `grade_level` int DEFAULT NULL COMMENT '年级',
  `frame_text_content_id` int DEFAULT NULL COMMENT '任务框架内容id',
  `create_user` int DEFAULT NULL COMMENT '创建人id',
  `create_user_name` varchar(255) DEFAULT NULL COMMENT '创建人用户名',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `deleted` tinyint(1) DEFAULT 0 COMMENT '是否删除：0否 1是',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='任务表';

-- ----------------------------
-- 任务答卷表
-- ----------------------------
DROP TABLE IF EXISTS `t_task_exam_customer_answer`;
CREATE TABLE `t_task_exam_customer_answer` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `task_exam_id` int DEFAULT NULL COMMENT '任务id',
  `text_content_id` int DEFAULT NULL COMMENT '任务作答内容id，对应 t_text_content.id',
  `create_user` int DEFAULT NULL COMMENT '用户id',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_teca_task` (`task_exam_id`),
  KEY `idx_teca_user` (`create_user`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='任务答卷表';

-- ----------------------------
-- 富文本内容表（题干、选项、解析、试卷框架等）
-- ----------------------------
DROP TABLE IF EXISTS `t_text_content`;
CREATE TABLE `t_text_content` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '内容id',
  `content` text COMMENT 'HTML 内容',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='富文本内容表';

-- ----------------------------
-- 用户表
-- ----------------------------
DROP TABLE IF EXISTS `t_user`;
CREATE TABLE `t_user` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '用户id',
  `user_uuid` varchar(36) DEFAULT NULL COMMENT '用户唯一标识（UUID）',
  `user_name` varchar(255) DEFAULT NULL COMMENT '用户名',
  `password` varchar(255) DEFAULT NULL COMMENT '密码（RSA 加密后的密文）',
  `real_name` varchar(255) DEFAULT NULL COMMENT '姓名',
  `age` int DEFAULT NULL COMMENT '年龄',
  `sex` int DEFAULT NULL COMMENT '性别：1男 2女',
  `birth_day` datetime DEFAULT NULL COMMENT '生日',
  `user_level` int DEFAULT NULL COMMENT '级别',
  `phone` varchar(255) DEFAULT NULL COMMENT '手机号',
  `role` int DEFAULT NULL COMMENT '角色：1学生 3管理员',
  `status` int DEFAULT NULL COMMENT '状态：1启用 2禁用',
  `image_path` varchar(255) DEFAULT NULL COMMENT '头像地址',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `modify_time` datetime DEFAULT NULL COMMENT '修改时间',
  `last_active_time` datetime DEFAULT NULL COMMENT '最后活跃时间',
  `deleted` tinyint(1) DEFAULT 0 COMMENT '是否删除：0否 1是',
  `wx_open_id` varchar(255) DEFAULT NULL COMMENT '微信 openid',
  PRIMARY KEY (`id`),
  KEY `idx_user_uuid` (`user_uuid`),
  KEY `idx_user_name` (`user_name`),
  KEY `idx_user_wx_open_id` (`wx_open_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='用户表';

-- ----------------------------
-- 用户行为日志表
-- ----------------------------
DROP TABLE IF EXISTS `t_user_event_log`;
CREATE TABLE `t_user_event_log` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` int DEFAULT NULL COMMENT '用户id',
  `user_name` varchar(255) DEFAULT NULL COMMENT '用户名',
  `real_name` varchar(255) DEFAULT NULL COMMENT '姓名',
  `content` text COMMENT '日志内容',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_event_log_user` (`user_id`),
  KEY `idx_user_event_log_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='用户行为日志表';

-- ----------------------------
-- 用户登录 token 表
-- ----------------------------
DROP TABLE IF EXISTS `t_user_token`;
CREATE TABLE `t_user_token` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `token` varchar(36) DEFAULT NULL COMMENT '登录令牌（UUID）',
  `user_id` int DEFAULT NULL COMMENT '用户id',
  `wx_open_id` varchar(255) DEFAULT NULL COMMENT '微信 openid',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `end_time` datetime DEFAULT NULL COMMENT '过期时间',
  `user_name` varchar(255) DEFAULT NULL COMMENT '用户名',
  PRIMARY KEY (`id`),
  KEY `idx_user_token_token` (`token`),
  KEY `idx_user_token_user` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='用户登录令牌表';

-- ============================================================================
-- 初始数据：内置一个管理员账号和一个学生账号
--   管理员：admin   / 密码见项目文档（默认 123456）
--   学生  ：student / 密码见项目文档（默认 123456）
-- ============================================================================
INSERT INTO `t_user` (`id`, `user_uuid`, `user_name`, `password`, `real_name`, `age`, `sex`, `birth_day`, `user_level`, `phone`, `role`, `status`, `image_path`, `create_time`, `modify_time`, `last_active_time`, `deleted`, `wx_open_id`) VALUES
(2, '55bad52c-cdf7-4321-87b8-e37d958b24cf', 'admin', 'D1AGFL+Gx37t0NPG4d6biYP5Z31cNbwhK5w1lUeiHB2zagqbk8efYfSjYoh1Z/j1dkiRjHU+b0EpwzCh8IGsksJjzD65ci5LsnodQVf4Uj6D3pwoscXGqmkjjpzvSJbx42swwNTA+QoDU8YLo7JhtbUK2X0qCjFGpd+8eJ5BGvk=', '管理员', 18, 1, '2019-09-02 00:00:00', 13, '1561651651616156', 3, 1, NULL, '2019-07-23 07:17:16', '2020-02-08 10:52:42', '2019-07-23 07:17:16', 0, NULL),
(1, 'b41eaab1-926a-4824-94e8-da9259986ab6', 'student', 'RA6atJcbedAQUA/3jTcC85RuVuedZEgkeWUCiagtwhz6SjEKerC4IvFQe1OGSvbk+tPZGfkInRrmipPgHU6tzcpaQfdJkV9cXSGoxyldrWSFxblfpGGDxVisQrtrH7N1AEyi6u3h4iYrwkf4sPV8xoU8ZpOhlKmLEjDEq/an6rQ=', '学生', 16, 2, '1979-06-05 00:00:00', 1, '19171171610', 1, 1, 'https://www.mindskip.net:9008/image/ba607a75-83ba-4530-8e23-660b72dc4953/头像.jpg', '2019-07-23 05:02:29', '2020-02-05 09:36:52', '2019-07-23 05:02:29', 0, NULL);

-- 自增起始值（与 PostgreSQL 版本中 setval 的效果一致）
ALTER TABLE `t_user` AUTO_INCREMENT = 3;

-- ============================================================================
-- 完成。共 13 张表：t_exam_paper、t_exam_paper_answer、
-- t_exam_paper_question_customer_answer、t_message、t_message_user、t_question、
-- t_subject、t_task_exam、t_task_exam_customer_answer、t_text_content、t_user、
-- t_user_event_log、t_user_token
-- ============================================================================

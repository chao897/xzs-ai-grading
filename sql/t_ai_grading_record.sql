CREATE TABLE `t_ai_grading_record` (
                                       `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
                                       `exam_paper_answer_id` int NOT NULL COMMENT '答卷主表ID',
                                       `customer_answer_id` int NOT NULL COMMENT '答卷题目明细ID(唯一业务键)',
                                       `question_id` int NOT NULL COMMENT '题目ID',
                                       `status` tinyint NOT NULL DEFAULT '1' COMMENT '批改状态：1-批改中 2-已完成 3-失败',
                                       `ai_score` int DEFAULT NULL COMMENT 'AI建议得分(10倍整数存储)',
                                       `ai_comment` text COLLATE utf8mb4_unicode_ci COMMENT 'AI批改评语与扣分说明',
                                       `model_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '调用的模型名称',
                                       `is_adopted` tinyint NOT NULL DEFAULT '0' COMMENT '教师反馈状态：0-未处理 1-一键采纳 2-人工修改',
                                       `error_msg` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '批改失败时的异常原因摘要',
                                       `cost_time_ms` int DEFAULT NULL COMMENT '单次API调用耗时(ms)',
                                       `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                       `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                       PRIMARY KEY (`id`),
                                       UNIQUE KEY `uk_customer_answer_id` (`customer_answer_id`),
                                       KEY `idx_exam_paper_answer_id` (`exam_paper_answer_id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='主观题AI智能辅助批改记录表';
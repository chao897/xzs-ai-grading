-- ============================================================================
-- 学之思（xzs）扩展演示数据 · 清理脚本
-- 由 sql/seed-extra-demo.mjs 自动生成，请勿手工修改
--
-- 作用：删除 seed-extra-mysql.sql 写入的所有数据（主键 >= 100 段），
--       保留 sql/xzs-mysql.sql 自带的 admin(2)/student(1) 与 demo-data.mjs 的数据。
-- 用法： mysql -uroot -p --default-character-set=utf8mb4 xzs < seed-extra-cleanup.sql
--       然后重新执行 seed-extra-mysql.sql 即可重置为干净的演示数据。
-- ============================================================================
SET NAMES utf8mb4;

DELETE FROM `t_user_event_log` WHERE `id` >= 100;
DELETE FROM `t_message_user` WHERE `id` >= 100;
DELETE FROM `t_message` WHERE `id` >= 100;
DELETE FROM `t_task_exam_customer_answer` WHERE `id` >= 100;
DELETE FROM `t_exam_paper_question_customer_answer` WHERE `id` >= 100;
DELETE FROM `t_exam_paper_answer` WHERE `id` >= 100;
DELETE FROM `t_task_exam` WHERE `id` >= 100;
DELETE FROM `t_exam_paper` WHERE `id` >= 100;
DELETE FROM `t_question` WHERE `id` >= 100;
DELETE FROM `t_subject` WHERE `id` >= 100;
DELETE FROM `t_text_content` WHERE `id` >= 100;
DELETE FROM `t_user` WHERE `id` >= 100;

-- 重置自增，避免下次导入主键继续膨胀
ALTER TABLE `t_subject` AUTO_INCREMENT = 100;
ALTER TABLE `t_text_content` AUTO_INCREMENT = 100;
ALTER TABLE `t_question` AUTO_INCREMENT = 100;
ALTER TABLE `t_exam_paper` AUTO_INCREMENT = 100;
ALTER TABLE `t_exam_paper_answer` AUTO_INCREMENT = 100;
ALTER TABLE `t_exam_paper_question_customer_answer` AUTO_INCREMENT = 100;
ALTER TABLE `t_task_exam` AUTO_INCREMENT = 100;
ALTER TABLE `t_task_exam_customer_answer` AUTO_INCREMENT = 100;
ALTER TABLE `t_message` AUTO_INCREMENT = 100;
ALTER TABLE `t_message_user` AUTO_INCREMENT = 100;
ALTER TABLE `t_user` AUTO_INCREMENT = 100;
ALTER TABLE `t_user_event_log` AUTO_INCREMENT = 100;

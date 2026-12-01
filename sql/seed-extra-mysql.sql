-- ============================================================================
-- 学之思（xzs）MySQL 扩展演示数据 —— 由 sql/seed-extra-demo.mjs 自动生成，请勿手工修改
--
-- 数据规模：
--   学科 9 门（一/二/三年级 × 语文/数学/英语）
--   题目 54 道（单选/多选/判断/填空/简答）
--   试卷 9 张（固定 5 / 时段 3 / 任务 1）
--   用户 8 名学生 + 1 名管理员（密码统一 123456）
--   答卷 15 份 / 逐题作答 92 条
--   任务 1 个 / 消息 4 条 / 行为日志 49 条
--
-- 执行方式：
--   1) Navicat：双击打开 xzs 库 -> 右键“运行 SQL 文件” -> 选择本文件
--   2) 命令行：mysql -uroot -p --default-character-set=utf8mb4 xzs < seed-extra-mysql.sql
--
-- 主键使用 100+ 段，与初始脚本(admin=2 / student=1)及 demo-data.mjs 的自增 ID 不冲突；
-- 末尾会把各表 AUTO_INCREMENT 校正到“最大 ID + 1”。
--
-- ⚠ 本脚本不是幂等的：重复执行会因主键冲突报 Duplicate entry。
--   想重新灌一遍，先执行同目录下的 seed-extra-cleanup.sql，再执行本文件。
-- ============================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ---------------------------------------------------------------------------
-- 学科：幂等处理。(name, level) 已存在则复用，否则新建。
-- 后续所有题目/试卷/答卷都通过 @sid_<年级>_<科目> 变量引用学科 id。
-- ---------------------------------------------------------------------------

SET @sid_1_yw = (SELECT id FROM t_subject WHERE name='语文' AND level=1 LIMIT 1);
INSERT INTO `t_subject` (id, name, level, level_name, item_order, deleted)
SELECT 100, '语文', 1, '一年级', 1, 0
 WHERE @sid_1_yw IS NULL;
SET @sid_1_yw = IFNULL(@sid_1_yw, (SELECT id FROM t_subject WHERE name='语文' AND level=1 LIMIT 1));

SET @sid_1_sx = (SELECT id FROM t_subject WHERE name='数学' AND level=1 LIMIT 1);
INSERT INTO `t_subject` (id, name, level, level_name, item_order, deleted)
SELECT 101, '数学', 1, '一年级', 2, 0
 WHERE @sid_1_sx IS NULL;
SET @sid_1_sx = IFNULL(@sid_1_sx, (SELECT id FROM t_subject WHERE name='数学' AND level=1 LIMIT 1));

SET @sid_1_yy = (SELECT id FROM t_subject WHERE name='英语' AND level=1 LIMIT 1);
INSERT INTO `t_subject` (id, name, level, level_name, item_order, deleted)
SELECT 102, '英语', 1, '一年级', 3, 0
 WHERE @sid_1_yy IS NULL;
SET @sid_1_yy = IFNULL(@sid_1_yy, (SELECT id FROM t_subject WHERE name='英语' AND level=1 LIMIT 1));

SET @sid_2_yw = (SELECT id FROM t_subject WHERE name='语文' AND level=2 LIMIT 1);
INSERT INTO `t_subject` (id, name, level, level_name, item_order, deleted)
SELECT 103, '语文', 2, '二年级', 4, 0
 WHERE @sid_2_yw IS NULL;
SET @sid_2_yw = IFNULL(@sid_2_yw, (SELECT id FROM t_subject WHERE name='语文' AND level=2 LIMIT 1));

SET @sid_2_sx = (SELECT id FROM t_subject WHERE name='数学' AND level=2 LIMIT 1);
INSERT INTO `t_subject` (id, name, level, level_name, item_order, deleted)
SELECT 104, '数学', 2, '二年级', 5, 0
 WHERE @sid_2_sx IS NULL;
SET @sid_2_sx = IFNULL(@sid_2_sx, (SELECT id FROM t_subject WHERE name='数学' AND level=2 LIMIT 1));

SET @sid_2_yy = (SELECT id FROM t_subject WHERE name='英语' AND level=2 LIMIT 1);
INSERT INTO `t_subject` (id, name, level, level_name, item_order, deleted)
SELECT 105, '英语', 2, '二年级', 6, 0
 WHERE @sid_2_yy IS NULL;
SET @sid_2_yy = IFNULL(@sid_2_yy, (SELECT id FROM t_subject WHERE name='英语' AND level=2 LIMIT 1));

SET @sid_3_yw = (SELECT id FROM t_subject WHERE name='语文' AND level=3 LIMIT 1);
INSERT INTO `t_subject` (id, name, level, level_name, item_order, deleted)
SELECT 106, '语文', 3, '三年级', 7, 0
 WHERE @sid_3_yw IS NULL;
SET @sid_3_yw = IFNULL(@sid_3_yw, (SELECT id FROM t_subject WHERE name='语文' AND level=3 LIMIT 1));

SET @sid_3_sx = (SELECT id FROM t_subject WHERE name='数学' AND level=3 LIMIT 1);
INSERT INTO `t_subject` (id, name, level, level_name, item_order, deleted)
SELECT 107, '数学', 3, '三年级', 8, 0
 WHERE @sid_3_sx IS NULL;
SET @sid_3_sx = IFNULL(@sid_3_sx, (SELECT id FROM t_subject WHERE name='数学' AND level=3 LIMIT 1));

SET @sid_3_yy = (SELECT id FROM t_subject WHERE name='英语' AND level=3 LIMIT 1);
INSERT INTO `t_subject` (id, name, level, level_name, item_order, deleted)
SELECT 108, '英语', 3, '三年级', 9, 0
 WHERE @sid_3_yy IS NULL;
SET @sid_3_yy = IFNULL(@sid_3_yy, (SELECT id FROM t_subject WHERE name='英语' AND level=3 LIMIT 1));

INSERT INTO `t_text_content` (id, content, create_time) VALUES
  (100, '{"titleContent":"<p>下面哪个算式的结果等于 10？</p>","analyze":"<p>4 + 6 = 10；其余分别是 9、11、11。</p>","questionItemObjects":[{"prefix":"A","content":"<p>3 + 6</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>4 + 6</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>5 + 6</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>7 + 4</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (101, '{"titleContent":"<p>小明有 8 支铅笔，用掉 3 支，还剩（　）支。</p>","analyze":"<p>8 - 3 = 5，所以还剩 5 支。</p>","questionItemObjects":[{"prefix":"A","content":"<p>4</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>5</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>6</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>11</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (102, '{"titleContent":"<p>正方形有四条边，且四条边都相等。</p>","analyze":"<p>正方形定义：四条边相等、四个角都是直角的四边形。</p>","questionItemObjects":[{"prefix":"A","content":"<p>是</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>否</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (103, '{"titleContent":"<p>下面哪些图形有 4 条边？</p>","analyze":"<p>正方形和长方形都是四边形；三角形 3 条边，圆形没有直边。</p>","questionItemObjects":[{"prefix":"A","content":"<p>正方形</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>三角形</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>长方形</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>圆形</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (104, '{"titleContent":"<p>填数：5 + ____ = 12 ，17 - ____ = 9</p>","analyze":"<p>12 - 5 = 7；17 - 9 = 8。</p>","questionItemObjects":[{"prefix":"1","content":"<p>7</p>","score":50,"itemUuid":null},{"prefix":"2","content":"<p>8</p>","score":50,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (105, '{"titleContent":"<p>小红买笔记本 4 元、笔 3 元，付给售货员 10 元，应找回多少钱？请写出算式。</p>","analyze":"<p>可以用总钱数依次减去两样商品价格，或先求总价再减。</p>","questionItemObjects":[],"correct":"参考答案：10 - 4 - 3 = 3（元），应找回 3 元。"}', '2026-11-20 09:00:00'),
  (106, '{"titleContent":"<p>“白日依山尽”的下一句是（　）</p>","analyze":"<p>出自王之涣《登鹳雀楼》：白日依山尽，黄河入海流。</p>","questionItemObjects":[{"prefix":"A","content":"<p>黄河入海流</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>更上一层楼</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>春风吹又生</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>疑是地上霜</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (107, '{"titleContent":"<p>“不”字的笔画数是（　）</p>","analyze":"<p>“不”的笔顺是横、撇、竖、点，共 4 画。</p>","questionItemObjects":[{"prefix":"A","content":"<p>3 画</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>4 画</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>5 画</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>2 画</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (108, '{"titleContent":"<p>“床前明月光”出自李白的《静夜思》。</p>","analyze":"<p>《静夜思》：床前明月光，疑是地上霜。举头望明月，低头思故乡。</p>","questionItemObjects":[{"prefix":"A","content":"<p>是</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>否</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (109, '{"titleContent":"<p>下面属于“描写春天”的词语有（　）</p>","analyze":"<p>“万物复苏”“柳绿花红”写春景；“大雪纷飞”是冬景，“秋高气爽”是秋景。</p>","questionItemObjects":[{"prefix":"A","content":"<p>万物复苏</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>大雪纷飞</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>柳绿花红</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>秋高气爽</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (110, '{"titleContent":"<p>补写古诗：举头望明月，________。</p>","analyze":"<p>出自李白《静夜思》，下句是“低头思故乡”。</p>","questionItemObjects":[{"prefix":"1","content":"<p>低头思故乡</p>","score":100,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (111, '{"titleContent":"<p>请用“有的……有的……”写一句话。</p>","analyze":"<p>能正确使用“有的……有的……”构成并列、句子通顺即可。</p>","questionItemObjects":[],"correct":"参考答案：下课了，同学们有的跳绳，有的踢毽子。"}', '2026-11-20 09:00:00'),
  (112, '{"titleContent":"<p>“妈”是左右结构的字。</p>","analyze":"<p>“妈”由左边的“女”和右边的“马”组成，是左右结构。</p>","questionItemObjects":[{"prefix":"A","content":"<p>是</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>否</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (113, '{"titleContent":"<p>This is ___ apple.</p>","analyze":"<p>apple 以元音音素开头，用不定冠词 an。</p>","questionItemObjects":[{"prefix":"A","content":"<p>a</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>an</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>the</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>two</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (114, '{"titleContent":"<p>“cat”的中文意思是（　）</p>","analyze":"<p>cat = 猫；dog = 狗，bird = 鸟，fish = 鱼。</p>","questionItemObjects":[{"prefix":"A","content":"<p>狗</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>猫</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>鸟</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>鱼</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (115, '{"titleContent":"<p>“Thank you.” 的意思是“谢谢你”。</p>","analyze":"<p>Thank you 表示感谢，可回答 You are welcome。</p>","questionItemObjects":[{"prefix":"A","content":"<p>是</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>否</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (116, '{"titleContent":"<p>下面哪些单词表示水果？</p>","analyze":"<p>banana/apple/orange 都是水果；pencil 是铅笔。</p>","questionItemObjects":[{"prefix":"A","content":"<p>banana</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>apple</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>pencil</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>orange</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (117, '{"titleContent":"<p>补全句子：— What is your name? — My name ___ Tom.</p>","analyze":"<p>主语 My name 为第三人称单数，用 is。</p>","questionItemObjects":[{"prefix":"1","content":"<p>is</p>","score":100,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (118, '{"titleContent":"<p>请用英语写两句话介绍你的好朋友（名字、年龄或爱好）。</p>","analyze":"<p>要求句子完整、语法基本正确，能表达姓名与年龄/爱好即可。</p>","questionItemObjects":[],"correct":"参考答案：This is my friend. His name is Jack. He is eight years old."}', '2026-11-20 09:00:00'),
  (119, '{"titleContent":"<p>Look! The children ___ playing football.</p>","analyze":"<p>The children 是复数，be 动词用 are。</p>","questionItemObjects":[{"prefix":"A","content":"<p>is</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>am</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>are</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>be</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (120, '{"titleContent":"<p>6 × 7 = （　）</p>","analyze":"<p>六七四十二，所以 6 × 7 = 42。</p>","questionItemObjects":[{"prefix":"A","content":"<p>36</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>42</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>48</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>56</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (121, '{"titleContent":"<p>下面哪个数既是 2 的倍数又是 5 的倍数？</p>","analyze":"<p>同时是 2 和 5 的倍数末位必须是 0，只有 20 符合。</p>","questionItemObjects":[{"prefix":"A","content":"<p>12</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>20</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>25</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>32</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (122, '{"titleContent":"<p>所有的直角都一样大。</p>","analyze":"<p>直角都是 90°，与位置和图形大小无关。</p>","questionItemObjects":[{"prefix":"A","content":"<p>是</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>否</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (123, '{"titleContent":"<p>下面各数中，哪些是三位数？</p>","analyze":"<p>三位数范围是 100~999，所以 105 和 999 符合。</p>","questionItemObjects":[{"prefix":"A","content":"<p>98</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>105</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>999</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>1000</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (124, '{"titleContent":"<p>填数：8 × ____ = 56 ，____ ÷ 6 = 9</p>","analyze":"<p>56 ÷ 8 = 7；6 × 9 = 54。</p>","questionItemObjects":[{"prefix":"1","content":"<p>7</p>","score":50,"itemUuid":null},{"prefix":"2","content":"<p>54</p>","score":50,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (125, '{"titleContent":"<p>一根绳子长 24 米，平均剪成 6 段，每段长多少米？每段再剪成 2 小段，每小段长多少米？</p>","analyze":"<p>先求每大段长度，再对每段二等分。</p>","questionItemObjects":[],"correct":"参考答案：24 ÷ 6 = 4（米）；4 ÷ 2 = 2（米）。"}', '2026-11-20 09:00:00'),
  (126, '{"titleContent":"<p>“停车坐爱枫林晚”的下一句是（　）</p>","analyze":"<p>出自杜牧《山行》：停车坐爱枫林晚，霜叶红于二月花。</p>","questionItemObjects":[{"prefix":"A","content":"<p>霜叶红于二月花</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>远上寒山石径斜</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>白云生处有人家</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>二月春风似剪刀</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (127, '{"titleContent":"<p>“亡羊补牢”这个成语告诉我们（　）</p>","analyze":"<p>“亡羊补牢，为时不晚”强调出了问题及时补救，可避免更大损失。</p>","questionItemObjects":[{"prefix":"A","content":"<p>羊丢了就不要管了</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>出了问题及时补救还不算晚</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>做事要坚持到底</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>要多养几只羊</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (128, '{"titleContent":"<p>“一”字只有一笔。</p>","analyze":"<p>“一”是单一笔画“横”，共 1 画。</p>","questionItemObjects":[{"prefix":"A","content":"<p>是</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>否</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (129, '{"titleContent":"<p>下面词语书写完全正确的有（　）</p>","analyze":"<p>B 应为“守株待兔”，“免”是错别字。</p>","questionItemObjects":[{"prefix":"A","content":"<p>精卫填海</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>守株待免</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>拔苗助长</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>掩耳盗铃</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (130, '{"titleContent":"<p>照样子写词语：例——白花花，请再写两个 ABB 式词语：____ 、____</p>","analyze":"<p>ABB 式词语如红彤彤、绿油油、金灿灿，合理即可。</p>","questionItemObjects":[{"prefix":"1","content":"<p>红彤彤</p>","score":50,"itemUuid":null},{"prefix":"2","content":"<p>绿油油</p>","score":50,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (131, '{"titleContent":"<p>请写一段话（不少于三句），介绍你最喜欢的一种小动物。</p>","analyze":"<p>语句通顺、条理清楚，能抓住外形和习性描写即可。</p>","questionItemObjects":[],"correct":"参考答案：我最喜欢小白兔。它有两只长长的耳朵，眼睛红红的像宝石。它爱吃青草和胡萝卜，跑起来一蹦一跳，非常可爱。"}', '2026-11-20 09:00:00'),
  (132, '{"titleContent":"<p>— How old are you? — ___</p>","analyze":"<p>How old 询问年龄，回答用年龄数字。</p>","questionItemObjects":[{"prefix":"A","content":"<p>I am fine</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>I am nine</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>I am a boy</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>It is nine</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (133, '{"titleContent":"<p>The plural form of “box” is ___</p>","analyze":"<p>以 x 结尾的名词变复数加 -es，即 boxes。</p>","questionItemObjects":[{"prefix":"A","content":"<p>boxs</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>boxes</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>boxies</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>box</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (134, '{"titleContent":"<p>“Monday” 是表示星期的单词。</p>","analyze":"<p>Monday（星期一）属于星期类单词。</p>","questionItemObjects":[{"prefix":"A","content":"<p>是</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>否</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (135, '{"titleContent":"<p>补全句子：There ___ two books on the desk.</p>","analyze":"<p>two books 是复数，There be 句型用 are。</p>","questionItemObjects":[{"prefix":"1","content":"<p>are</p>","score":100,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (136, '{"titleContent":"<p>请用英语写一写你的一天：I get up at ...</p>","analyze":"<p>能正确使用一般现在时和 at + 时间表达即可。</p>","questionItemObjects":[],"correct":"参考答案：I get up at seven. I go to school at eight. I have lunch at twelve."}', '2026-11-20 09:00:00'),
  (137, '{"titleContent":"<p>一个长方形的长是 8 厘米，宽是 5 厘米，周长是（　）厘米。</p>","analyze":"<p>周长 = (长 + 宽) × 2 = (8 + 5) × 2 = 26 厘米。</p>","questionItemObjects":[{"prefix":"A","content":"<p>13</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>26</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>40</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>18</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (138, '{"titleContent":"<p>24 时计时法中，下午 3 时 30 分记作（　）</p>","analyze":"<p>下午时刻 + 12 小时：3 时 30 分 + 12 时 = 15 时 30 分。</p>","questionItemObjects":[{"prefix":"A","content":"<p>3:30</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>13:30</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>15:30</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>17:30</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (139, '{"titleContent":"<p>0 除以任何数都得 0。</p>","analyze":"<p>0 不能作除数，所以“0 除以任何数都得 0”这一说法错误。</p>","questionItemObjects":[{"prefix":"A","content":"<p>是</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>否</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (140, '{"titleContent":"<p>下面各数中哪些是 3 的倍数？</p>","analyze":"<p>各位数字之和是 3 的倍数：27→9、81→9；35→8、92→11 都不是。</p>","questionItemObjects":[{"prefix":"A","content":"<p>27</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>35</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>81</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>92</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (141, '{"titleContent":"<p>填空：1 千米 = ____ 米，1 吨 = ____ 千克</p>","analyze":"<p>长度：1 千米 = 1000 米；质量：1 吨 = 1000 千克。</p>","questionItemObjects":[{"prefix":"1","content":"<p>1000</p>","score":50,"itemUuid":null},{"prefix":"2","content":"<p>1000</p>","score":50,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (142, '{"titleContent":"<p>一个长方形操场，长 60 米，宽 40 米。小明沿操场跑了两圈，一共跑了多少米？</p>","analyze":"<p>先求一圈周长，再乘圈数。</p>","questionItemObjects":[],"correct":"参考答案：(60 + 40) × 2 = 200（米），200 × 2 = 400（米）。"}', '2026-11-20 09:00:00'),
  (143, '{"titleContent":"<p>“独在异乡为异客，每逢佳节倍思亲”出自（　）</p>","analyze":"<p>这是王维《九月九日忆山东兄弟》中的名句。</p>","questionItemObjects":[{"prefix":"A","content":"<p>王维《九月九日忆山东兄弟》</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>李白《静夜思》</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>杜甫《春望》</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>孟浩然《春晓》</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (144, '{"titleContent":"<p>下面句子没有语病的是（　）</p>","analyze":"<p>A 缺主语，B 语意重复，D 前后矛盾；只有 C 表达正确。</p>","questionItemObjects":[{"prefix":"A","content":"<p>通过这次活动，使我懂得了道理。</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>他大约十岁左右。</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>我们要养成良好的学习习惯。</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>同学们基本上全都来了。</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (145, '{"titleContent":"<p>“比喻”和“拟人”都是常见的修辞手法。</p>","analyze":"<p>比喻、拟人、排比、夸张等都是常见修辞手法。</p>","questionItemObjects":[{"prefix":"A","content":"<p>是</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>否</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (146, '{"titleContent":"<p>下面属于“四大名著”的是（　）</p>","analyze":"<p>四大名著：红楼梦、西游记、水浒传、三国演义。</p>","questionItemObjects":[{"prefix":"A","content":"<p>《水浒传》</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>《聊斋志异》</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>《三国演义》</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>《儒林外史》</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (147, '{"titleContent":"<p>把成语补充完整：____ 苗助长 、守株待 ____</p>","analyze":"<p>拔苗助长、守株待兔。注意“拔”不要写成“拨”。</p>","questionItemObjects":[{"prefix":"1","content":"<p>拔</p>","score":50,"itemUuid":null},{"prefix":"2","content":"<p>兔</p>","score":50,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (148, '{"titleContent":"<p>“秋天的雨，是一把钥匙。”这句话用了什么修辞手法？请仿写一句。</p>","analyze":"<p>能判断比喻并仿写出结构相同的句子即可。</p>","questionItemObjects":[],"correct":"参考答案：用了比喻的修辞手法，把“秋天的雨”比作“钥匙”。仿写示例：春天的风，是一支画笔。"}', '2026-11-20 09:00:00'),
  (149, '{"titleContent":"<p>She ___ to school by bike every day.</p>","analyze":"<p>every day 表一般现在时，主语 She 为第三人称单数，动词加 -es。</p>","questionItemObjects":[{"prefix":"A","content":"<p>go</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>goes</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>going</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>went</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (150, '{"titleContent":"<p>Which sentence is correct?</p>","analyze":"<p>A 应为 an orange，B 应为 can sing，C 应为 There is some milk。</p>","questionItemObjects":[{"prefix":"A","content":"<p>I have a orange.</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>He can sings well.</p>","score":null,"itemUuid":null},{"prefix":"C","content":"<p>There are some milk.</p>","score":null,"itemUuid":null},{"prefix":"D","content":"<p>She likes reading books.</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (151, '{"titleContent":"<p>“go” 的过去式是 “went”。</p>","analyze":"<p>go 是不规则动词，过去式为 went。</p>","questionItemObjects":[{"prefix":"A","content":"<p>是</p>","score":null,"itemUuid":null},{"prefix":"B","content":"<p>否</p>","score":null,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (152, '{"titleContent":"<p>补全句子：I ___ (be) good at English. My brother ___ (be) good at math too.</p>","analyze":"<p>主语 I 用 am；My brother 是第三人称单数，用 is。</p>","questionItemObjects":[{"prefix":"1","content":"<p>am</p>","score":50,"itemUuid":null},{"prefix":"2","content":"<p>is</p>","score":50,"itemUuid":null}],"correct":null}', '2026-11-20 09:00:00'),
  (153, '{"titleContent":"<p>请用英语写 3~4 句介绍你的周末计划（至少用到两处 be going to 或 will）。</p>","analyze":"<p>时态正确、句子完整，能表达周末安排即可。</p>","questionItemObjects":[],"correct":"参考答案：This weekend I am going to visit my grandparents. We will have dinner together. I am going to play football with my friends on Sunday."}', '2026-11-20 09:00:00'),
  (154, '[{"name":"一、单项选择题","questionItems":[{"id":100,"itemOrder":1},{"id":101,"itemOrder":2}]},{"name":"二、判断题","questionItems":[{"id":102,"itemOrder":3}]},{"name":"三、多项选择题","questionItems":[{"id":103,"itemOrder":4}]},{"name":"四、填空题","questionItems":[{"id":104,"itemOrder":5}]},{"name":"五、简答题","questionItems":[{"id":105,"itemOrder":6}]}]', '2026-11-20 09:00:00'),
  (155, '[{"name":"一、单项选择题","questionItems":[{"id":106,"itemOrder":1},{"id":107,"itemOrder":2}]},{"name":"二、判断题","questionItems":[{"id":108,"itemOrder":3},{"id":112,"itemOrder":4}]},{"name":"三、多项选择题","questionItems":[{"id":109,"itemOrder":5}]},{"name":"四、填空题","questionItems":[{"id":110,"itemOrder":6}]},{"name":"五、简答题","questionItems":[{"id":111,"itemOrder":7}]}]', '2026-11-20 09:00:00'),
  (156, '[{"name":"一、单项选择题","questionItems":[{"id":113,"itemOrder":1},{"id":114,"itemOrder":2},{"id":119,"itemOrder":3}]},{"name":"二、判断题","questionItems":[{"id":115,"itemOrder":4}]},{"name":"三、多项选择题","questionItems":[{"id":116,"itemOrder":5}]},{"name":"四、填空题","questionItems":[{"id":117,"itemOrder":6}]},{"name":"五、简答题","questionItems":[{"id":118,"itemOrder":7}]}]', '2026-11-20 09:00:00'),
  (157, '[{"name":"一、单项选择题","questionItems":[{"id":120,"itemOrder":1},{"id":121,"itemOrder":2}]},{"name":"二、判断题","questionItems":[{"id":122,"itemOrder":3}]},{"name":"三、多项选择题","questionItems":[{"id":123,"itemOrder":4}]},{"name":"四、填空题","questionItems":[{"id":124,"itemOrder":5}]},{"name":"五、简答题","questionItems":[{"id":125,"itemOrder":6}]}]', '2026-11-20 09:00:00'),
  (158, '[{"name":"一、单项选择题","questionItems":[{"id":126,"itemOrder":1},{"id":127,"itemOrder":2}]},{"name":"二、判断题","questionItems":[{"id":128,"itemOrder":3}]},{"name":"三、多项选择题","questionItems":[{"id":129,"itemOrder":4}]},{"name":"四、填空题","questionItems":[{"id":130,"itemOrder":5}]},{"name":"五、简答题","questionItems":[{"id":131,"itemOrder":6}]}]', '2026-11-20 09:00:00'),
  (159, '[{"name":"一、单项选择题","questionItems":[{"id":132,"itemOrder":1},{"id":133,"itemOrder":2}]},{"name":"二、判断题","questionItems":[{"id":134,"itemOrder":3}]},{"name":"三、填空题","questionItems":[{"id":135,"itemOrder":4}]},{"name":"四、简答题","questionItems":[{"id":136,"itemOrder":5}]}]', '2026-11-20 09:00:00'),
  (160, '[{"name":"一、单项选择题","questionItems":[{"id":137,"itemOrder":1},{"id":138,"itemOrder":2}]},{"name":"二、判断题","questionItems":[{"id":139,"itemOrder":3}]},{"name":"三、多项选择题","questionItems":[{"id":140,"itemOrder":4}]},{"name":"四、填空题","questionItems":[{"id":141,"itemOrder":5}]},{"name":"五、简答题","questionItems":[{"id":142,"itemOrder":6}]}]', '2026-11-20 09:00:00'),
  (161, '[{"name":"一、单项选择题","questionItems":[{"id":143,"itemOrder":1},{"id":144,"itemOrder":2}]},{"name":"二、判断题","questionItems":[{"id":145,"itemOrder":3}]},{"name":"三、多项选择题","questionItems":[{"id":146,"itemOrder":4}]},{"name":"四、填空题","questionItems":[{"id":147,"itemOrder":5}]},{"name":"五、简答题","questionItems":[{"id":148,"itemOrder":6}]}]', '2026-11-20 09:00:00'),
  (162, '[{"name":"一、单项选择题","questionItems":[{"id":149,"itemOrder":1},{"id":150,"itemOrder":2}]},{"name":"二、判断题","questionItems":[{"id":151,"itemOrder":3}]},{"name":"三、填空题","questionItems":[{"id":152,"itemOrder":4}]},{"name":"四、简答题","questionItems":[{"id":153,"itemOrder":5}]}]', '2026-11-20 09:00:00'),
  (163, '["7","错误答案"]', '2026-11-20 09:00:00'),
  (164, '我的作答：10 - 4 - 3 = 3（元），应找回 3 元。', '2026-11-20 09:00:00'),
  (165, '["错误答案","8"]', '2026-11-20 09:00:00'),
  (166, '我的作答：10 - 4 - 3 = 3（元），应找回 3 元。', '2026-11-20 09:00:00'),
  (167, '["7","错误答案"]', '2026-11-20 09:00:00'),
  (168, '我的作答：10 - 4 - 3 = 3（元），应找回 3 元。', '2026-11-20 09:00:00'),
  (169, '["7","54"]', '2026-11-20 09:00:00'),
  (170, '我的作答：24 ÷ 6 = 4（米）；4 ÷ 2 = 2（米）。', '2026-11-20 09:00:00'),
  (171, '["7","错误答案"]', '2026-11-20 09:00:00'),
  (172, '我的作答：24 ÷ 6 = 4（米）；4 ÷ 2 = 2（米）。', '2026-11-20 09:00:00'),
  (173, '["错误答案","1000"]', '2026-11-20 09:00:00'),
  (174, '我的作答：(60 + 40) × 2 = 200（米），200 × 2 = 400（米）。', '2026-11-20 09:00:00'),
  (175, '["1000","1000"]', '2026-11-20 09:00:00'),
  (176, '我的作答：(60 + 40) × 2 = 200（米），200 × 2 = 400（米）。', '2026-11-20 09:00:00'),
  (177, '["错误答案"]', '2026-11-20 09:00:00'),
  (178, '我的作答：下课了，同学们有的跳绳，有的踢毽子。', '2026-11-20 09:00:00'),
  (179, '["错误答案"]', '2026-11-20 09:00:00'),
  (180, '我的作答：下课了，同学们有的跳绳，有的踢毽子。', '2026-11-20 09:00:00'),
  (181, '["红彤彤","绿油油"]', '2026-11-20 09:00:00'),
  (182, '我的作答：我最喜欢小白兔。它有两只长长的耳朵，眼睛红红的像宝石。它爱吃青草和胡萝卜，跑起来', '2026-11-20 09:00:00'),
  (183, '["错误答案","兔"]', '2026-11-20 09:00:00'),
  (184, '我的作答：用了比喻的修辞手法，把“秋天的雨”比作“钥匙”。仿写示例：春天的风，是一支画笔。', '2026-11-20 09:00:00'),
  (185, '["are"]', '2026-11-20 09:00:00'),
  (186, '我的作答：I get up at seven. I go to school at eig', '2026-11-20 09:00:00'),
  (187, '["am","is"]', '2026-11-20 09:00:00'),
  (188, '我的作答：This weekend I am going to visit my gran', '2026-11-20 09:00:00'),
  (189, '["is"]', '2026-11-20 09:00:00'),
  (190, '我的作答：This is my friend. His name is Jack. He ', '2026-11-20 09:00:00'),
  (191, '["is"]', '2026-11-20 09:00:00'),
  (192, '我的作答：This is my friend. His name is Jack. He ', '2026-11-20 09:00:00'),
  (193, '[{"examPaperId":102,"examPaperName":"一年级英语 · 期末测评（任务试卷）","itemOrder":null}]', '2026-11-20 09:00:00'),
  (194, '[{"examPaperId":102,"examPaperAnswerId":113,"status":2}]', '2026-11-20 09:00:00'),
  (195, '[{"examPaperId":102,"examPaperAnswerId":114,"status":2}]', '2026-11-20 09:00:00');

INSERT INTO `t_question` (id, question_type, subject_id, score, grade_level, difficult, correct, info_text_content_id, create_user, status, create_time, deleted) VALUES
  (100, 1, @sid_1_sx, 50, 1, 1, 'B', 100, 2, 1, '2026-11-20 09:00:00', 0),
  (101, 1, @sid_1_sx, 50, 1, 2, 'B', 101, 2, 1, '2026-11-20 09:00:00', 0),
  (102, 3, @sid_1_sx, 50, 1, 1, 'A', 102, 2, 1, '2026-11-20 09:00:00', 0),
  (103, 2, @sid_1_sx, 100, 1, 2, 'A,C', 103, 2, 1, '2026-11-20 09:00:00', 0),
  (104, 4, @sid_1_sx, 100, 1, 2, NULL, 104, 2, 1, '2026-11-20 09:00:00', 0),
  (105, 5, @sid_1_sx, 100, 1, 3, '参考答案：10 - 4 - 3 = 3（元），应找回 3 元。', 105, 2, 1, '2026-11-20 09:00:00', 0),
  (106, 1, @sid_1_yw, 50, 1, 1, 'A', 106, 2, 1, '2026-11-20 09:00:00', 0),
  (107, 1, @sid_1_yw, 50, 1, 2, 'B', 107, 2, 1, '2026-11-20 09:00:00', 0),
  (108, 3, @sid_1_yw, 50, 1, 1, 'A', 108, 2, 1, '2026-11-20 09:00:00', 0),
  (109, 2, @sid_1_yw, 100, 1, 2, 'A,C', 109, 2, 1, '2026-11-20 09:00:00', 0),
  (110, 4, @sid_1_yw, 100, 1, 2, NULL, 110, 2, 1, '2026-11-20 09:00:00', 0),
  (111, 5, @sid_1_yw, 100, 1, 2, '参考答案：下课了，同学们有的跳绳，有的踢毽子。', 111, 2, 1, '2026-11-20 09:00:00', 0),
  (112, 3, @sid_1_yw, 50, 1, 1, 'A', 112, 2, 1, '2026-11-20 09:00:00', 0),
  (113, 1, @sid_1_yy, 50, 1, 1, 'B', 113, 2, 1, '2026-11-20 09:00:00', 0),
  (114, 1, @sid_1_yy, 50, 1, 1, 'B', 114, 2, 1, '2026-11-20 09:00:00', 0),
  (115, 3, @sid_1_yy, 50, 1, 1, 'A', 115, 2, 1, '2026-11-20 09:00:00', 0),
  (116, 2, @sid_1_yy, 100, 1, 2, 'A,B,D', 116, 2, 1, '2026-11-20 09:00:00', 0),
  (117, 4, @sid_1_yy, 100, 1, 2, NULL, 117, 2, 1, '2026-11-20 09:00:00', 0),
  (118, 5, @sid_1_yy, 100, 1, 3, '参考答案：This is my friend. His name is Jack. He is eight years old.', 118, 2, 1, '2026-11-20 09:00:00', 0),
  (119, 1, @sid_1_yy, 50, 1, 2, 'C', 119, 2, 1, '2026-11-20 09:00:00', 0),
  (120, 1, @sid_2_sx, 50, 2, 1, 'B', 120, 2, 1, '2026-11-20 09:00:00', 0),
  (121, 1, @sid_2_sx, 50, 2, 2, 'B', 121, 2, 1, '2026-11-20 09:00:00', 0),
  (122, 3, @sid_2_sx, 50, 2, 1, 'A', 122, 2, 1, '2026-11-20 09:00:00', 0),
  (123, 2, @sid_2_sx, 100, 2, 2, 'B,C', 123, 2, 1, '2026-11-20 09:00:00', 0),
  (124, 4, @sid_2_sx, 100, 2, 2, NULL, 124, 2, 1, '2026-11-20 09:00:00', 0),
  (125, 5, @sid_2_sx, 100, 2, 3, '参考答案：24 ÷ 6 = 4（米）；4 ÷ 2 = 2（米）。', 125, 2, 1, '2026-11-20 09:00:00', 0),
  (126, 1, @sid_2_yw, 50, 2, 1, 'A', 126, 2, 1, '2026-11-20 09:00:00', 0),
  (127, 1, @sid_2_yw, 50, 2, 2, 'B', 127, 2, 1, '2026-11-20 09:00:00', 0),
  (128, 3, @sid_2_yw, 50, 2, 1, 'A', 128, 2, 1, '2026-11-20 09:00:00', 0),
  (129, 2, @sid_2_yw, 100, 2, 2, 'A,C,D', 129, 2, 1, '2026-11-20 09:00:00', 0),
  (130, 4, @sid_2_yw, 100, 2, 2, NULL, 130, 2, 1, '2026-11-20 09:00:00', 0),
  (131, 5, @sid_2_yw, 100, 2, 3, '参考答案：我最喜欢小白兔。它有两只长长的耳朵，眼睛红红的像宝石。它爱吃青草和胡萝卜，跑起来一蹦一跳，非常可爱。', 131, 2, 1, '2026-11-20 09:00:00', 0),
  (132, 1, @sid_2_yy, 50, 2, 1, 'B', 132, 2, 1, '2026-11-20 09:00:00', 0),
  (133, 1, @sid_2_yy, 50, 2, 2, 'B', 133, 2, 1, '2026-11-20 09:00:00', 0),
  (134, 3, @sid_2_yy, 50, 2, 1, 'A', 134, 2, 1, '2026-11-20 09:00:00', 0),
  (135, 4, @sid_2_yy, 100, 2, 2, NULL, 135, 2, 1, '2026-11-20 09:00:00', 0),
  (136, 5, @sid_2_yy, 100, 2, 3, '参考答案：I get up at seven. I go to school at eight. I have lunch at twelve.', 136, 2, 1, '2026-11-20 09:00:00', 0),
  (137, 1, @sid_3_sx, 50, 3, 2, 'B', 137, 2, 1, '2026-11-20 09:00:00', 0),
  (138, 1, @sid_3_sx, 50, 3, 3, 'C', 138, 2, 1, '2026-11-20 09:00:00', 0),
  (139, 3, @sid_3_sx, 50, 3, 3, 'B', 139, 2, 1, '2026-11-20 09:00:00', 0),
  (140, 2, @sid_3_sx, 100, 3, 3, 'A,C', 140, 2, 1, '2026-11-20 09:00:00', 0),
  (141, 4, @sid_3_sx, 100, 3, 3, NULL, 141, 2, 1, '2026-11-20 09:00:00', 0),
  (142, 5, @sid_3_sx, 150, 3, 4, '参考答案：(60 + 40) × 2 = 200（米），200 × 2 = 400（米）。', 142, 2, 1, '2026-11-20 09:00:00', 0),
  (143, 1, @sid_3_yw, 50, 3, 2, 'A', 143, 2, 1, '2026-11-20 09:00:00', 0),
  (144, 1, @sid_3_yw, 50, 3, 3, 'C', 144, 2, 1, '2026-11-20 09:00:00', 0),
  (145, 3, @sid_3_yw, 50, 3, 2, 'A', 145, 2, 1, '2026-11-20 09:00:00', 0),
  (146, 2, @sid_3_yw, 100, 3, 3, 'A,C', 146, 2, 1, '2026-11-20 09:00:00', 0),
  (147, 4, @sid_3_yw, 100, 3, 3, NULL, 147, 2, 1, '2026-11-20 09:00:00', 0),
  (148, 5, @sid_3_yw, 150, 3, 4, '参考答案：用了比喻的修辞手法，把“秋天的雨”比作“钥匙”。仿写示例：春天的风，是一支画笔。', 148, 2, 1, '2026-11-20 09:00:00', 0),
  (149, 1, @sid_3_yy, 50, 3, 2, 'B', 149, 2, 1, '2026-11-20 09:00:00', 0),
  (150, 1, @sid_3_yy, 50, 3, 3, 'D', 150, 2, 1, '2026-11-20 09:00:00', 0),
  (151, 3, @sid_3_yy, 50, 3, 2, 'A', 151, 2, 1, '2026-11-20 09:00:00', 0),
  (152, 4, @sid_3_yy, 100, 3, 3, NULL, 152, 2, 1, '2026-11-20 09:00:00', 0),
  (153, 5, @sid_3_yy, 150, 3, 4, '参考答案：This weekend I am going to visit my grandparents. We will have dinner together. I am going to play football with my friends on Sunday.', 153, 2, 1, '2026-11-20 09:00:00', 0);

INSERT INTO `t_exam_paper` (id, name, subject_id, paper_type, grade_level, score, question_count, suggest_time, limit_start_time, limit_end_time, frame_text_content_id, create_user, create_time, deleted, task_exam_id) VALUES
  (100, '一年级数学 · 期末综合卷（固定试卷）', @sid_1_sx, 1, 1, 450, 6, 60, NULL, NULL, 154, 2, '2026-11-20 09:00:00', 0, NULL),
  (101, '一年级语文 · 期末综合卷（时段试卷）', @sid_1_yw, 4, 1, 500, 7, 90, '2026-09-01 00:00:00', '2027-06-30 23:59:59', 155, 2, '2026-11-20 09:00:00', 0, NULL),
  (102, '一年级英语 · 期末测评（任务试卷）', @sid_1_yy, 6, 1, 500, 7, 45, NULL, NULL, 156, 2, '2026-11-20 09:00:00', 0, NULL),
  (103, '二年级数学 · 单元测试（固定试卷）', @sid_2_sx, 1, 2, 450, 6, 50, NULL, NULL, 157, 2, '2026-11-20 09:00:00', 0, NULL),
  (104, '二年级语文 · 期中测评（时段试卷）', @sid_2_yw, 4, 2, 450, 6, 90, '2026-10-01 00:00:00', '2027-01-31 23:59:59', 158, 2, '2026-11-20 09:00:00', 0, NULL),
  (105, '二年级英语 · 单元测试（固定试卷）', @sid_2_yy, 1, 2, 350, 5, 40, NULL, NULL, 159, 2, '2026-11-20 09:00:00', 0, NULL),
  (106, '三年级数学 · 综合测评（固定试卷）', @sid_3_sx, 1, 3, 500, 6, 60, NULL, NULL, 160, 2, '2026-11-20 09:00:00', 0, NULL),
  (107, '三年级语文 · 期末测评（时段试卷）', @sid_3_yw, 4, 3, 500, 6, 100, '2026-11-01 00:00:00', '2027-03-31 23:59:59', 161, 2, '2026-11-20 09:00:00', 0, NULL),
  (108, '三年级英语 · 综合测评（固定试卷）', @sid_3_yy, 1, 3, 400, 5, 60, NULL, NULL, 162, 2, '2026-11-20 09:00:00', 0, NULL);

INSERT INTO `t_user` (id, user_uuid, user_name, password, real_name, age, sex, birth_day, user_level, phone, role, status, image_path, create_time, modify_time, last_active_time, deleted, wx_open_id) VALUES
  (100, 'eb852fc9-fc96-40da-a1eb-2fc9630da741', 'student01', 'RA6atJcbedAQUA/3jTcC85RuVuedZEgkeWUCiagtwhz6SjEKerC4IvFQe1OGSvbk+tPZGfkInRrmipPgHU6tzcpaQfdJkV9cXSGoxyldrWSFxblfpGGDxVisQrtrH7N1AEyi6u3h4iYrwkf4sPV8xoU8ZpOhlKmLEjDEq/an6rQ=', '张小明', 7, 1, '2019-06-01 00:00:00', 1, '13800001000', 1, 1, NULL, '2026-11-20 09:00:00', '2026-11-20 09:00:00', '2026-11-20 09:00:00', 0, NULL),
  (101, '52fc9630-630d-4741-a852-9630da741eb8', 'student02', 'RA6atJcbedAQUA/3jTcC85RuVuedZEgkeWUCiagtwhz6SjEKerC4IvFQe1OGSvbk+tPZGfkInRrmipPgHU6tzcpaQfdJkV9cXSGoxyldrWSFxblfpGGDxVisQrtrH7N1AEyi6u3h4iYrwkf4sPV8xoU8ZpOhlKmLEjDEq/an6rQ=', '李欣怡', 7, 2, '2019-06-01 00:00:00', 1, '13800001001', 1, 1, NULL, '2026-11-20 09:00:00', '2026-11-20 09:00:00', '2026-11-20 09:00:00', 0, NULL),
  (102, 'c9630da7-da74-4eb8-afc9-0da741eb852f', 'student03', 'RA6atJcbedAQUA/3jTcC85RuVuedZEgkeWUCiagtwhz6SjEKerC4IvFQe1OGSvbk+tPZGfkInRrmipPgHU6tzcpaQfdJkV9cXSGoxyldrWSFxblfpGGDxVisQrtrH7N1AEyi6u3h4iYrwkf4sPV8xoU8ZpOhlKmLEjDEq/an6rQ=', '王子涵', 6, 1, '2019-06-01 00:00:00', 1, '13800001002', 1, 1, NULL, '2026-11-20 09:00:00', '2026-11-20 09:00:00', '2026-11-20 09:00:00', 0, NULL),
  (103, '30da741e-41eb-452f-a630-741eb852fc96', 'student04', 'RA6atJcbedAQUA/3jTcC85RuVuedZEgkeWUCiagtwhz6SjEKerC4IvFQe1OGSvbk+tPZGfkInRrmipPgHU6tzcpaQfdJkV9cXSGoxyldrWSFxblfpGGDxVisQrtrH7N1AEyi6u3h4iYrwkf4sPV8xoU8ZpOhlKmLEjDEq/an6rQ=', '陈思远', 8, 1, '2020-06-01 00:00:00', 2, '13800001003', 1, 1, NULL, '2026-11-20 09:00:00', '2026-11-20 09:00:00', '2026-11-20 09:00:00', 0, NULL),
  (104, 'a741eb85-b852-4c96-ada7-eb852fc9630d', 'student05', 'RA6atJcbedAQUA/3jTcC85RuVuedZEgkeWUCiagtwhz6SjEKerC4IvFQe1OGSvbk+tPZGfkInRrmipPgHU6tzcpaQfdJkV9cXSGoxyldrWSFxblfpGGDxVisQrtrH7N1AEyi6u3h4iYrwkf4sPV8xoU8ZpOhlKmLEjDEq/an6rQ=', '刘佳琪', 8, 2, '2020-06-01 00:00:00', 2, '13800001004', 1, 1, NULL, '2026-11-20 09:00:00', '2026-11-20 09:00:00', '2026-11-20 09:00:00', 0, NULL),
  (105, '1eb852fc-2fc9-430d-a41e-52fc9630da74', 'student06', 'RA6atJcbedAQUA/3jTcC85RuVuedZEgkeWUCiagtwhz6SjEKerC4IvFQe1OGSvbk+tPZGfkInRrmipPgHU6tzcpaQfdJkV9cXSGoxyldrWSFxblfpGGDxVisQrtrH7N1AEyi6u3h4iYrwkf4sPV8xoU8ZpOhlKmLEjDEq/an6rQ=', '赵梓萱', 9, 2, '2020-06-01 00:00:00', 2, '13800001005', 1, 1, NULL, '2026-11-20 09:00:00', '2026-11-20 09:00:00', '2026-11-20 09:00:00', 0, NULL),
  (106, '852fc963-9630-4a74-ab85-c9630da741eb', 'student07', 'RA6atJcbedAQUA/3jTcC85RuVuedZEgkeWUCiagtwhz6SjEKerC4IvFQe1OGSvbk+tPZGfkInRrmipPgHU6tzcpaQfdJkV9cXSGoxyldrWSFxblfpGGDxVisQrtrH7N1AEyi6u3h4iYrwkf4sPV8xoU8ZpOhlKmLEjDEq/an6rQ=', '孙浩然', 9, 1, '2021-06-01 00:00:00', 3, '13800001006', 1, 1, NULL, '2026-11-20 09:00:00', '2026-11-20 09:00:00', '2026-11-20 09:00:00', 0, NULL),
  (107, 'fc9630da-0da7-41eb-a2fc-30da741eb852', 'student08', 'RA6atJcbedAQUA/3jTcC85RuVuedZEgkeWUCiagtwhz6SjEKerC4IvFQe1OGSvbk+tPZGfkInRrmipPgHU6tzcpaQfdJkV9cXSGoxyldrWSFxblfpGGDxVisQrtrH7N1AEyi6u3h4iYrwkf4sPV8xoU8ZpOhlKmLEjDEq/an6rQ=', '周梦洁', 10, 2, '2021-06-01 00:00:00', 3, '13800001007', 1, 1, NULL, '2026-11-20 09:00:00', '2026-11-20 09:00:00', '2026-11-20 09:00:00', 0, NULL),
  (108, '630da741-741e-4852-a963-a741eb852fc9', 'teacher', 'D1AGFL+Gx37t0NPG4d6biYP5Z31cNbwhK5w1lUeiHB2zagqbk8efYfSjYoh1Z/j1dkiRjHU+b0EpwzCh8IGsksJjzD65ci5LsnodQVf4Uj6D3pwoscXGqmkjjpzvSJbx42swwNTA+QoDU8YLo7JhtbUK2X0qCjFGpd+8eJ5BGvk=', '王老师', 32, 1, '1993-03-15 00:00:00', 13, '13900001111', 3, 1, NULL, '2026-11-20 09:00:00', '2026-11-20 09:00:00', '2026-11-20 09:00:00', 0, NULL);

INSERT INTO `t_exam_paper_answer` (id, exam_paper_id, paper_name, paper_type, subject_id, system_score, user_score, paper_score, question_correct, question_count, do_time, status, create_user, create_time, task_exam_id) VALUES
  (100, 100, '一年级数学 · 期末综合卷（固定试卷）', 1, @sid_1_sx, 400, 400, 450, 5, 6, 900, 2, 100, '2026-11-20 09:00:00', NULL),
  (101, 100, '一年级数学 · 期末综合卷（固定试卷）', 1, @sid_1_sx, 200, 200, 450, 3, 6, 1300, 1, 101, '2026-11-20 09:00:00', NULL),
  (102, 100, '一年级数学 · 期末综合卷（固定试卷）', 1, @sid_1_sx, 250, 250, 450, 3, 6, 1800, 2, 102, '2026-11-20 09:00:00', NULL),
  (103, 103, '二年级数学 · 单元测试（固定试卷）', 1, @sid_2_sx, 450, 450, 450, 6, 6, 1100, 2, 103, '2026-11-20 09:00:00', NULL),
  (104, 103, '二年级数学 · 单元测试（固定试卷）', 1, @sid_2_sx, 250, 250, 450, 4, 6, 1500, 1, 104, '2026-11-20 09:00:00', NULL),
  (105, 106, '三年级数学 · 综合测评（固定试卷）', 1, @sid_3_sx, 400, 400, 500, 4, 6, 2000, 2, 106, '2026-11-20 09:00:00', NULL),
  (106, 106, '三年级数学 · 综合测评（固定试卷）', 1, @sid_3_sx, 500, 500, 500, 6, 6, 1600, 2, 107, '2026-11-20 09:00:00', NULL),
  (107, 101, '一年级语文 · 期末综合卷（时段试卷）', 4, @sid_1_yw, 300, 300, 500, 4, 7, 2400, 2, 100, '2026-11-20 09:00:00', NULL),
  (108, 101, '一年级语文 · 期末综合卷（时段试卷）', 4, @sid_1_yw, 100, 100, 500, 2, 7, 2700, 1, 102, '2026-11-20 09:00:00', NULL),
  (109, 104, '二年级语文 · 期中测评（时段试卷）', 4, @sid_2_yw, 450, 450, 450, 6, 6, 2600, 2, 105, '2026-11-20 09:00:00', NULL),
  (110, 107, '三年级语文 · 期末测评（时段试卷）', 4, @sid_3_yw, 250, 250, 500, 2, 6, 3000, 2, 106, '2026-11-20 09:00:00', NULL),
  (111, 105, '二年级英语 · 单元测试（固定试卷）', 1, @sid_2_yy, 300, 300, 350, 4, 5, 800, 2, 103, '2026-11-20 09:00:00', NULL),
  (112, 108, '三年级英语 · 综合测评（固定试卷）', 1, @sid_3_yy, 400, 400, 400, 5, 5, 1400, 2, 107, '2026-11-20 09:00:00', NULL),
  (113, 102, '一年级英语 · 期末测评（任务试卷）', 6, @sid_1_yy, 450, 450, 500, 6, 7, 700, 2, 100, '2026-11-20 09:00:00', NULL),
  (114, 102, '一年级英语 · 期末测评（任务试卷）', 6, @sid_1_yy, 350, 350, 500, 4, 7, 700, 2, 101, '2026-11-20 09:00:00', NULL);

INSERT INTO `t_exam_paper_question_customer_answer` (id, question_id, exam_paper_id, exam_paper_answer_id, question_type, subject_id, customer_score, question_score, question_text_content_id, answer, text_content_id, do_right, create_user, create_time, item_order) VALUES
  (100, 100, 100, 100, 1, @sid_1_sx, 50, 50, 100, 'B', NULL, 1, 100, '2026-11-20 09:00:00', 1),
  (101, 101, 100, 100, 1, @sid_1_sx, 50, 50, 101, 'B', NULL, 1, 100, '2026-11-20 09:00:00', 2),
  (102, 102, 100, 100, 3, @sid_1_sx, 50, 50, 102, 'A', NULL, 1, 100, '2026-11-20 09:00:00', 3),
  (103, 103, 100, 100, 2, @sid_1_sx, 100, 100, 103, 'A,C', NULL, 1, 100, '2026-11-20 09:00:00', 4),
  (104, 104, 100, 100, 4, @sid_1_sx, 50, 100, 104, NULL, 163, 0, 100, '2026-11-20 09:00:00', 5),
  (105, 105, 100, 100, 5, @sid_1_sx, 100, 100, 105, NULL, 164, 1, 100, '2026-11-20 09:00:00', 6),
  (106, 100, 100, 101, 1, @sid_1_sx, 50, 50, 100, 'B', NULL, 1, 101, '2026-11-20 09:00:00', 1),
  (107, 101, 100, 101, 1, @sid_1_sx, 50, 50, 101, 'B', NULL, 1, 101, '2026-11-20 09:00:00', 2),
  (108, 102, 100, 101, 3, @sid_1_sx, 0, 50, 102, 'B', NULL, 0, 101, '2026-11-20 09:00:00', 3),
  (109, 103, 100, 101, 2, @sid_1_sx, 100, 100, 103, 'A,C', NULL, 1, 101, '2026-11-20 09:00:00', 4),
  (110, 104, 100, 101, 4, @sid_1_sx, 0, 100, 104, NULL, 165, NULL, 101, '2026-11-20 09:00:00', 5),
  (111, 105, 100, 101, 5, @sid_1_sx, 0, 100, 105, NULL, 166, NULL, 101, '2026-11-20 09:00:00', 6),
  (112, 100, 100, 102, 1, @sid_1_sx, 50, 50, 100, 'B', NULL, 1, 102, '2026-11-20 09:00:00', 1),
  (113, 101, 100, 102, 1, @sid_1_sx, 50, 50, 101, 'B', NULL, 1, 102, '2026-11-20 09:00:00', 2),
  (114, 102, 100, 102, 3, @sid_1_sx, 0, 50, 102, 'B', NULL, 0, 102, '2026-11-20 09:00:00', 3),
  (115, 103, 100, 102, 2, @sid_1_sx, 0, 100, 103, 'A', NULL, 0, 102, '2026-11-20 09:00:00', 4),
  (116, 104, 100, 102, 4, @sid_1_sx, 50, 100, 104, NULL, 167, 0, 102, '2026-11-20 09:00:00', 5),
  (117, 105, 100, 102, 5, @sid_1_sx, 100, 100, 105, NULL, 168, 1, 102, '2026-11-20 09:00:00', 6),
  (118, 120, 103, 103, 1, @sid_2_sx, 50, 50, 120, 'B', NULL, 1, 103, '2026-11-20 09:00:00', 1),
  (119, 121, 103, 103, 1, @sid_2_sx, 50, 50, 121, 'B', NULL, 1, 103, '2026-11-20 09:00:00', 2),
  (120, 122, 103, 103, 3, @sid_2_sx, 50, 50, 122, 'A', NULL, 1, 103, '2026-11-20 09:00:00', 3),
  (121, 123, 103, 103, 2, @sid_2_sx, 100, 100, 123, 'B,C', NULL, 1, 103, '2026-11-20 09:00:00', 4),
  (122, 124, 103, 103, 4, @sid_2_sx, 100, 100, 124, NULL, 169, 1, 103, '2026-11-20 09:00:00', 5),
  (123, 125, 103, 103, 5, @sid_2_sx, 100, 100, 125, NULL, 170, 1, 103, '2026-11-20 09:00:00', 6),
  (124, 120, 103, 104, 1, @sid_2_sx, 50, 50, 120, 'B', NULL, 1, 104, '2026-11-20 09:00:00', 1),
  (125, 121, 103, 104, 1, @sid_2_sx, 50, 50, 121, 'B', NULL, 1, 104, '2026-11-20 09:00:00', 2),
  (126, 122, 103, 104, 3, @sid_2_sx, 50, 50, 122, 'A', NULL, 1, 104, '2026-11-20 09:00:00', 3),
  (127, 123, 103, 104, 2, @sid_2_sx, 100, 100, 123, 'B,C', NULL, 1, 104, '2026-11-20 09:00:00', 4),
  (128, 124, 103, 104, 4, @sid_2_sx, 0, 100, 124, NULL, 171, NULL, 104, '2026-11-20 09:00:00', 5),
  (129, 125, 103, 104, 5, @sid_2_sx, 0, 100, 125, NULL, 172, NULL, 104, '2026-11-20 09:00:00', 6),
  (130, 137, 106, 105, 1, @sid_3_sx, 50, 50, 137, 'B', NULL, 1, 106, '2026-11-20 09:00:00', 1),
  (131, 138, 106, 105, 1, @sid_3_sx, 0, 50, 138, 'A', NULL, 0, 106, '2026-11-20 09:00:00', 2),
  (132, 139, 106, 105, 3, @sid_3_sx, 50, 50, 139, 'B', NULL, 1, 106, '2026-11-20 09:00:00', 3),
  (133, 140, 106, 105, 2, @sid_3_sx, 100, 100, 140, 'A,C', NULL, 1, 106, '2026-11-20 09:00:00', 4),
  (134, 141, 106, 105, 4, @sid_3_sx, 50, 100, 141, NULL, 173, 0, 106, '2026-11-20 09:00:00', 5),
  (135, 142, 106, 105, 5, @sid_3_sx, 150, 150, 142, NULL, 174, 1, 106, '2026-11-20 09:00:00', 6),
  (136, 137, 106, 106, 1, @sid_3_sx, 50, 50, 137, 'B', NULL, 1, 107, '2026-11-20 09:00:00', 1),
  (137, 138, 106, 106, 1, @sid_3_sx, 50, 50, 138, 'C', NULL, 1, 107, '2026-11-20 09:00:00', 2),
  (138, 139, 106, 106, 3, @sid_3_sx, 50, 50, 139, 'B', NULL, 1, 107, '2026-11-20 09:00:00', 3),
  (139, 140, 106, 106, 2, @sid_3_sx, 100, 100, 140, 'A,C', NULL, 1, 107, '2026-11-20 09:00:00', 4),
  (140, 141, 106, 106, 4, @sid_3_sx, 100, 100, 141, NULL, 175, 1, 107, '2026-11-20 09:00:00', 5),
  (141, 142, 106, 106, 5, @sid_3_sx, 150, 150, 142, NULL, 176, 1, 107, '2026-11-20 09:00:00', 6),
  (142, 106, 101, 107, 1, @sid_1_yw, 0, 50, 106, 'B', NULL, 0, 100, '2026-11-20 09:00:00', 1),
  (143, 107, 101, 107, 1, @sid_1_yw, 0, 50, 107, 'A', NULL, 0, 100, '2026-11-20 09:00:00', 2),
  (144, 108, 101, 107, 3, @sid_1_yw, 50, 50, 108, 'A', NULL, 1, 100, '2026-11-20 09:00:00', 3),
  (145, 112, 101, 107, 3, @sid_1_yw, 50, 50, 112, 'A', NULL, 1, 100, '2026-11-20 09:00:00', 4),
  (146, 109, 101, 107, 2, @sid_1_yw, 100, 100, 109, 'A,C', NULL, 1, 100, '2026-11-20 09:00:00', 5),
  (147, 110, 101, 107, 4, @sid_1_yw, 0, 100, 110, NULL, 177, 0, 100, '2026-11-20 09:00:00', 6),
  (148, 111, 101, 107, 5, @sid_1_yw, 100, 100, 111, NULL, 178, 1, 100, '2026-11-20 09:00:00', 7),
  (149, 106, 101, 108, 1, @sid_1_yw, 50, 50, 106, 'A', NULL, 1, 102, '2026-11-20 09:00:00', 1),
  (150, 107, 101, 108, 1, @sid_1_yw, 0, 50, 107, 'A', NULL, 0, 102, '2026-11-20 09:00:00', 2),
  (151, 108, 101, 108, 3, @sid_1_yw, 0, 50, 108, 'B', NULL, 0, 102, '2026-11-20 09:00:00', 3),
  (152, 112, 101, 108, 3, @sid_1_yw, 50, 50, 112, 'A', NULL, 1, 102, '2026-11-20 09:00:00', 4),
  (153, 109, 101, 108, 2, @sid_1_yw, 0, 100, 109, 'A', NULL, 0, 102, '2026-11-20 09:00:00', 5),
  (154, 110, 101, 108, 4, @sid_1_yw, 0, 100, 110, NULL, 179, NULL, 102, '2026-11-20 09:00:00', 6),
  (155, 111, 101, 108, 5, @sid_1_yw, 0, 100, 111, NULL, 180, NULL, 102, '2026-11-20 09:00:00', 7),
  (156, 126, 104, 109, 1, @sid_2_yw, 50, 50, 126, 'A', NULL, 1, 105, '2026-11-20 09:00:00', 1),
  (157, 127, 104, 109, 1, @sid_2_yw, 50, 50, 127, 'B', NULL, 1, 105, '2026-11-20 09:00:00', 2),
  (158, 128, 104, 109, 3, @sid_2_yw, 50, 50, 128, 'A', NULL, 1, 105, '2026-11-20 09:00:00', 3),
  (159, 129, 104, 109, 2, @sid_2_yw, 100, 100, 129, 'A,C,D', NULL, 1, 105, '2026-11-20 09:00:00', 4),
  (160, 130, 104, 109, 4, @sid_2_yw, 100, 100, 130, NULL, 181, 1, 105, '2026-11-20 09:00:00', 5),
  (161, 131, 104, 109, 5, @sid_2_yw, 100, 100, 131, NULL, 182, 1, 105, '2026-11-20 09:00:00', 6),
  (162, 143, 107, 110, 1, @sid_3_yw, 0, 50, 143, 'B', NULL, 0, 106, '2026-11-20 09:00:00', 1),
  (163, 144, 107, 110, 1, @sid_3_yw, 50, 50, 144, 'C', NULL, 1, 106, '2026-11-20 09:00:00', 2),
  (164, 145, 107, 110, 3, @sid_3_yw, 0, 50, 145, 'B', NULL, 0, 106, '2026-11-20 09:00:00', 3),
  (165, 146, 107, 110, 2, @sid_3_yw, 0, 100, 146, 'A', NULL, 0, 106, '2026-11-20 09:00:00', 4),
  (166, 147, 107, 110, 4, @sid_3_yw, 50, 100, 147, NULL, 183, 0, 106, '2026-11-20 09:00:00', 5),
  (167, 148, 107, 110, 5, @sid_3_yw, 150, 150, 148, NULL, 184, 1, 106, '2026-11-20 09:00:00', 6),
  (168, 132, 105, 111, 1, @sid_2_yy, 50, 50, 132, 'B', NULL, 1, 103, '2026-11-20 09:00:00', 1),
  (169, 133, 105, 111, 1, @sid_2_yy, 50, 50, 133, 'B', NULL, 1, 103, '2026-11-20 09:00:00', 2),
  (170, 134, 105, 111, 3, @sid_2_yy, 0, 50, 134, 'B', NULL, 0, 103, '2026-11-20 09:00:00', 3),
  (171, 135, 105, 111, 4, @sid_2_yy, 100, 100, 135, NULL, 185, 1, 103, '2026-11-20 09:00:00', 4),
  (172, 136, 105, 111, 5, @sid_2_yy, 100, 100, 136, NULL, 186, 1, 103, '2026-11-20 09:00:00', 5),
  (173, 149, 108, 112, 1, @sid_3_yy, 50, 50, 149, 'B', NULL, 1, 107, '2026-11-20 09:00:00', 1),
  (174, 150, 108, 112, 1, @sid_3_yy, 50, 50, 150, 'D', NULL, 1, 107, '2026-11-20 09:00:00', 2),
  (175, 151, 108, 112, 3, @sid_3_yy, 50, 50, 151, 'A', NULL, 1, 107, '2026-11-20 09:00:00', 3),
  (176, 152, 108, 112, 4, @sid_3_yy, 100, 100, 152, NULL, 187, 1, 107, '2026-11-20 09:00:00', 4),
  (177, 153, 108, 112, 5, @sid_3_yy, 150, 150, 153, NULL, 188, 1, 107, '2026-11-20 09:00:00', 5),
  (178, 113, 102, 113, 1, @sid_1_yy, 50, 50, 113, 'B', NULL, 1, 100, '2026-11-20 09:00:00', 1),
  (179, 114, 102, 113, 1, @sid_1_yy, 50, 50, 114, 'B', NULL, 1, 100, '2026-11-20 09:00:00', 2),
  (180, 119, 102, 113, 1, @sid_1_yy, 50, 50, 119, 'C', NULL, 1, 100, '2026-11-20 09:00:00', 3),
  (181, 115, 102, 113, 3, @sid_1_yy, 50, 50, 115, 'A', NULL, 1, 100, '2026-11-20 09:00:00', 4),
  (182, 116, 102, 113, 2, @sid_1_yy, 100, 100, 116, 'A,B,D', NULL, 1, 100, '2026-11-20 09:00:00', 5),
  (183, 117, 102, 113, 4, @sid_1_yy, 100, 100, 117, NULL, 189, 1, 100, '2026-11-20 09:00:00', 6),
  (184, 118, 102, 113, 5, @sid_1_yy, 50, 100, 118, NULL, 190, 0, 100, '2026-11-20 09:00:00', 7),
  (185, 113, 102, 114, 1, @sid_1_yy, 0, 50, 113, 'A', NULL, 0, 101, '2026-11-20 09:00:00', 1),
  (186, 114, 102, 114, 1, @sid_1_yy, 0, 50, 114, 'A', NULL, 0, 101, '2026-11-20 09:00:00', 2),
  (187, 119, 102, 114, 1, @sid_1_yy, 50, 50, 119, 'C', NULL, 1, 101, '2026-11-20 09:00:00', 3),
  (188, 115, 102, 114, 3, @sid_1_yy, 50, 50, 115, 'A', NULL, 1, 101, '2026-11-20 09:00:00', 4),
  (189, 116, 102, 114, 2, @sid_1_yy, 100, 100, 116, 'A,B,D', NULL, 1, 101, '2026-11-20 09:00:00', 5),
  (190, 117, 102, 114, 4, @sid_1_yy, 100, 100, 117, NULL, 191, 1, 101, '2026-11-20 09:00:00', 6),
  (191, 118, 102, 114, 5, @sid_1_yy, 50, 100, 118, NULL, 192, 0, 101, '2026-11-20 09:00:00', 7);

INSERT INTO `t_task_exam` (id, title, grade_level, frame_text_content_id, create_user, create_user_name, create_time, deleted) VALUES
  (100, '一年级英语期末测评任务', 1, 193, 2, 'admin', '2026-11-20 09:00:00', 0);

INSERT INTO `t_task_exam_customer_answer` (id, task_exam_id, text_content_id, create_user, create_time) VALUES
  (100, 100, 194, 100, '2026-11-20 09:00:00'),
  (101, 100, 195, 101, '2026-11-20 09:00:00');

INSERT INTO `t_message` (id, title, content, send_user_id, send_user_name, send_real_name, read_count, receive_user_count, create_time) VALUES
  (100, '关于期末考试安排的通知', '各位同学：期末考试定于下月第一周进行，请合理安排复习时间，按时参加考试。', 108, 'admin', '管理员', 1, 3, '2026-11-20 09:00:00'),
  (101, '新题型上线：多项选择题', '题库已新增多项选择题型，请注意多选题需全部选对才得分，少选、错选均不得分。', 108, 'admin', '管理员', 3, 8, '2026-11-20 09:00:00'),
  (102, '关于参加英语周测的提醒', '一年级英语期末测评任务已发布，请在“任务中心”完成，每位同学只能作答一次。', 108, 'admin', '管理员', 0, 3, '2026-11-20 09:00:00'),
  (103, '错题本使用小技巧', '答错的题目会自动进入错题本，建议每周整理一次，重点复习其中的高频错题。', 108, 'admin', '管理员', 1, 5, '2026-11-20 09:00:00');

INSERT INTO `t_message_user` (id, message_id, receive_user_id, receive_user_name, receive_real_name, readed, read_time, create_time) VALUES
  (100, 100, 100, 'student01', '张小明', 1, '2026-11-20 09:00:00', '2026-11-20 09:00:00'),
  (101, 100, 101, 'student02', '李欣怡', 0, NULL, '2026-11-20 09:00:00'),
  (102, 100, 102, 'student03', '王子涵', 0, NULL, '2026-11-20 09:00:00'),
  (103, 101, 100, 'student01', '张小明', 1, '2026-11-20 09:00:00', '2026-11-20 09:00:00'),
  (104, 101, 101, 'student02', '李欣怡', 0, NULL, '2026-11-20 09:00:00'),
  (105, 101, 102, 'student03', '王子涵', 0, NULL, '2026-11-20 09:00:00'),
  (106, 101, 103, 'student04', '陈思远', 1, '2026-11-20 09:00:00', '2026-11-20 09:00:00'),
  (107, 101, 104, 'student05', '刘佳琪', 0, NULL, '2026-11-20 09:00:00'),
  (108, 101, 105, 'student06', '赵梓萱', 0, NULL, '2026-11-20 09:00:00'),
  (109, 101, 106, 'student07', '孙浩然', 1, '2026-11-20 09:00:00', '2026-11-20 09:00:00'),
  (110, 101, 107, 'student08', '周梦洁', 0, NULL, '2026-11-20 09:00:00'),
  (111, 102, 100, 'student01', '张小明', 0, NULL, '2026-11-20 09:00:00'),
  (112, 102, 101, 'student02', '李欣怡', 0, NULL, '2026-11-20 09:00:00'),
  (113, 102, 102, 'student03', '王子涵', 0, NULL, '2026-11-20 09:00:00'),
  (114, 103, 103, 'student04', '陈思远', 0, NULL, '2026-11-20 09:00:00'),
  (115, 103, 104, 'student05', '刘佳琪', 1, '2026-11-20 09:00:00', '2026-11-20 09:00:00'),
  (116, 103, 105, 'student06', '赵梓萱', 0, NULL, '2026-11-20 09:00:00'),
  (117, 103, 106, 'student07', '孙浩然', 0, NULL, '2026-11-20 09:00:00'),
  (118, 103, 107, 'student08', '周梦洁', 0, NULL, '2026-11-20 09:00:00');

INSERT INTO `t_user_event_log` (id, user_id, user_name, real_name, content, create_time) VALUES
  (100, 100, 'student01', '张小明', 'student01 登录了学之思开源考试系统', '2026-11-13 08:00:00'),
  (101, 103, 'student04', '陈思远', 'student04 开始答题', '2026-11-13 10:17:00'),
  (102, 105, 'student06', '赵梓萱', 'student06 开始答题', '2026-11-14 09:07:00'),
  (103, 1, 'student', '学生', 'student 提交试卷', '2026-11-14 11:24:00'),
  (104, 102, 'student03', '王子涵', 'student03 查看考试记录', '2026-11-14 13:41:00'),
  (105, 105, 'student06', '赵梓萱', 'student06 查看错题本', '2026-11-14 15:58:00'),
  (106, 1, 'student', '学生', 'student 修改了个人资料', '2026-11-14 17:15:00'),
  (107, 101, 'student02', '李欣怡', 'student02 提交试卷', '2026-11-15 10:14:00'),
  (108, 104, 'student05', '刘佳琪', 'student05 查看考试记录', '2026-11-15 12:31:00'),
  (109, 107, 'student08', '周梦洁', 'student08 查看错题本', '2026-11-15 14:48:00'),
  (110, 101, 'student02', '李欣怡', 'student02 修改了个人资料', '2026-11-15 16:05:00'),
  (111, 106, 'student07', '孙浩然', 'student07 查看考试记录', '2026-11-16 11:21:00'),
  (112, 100, 'student01', '张小明', 'student01 查看错题本', '2026-11-16 13:38:00'),
  (113, 103, 'student04', '陈思远', 'student04 修改了个人资料', '2026-11-16 15:55:00'),
  (114, 102, 'student03', '王子涵', 'student03 查看错题本', '2026-11-17 12:28:00'),
  (115, 105, 'student06', '赵梓萱', 'student06 修改了个人资料', '2026-11-17 14:45:00'),
  (116, 107, 'student08', '周梦洁', 'student08 修改了个人资料', '2026-11-18 13:35:00'),
  (117, 101, 'student02', '李欣怡', 'student02 登录了学之思开源考试系统', '2026-11-18 15:52:00'),
  (118, 104, 'student05', '刘佳琪', 'student05 开始答题', '2026-11-18 17:09:00'),
  (119, 107, 'student08', '周梦洁', 'student08 提交试卷', '2026-11-18 19:26:00'),
  (120, 101, 'student02', '李欣怡', 'student02 查看考试记录', '2026-11-18 09:43:00'),
  (121, 103, 'student04', '陈思远', 'student04 登录了学之思开源考试系统', '2026-11-19 14:42:00'),
  (122, 106, 'student07', '孙浩然', 'student07 开始答题', '2026-11-19 16:59:00'),
  (123, 100, 'student01', '张小明', 'student01 提交试卷', '2026-11-19 18:16:00'),
  (124, 103, 'student04', '陈思远', 'student04 查看考试记录', '2026-11-19 08:33:00'),
  (125, 1, 'student', '学生', 'student 开始答题', '2026-11-20 15:49:00'),
  (126, 102, 'student03', '王子涵', 'student03 提交试卷', '2026-11-20 17:06:00'),
  (127, 105, 'student06', '赵梓萱', 'student06 查看考试记录', '2026-11-20 19:23:00'),
  (128, 104, 'student05', '刘佳琪', 'student05 提交试卷', '2026-11-21 16:56:00'),
  (129, 107, 'student08', '周梦洁', 'student08 查看考试记录', '2026-11-21 18:13:00'),
  (130, 100, 'student01', '张小明', 'student01 查看考试记录', '2026-11-22 17:03:00'),
  (131, 103, 'student04', '陈思远', 'student04 查看错题本', '2026-11-22 19:20:00'),
  (132, 106, 'student07', '孙浩然', 'student07 修改了个人资料', '2026-11-22 09:37:00'),
  (133, 100, 'student01', '张小明', 'student01 登录了学之思开源考试系统', '2026-11-22 11:54:00'),
  (134, 103, 'student04', '陈思远', 'student04 开始答题', '2026-11-22 13:11:00'),
  (135, 105, 'student06', '赵梓萱', 'student06 查看错题本', '2026-11-23 18:10:00'),
  (136, 1, 'student', '学生', 'student 修改了个人资料', '2026-11-23 08:27:00'),
  (137, 102, 'student03', '王子涵', 'student03 登录了学之思开源考试系统', '2026-11-23 10:44:00'),
  (138, 105, 'student06', '赵梓萱', 'student06 开始答题', '2026-11-23 12:01:00'),
  (139, 101, 'student02', '李欣怡', 'student02 修改了个人资料', '2026-11-24 19:17:00'),
  (140, 104, 'student05', '刘佳琪', 'student05 登录了学之思开源考试系统', '2026-11-24 09:34:00'),
  (141, 107, 'student08', '周梦洁', 'student08 开始答题', '2026-11-24 11:51:00'),
  (142, 106, 'student07', '孙浩然', 'student07 登录了学之思开源考试系统', '2026-11-25 08:24:00'),
  (143, 100, 'student01', '张小明', 'student01 开始答题', '2026-11-25 10:41:00'),
  (144, 102, 'student03', '王子涵', 'student03 开始答题', '2026-11-26 09:31:00'),
  (145, 105, 'student06', '赵梓萱', 'student06 提交试卷', '2026-11-26 11:48:00'),
  (146, 1, 'student', '学生', 'student 查看考试记录', '2026-11-26 13:05:00'),
  (147, 102, 'student03', '王子涵', 'student03 查看错题本', '2026-11-26 15:22:00'),
  (148, 105, 'student06', '赵梓萱', 'student06 修改了个人资料', '2026-11-26 17:39:00');

-- 把任务试卷挂到任务上（等价于后台“任务创编”里选择试卷）
UPDATE `t_exam_paper` SET `task_exam_id` = 100 WHERE `id` = 102;


-- 校正 AUTO_INCREMENT，避免后续新增数据主键冲突
ALTER TABLE `t_subject` AUTO_INCREMENT = 109;
ALTER TABLE `t_text_content` AUTO_INCREMENT = 196;
ALTER TABLE `t_question` AUTO_INCREMENT = 154;
ALTER TABLE `t_exam_paper` AUTO_INCREMENT = 109;
ALTER TABLE `t_exam_paper_answer` AUTO_INCREMENT = 115;
ALTER TABLE `t_exam_paper_question_customer_answer` AUTO_INCREMENT = 192;
ALTER TABLE `t_task_exam` AUTO_INCREMENT = 101;
ALTER TABLE `t_task_exam_customer_answer` AUTO_INCREMENT = 102;
ALTER TABLE `t_message` AUTO_INCREMENT = 104;
ALTER TABLE `t_message_user` AUTO_INCREMENT = 119;
ALTER TABLE `t_user` AUTO_INCREMENT = 109;
ALTER TABLE `t_user_event_log` AUTO_INCREMENT = 149;

SET FOREIGN_KEY_CHECKS = 1;
-- 完成。

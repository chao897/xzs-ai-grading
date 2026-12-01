/**
 * 学之思（xzs）MySQL 扩展演示数据生成器
 * ============================================================================
 * 与 demo-data.mjs 的区别：
 *   demo-data.mjs  通过后端 HTTP 接口写入（需要后端 8000 端口在跑，适合体验完整流程）
 *   本脚本          直接生成 .sql 文件（纯离线，不依赖后端），可一次灌入大量数据
 *
 * 用法：
 *   node sql/seed-extra-demo.mjs                  # 生成 sql/seed-extra-mysql.sql
 *   node sql/seed-extra-demo.mjs --out other.sql  # 自定义输出路径
 *   node sql/seed-extra-demo.mjs --stdout         # 打印到控制台
 *
 * 与后端写入逻辑严格对齐（见 index 里“数据契约”）：
 *   - 分数一律 ×10 存储（ExamUtil.scoreFromVM：100 == 10.0 分）
 *   - t_text_content 承载 5 种 JSON：
 *       题目信息 {"titleContent","analyze","questionItemObjects":[{prefix,content,score,itemUuid}],"correct"}
 *       试卷框架 [{"name","questionItems":[{"id","itemOrder"}]}]
 *       任务框架 [{"examPaperId","examPaperName","itemOrder"}]
 *       任务作答 [{"examPaperId","examPaperAnswerId","status"}]
 *       主观题作答 ["答案1","答案2"](填空) / "纯文本"(简答)
 *   - 客观题(单选/判断/多选)交卷即判分；填空/简答 -> status=1 待批改(do_right 为 NULL)
 *   - 任务试卷每生只能做一次(ExamPaperTypeEnum.Task)
 *   - 随机数使用固定种子，保证每次生成结果一致、可复现
 */
import { writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, resolve } from 'node:path';

const __dirname = dirname(fileURLToPath(import.meta.url));

// ---------------------------------------------------------------------------
// 工具
// ---------------------------------------------------------------------------
const p = (t) => `<p>${t}</p>`;
const TF = [['A', '是'], ['B', '否']];
const opts = (arr) =>
  arr.map(([prefix, text]) => ({ prefix, content: p(text), score: null, itemUuid: null }));
const sc = (n) => Math.round(n * 10);
const q = (s) => `'${String(s).replace(/\\/g, '\\\\').replace(/'/g, "''")}'`;
const jq = (obj) => q(JSON.stringify(obj));

const TS = '2026-11-20 09:00:00';

// 固定种子随机（mulberry32），保证可复现
let _seed = 20261120;
function rnd() {
  _seed |= 0;
  _seed = (_seed + 0x6d2b79f5) | 0;
  let t = Math.imul(_seed ^ (_seed >>> 15), 1 | _seed);
  t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
  return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
}
const chance = (pct) => rnd() < pct;

// 主键游标：从 100 起，避开初始脚本(admin=2/student=1)与 demo-data.mjs 的自增段
const SEQ = {
  textContent: 100, subject: 100, question: 100, examPaper: 100,
  examPaperAnswer: 100, questionCustomerAnswer: 100, taskExam: 100,
  taskCustomerAnswer: 100, message: 100, messageUser: 100,
  user: 100, userEventLog: 100,
};
const next = (k) => SEQ[k]++;

const out = {
  textContent: [], subject: [], question: [], examPaper: [], examPaperAnswer: [],
  questionCustomerAnswer: [], taskExam: [], taskCustomerAnswer: [],
  message: [], messageUser: [], user: [], userEventLog: [],
};

// ---------------------------------------------------------------------------
// 1. 学科：3 个年级 × 3 个科目
//    脚本必须能独立灌进一个只有建表脚本 + 2 个账号的空库，所以 9 门学科全部插入。
//    为了和 demo-data.mjs 造的“一年级语文/数学/英语”不冲突，这里用 100+ 主键段，
//    并给学科名加上不重复的展示名；一年级沿用同名科目即可（(name,level) 组合唯一）。
// ---------------------------------------------------------------------------
const GRADE_NAME = { 1: '一年级', 2: '二年级', 3: '三年级' };
const EN = ['yw', 'sx', 'yy'];
const subjects = [];
let order = 1;
for (const level of [1, 2, 3]) {
  ['语文', '数学', '英语'].forEach((name, i) => {
    subjects.push({
      name, level, levelName: GRADE_NAME[level], itemOrder: order++,
      // SQL 变量名：@sid_1_yw / @sid_2_sx ...
      variable: `@sid_${level}_${EN[i]}`,
    });
  });
}
// 返回 SQL 变量名（不加引号），让后面的 INSERT 直接引用
const sid = (name, level) => {
  const found = subjects.find((s) => s.name === name && s.level === level);
  if (!found) throw new Error(`未定义学科：${name} / ${level}`);
  return found.variable;
};

// ---------------------------------------------------------------------------
// 2. 题库
// ---------------------------------------------------------------------------
const questions = [];

/**
 * @param {object} o
 * @param {number} o.level 年级  @param {string} o.subject 学科
 * @param {number} o.type 1单选 2多选 3判断 4填空 5简答
 * @param {number} o.points 分值(真实分) @param {number} o.difficult 1~5
 * @param {string} o.title 题干
 * @param {Array} [o.items] 选项 [[前缀,文本]]
 * @param {string} [o.correct] 单选/判断 'B'；多选 'A,C'；简答 参考答案
 * @param {string[]} [o.gapAnswers] 填空各空答案
 * @param {number[]} [o.gapScores] 填空各空分值(真实分)
 * @param {string} o.analyze 解析
 */
function addQuestion(o) {
  const id = next('question');
  const tcId = next('textContent');
  let itemObjects;
  let correctInJson = null;

  if (o.type === 4) {
    // 填空：每个空是 questionItemObjects 的一项，自带分值
    const gaps = o.gapScores || o.gapAnswers.map(() => o.points / o.gapAnswers.length);
    itemObjects = o.gapAnswers.map((a, i) => ({
      prefix: String(i + 1), content: p(a), score: sc(gaps[i]), itemUuid: null,
    }));
  } else if (o.type === 5) {
    // 简答：无选项，参考答案存 titleContent 同级的 correct 字段
    itemObjects = [];
    correctInJson = o.correct;
  } else {
    itemObjects = opts(o.type === 3 ? TF : o.items);
  }

  out.textContent.push(
    `(${tcId}, ${jq({
      titleContent: p(o.title),
      analyze: p(o.analyze),
      questionItemObjects: itemObjects,
      correct: correctInJson,
    })}, ${q(TS)})`
  );

  const rec = { id, tcId, ...o, gapScores: o.gapScores || (o.type === 4 ? o.gapAnswers.map(() => o.points / o.gapAnswers.length) : null) };
  questions.push(rec);

  // t_question.correct：多选存 "A,C"；填空为 NULL；简答存参考答案
  const correctDb = o.type === 4 ? 'NULL' : q(o.correct);
  out.question.push(
    `(${id}, ${o.type}, ${sid(o.subject, o.level)}, ${sc(o.points)}, ${o.level}, ` +
      `${o.difficult}, ${correctDb}, ${tcId}, 2, 1, ${q(TS)}, 0)`
  );
  return rec;
}

// ===== 一年级 数学（补 6 题 -> 共 15）=====
addQuestion({ level: 1, subject: '数学', type: 1, points: 5, difficult: 1,
  title: '下面哪个算式的结果等于 10？',
  items: [['A', '3 + 6'], ['B', '4 + 6'], ['C', '5 + 6'], ['D', '7 + 4']],
  correct: 'B', analyze: '4 + 6 = 10；其余分别是 9、11、11。' });
addQuestion({ level: 1, subject: '数学', type: 1, points: 5, difficult: 2,
  title: '小明有 8 支铅笔，用掉 3 支，还剩（　）支。',
  items: [['A', '4'], ['B', '5'], ['C', '6'], ['D', '11']],
  correct: 'B', analyze: '8 - 3 = 5，所以还剩 5 支。' });
addQuestion({ level: 1, subject: '数学', type: 3, points: 5, difficult: 1,
  title: '正方形有四条边，且四条边都相等。', correct: 'A',
  analyze: '正方形定义：四条边相等、四个角都是直角的四边形。' });
addQuestion({ level: 1, subject: '数学', type: 2, points: 10, difficult: 2,
  title: '下面哪些图形有 4 条边？',
  items: [['A', '正方形'], ['B', '三角形'], ['C', '长方形'], ['D', '圆形']],
  correct: 'A,C', analyze: '正方形和长方形都是四边形；三角形 3 条边，圆形没有直边。' });
addQuestion({ level: 1, subject: '数学', type: 4, points: 10, difficult: 2,
  title: '填数：5 + ____ = 12 ，17 - ____ = 9',
  gapAnswers: ['7', '8'], gapScores: [5, 5],
  analyze: '12 - 5 = 7；17 - 9 = 8。' });
addQuestion({ level: 1, subject: '数学', type: 5, points: 10, difficult: 3,
  title: '小红买笔记本 4 元、笔 3 元，付给售货员 10 元，应找回多少钱？请写出算式。',
  correct: '参考答案：10 - 4 - 3 = 3（元），应找回 3 元。',
  analyze: '可以用总钱数依次减去两样商品价格，或先求总价再减。' });

// ===== 一年级 语文（补 7 题 -> 共 14）=====
addQuestion({ level: 1, subject: '语文', type: 1, points: 5, difficult: 1,
  title: '“白日依山尽”的下一句是（　）',
  items: [['A', '黄河入海流'], ['B', '更上一层楼'], ['C', '春风吹又生'], ['D', '疑是地上霜']],
  correct: 'A', analyze: '出自王之涣《登鹳雀楼》：白日依山尽，黄河入海流。' });
addQuestion({ level: 1, subject: '语文', type: 1, points: 5, difficult: 2,
  title: '“不”字的笔画数是（　）',
  items: [['A', '3 画'], ['B', '4 画'], ['C', '5 画'], ['D', '2 画']],
  correct: 'B', analyze: '“不”的笔顺是横、撇、竖、点，共 4 画。' });
addQuestion({ level: 1, subject: '语文', type: 3, points: 5, difficult: 1,
  title: '“床前明月光”出自李白的《静夜思》。', correct: 'A',
  analyze: '《静夜思》：床前明月光，疑是地上霜。举头望明月，低头思故乡。' });
addQuestion({ level: 1, subject: '语文', type: 2, points: 10, difficult: 2,
  title: '下面属于“描写春天”的词语有（　）',
  items: [['A', '万物复苏'], ['B', '大雪纷飞'], ['C', '柳绿花红'], ['D', '秋高气爽']],
  correct: 'A,C', analyze: '“万物复苏”“柳绿花红”写春景；“大雪纷飞”是冬景，“秋高气爽”是秋景。' });
addQuestion({ level: 1, subject: '语文', type: 4, points: 10, difficult: 2,
  title: '补写古诗：举头望明月，________。',
  gapAnswers: ['低头思故乡'], gapScores: [10],
  analyze: '出自李白《静夜思》，下句是“低头思故乡”。' });
addQuestion({ level: 1, subject: '语文', type: 5, points: 10, difficult: 2,
  title: '请用“有的……有的……”写一句话。',
  correct: '参考答案：下课了，同学们有的跳绳，有的踢毽子。',
  analyze: '能正确使用“有的……有的……”构成并列、句子通顺即可。' });
addQuestion({ level: 1, subject: '语文', type: 3, points: 5, difficult: 1,
  title: '“妈”是左右结构的字。', correct: 'A',
  analyze: '“妈”由左边的“女”和右边的“马”组成，是左右结构。' });

// ===== 一年级 英语（补 7 题 -> 共 12）=====
addQuestion({ level: 1, subject: '英语', type: 1, points: 5, difficult: 1,
  title: 'This is ___ apple.', items: [['A', 'a'], ['B', 'an'], ['C', 'the'], ['D', 'two']],
  correct: 'B', analyze: 'apple 以元音音素开头，用不定冠词 an。' });
addQuestion({ level: 1, subject: '英语', type: 1, points: 5, difficult: 1,
  title: '“cat”的中文意思是（　）',
  items: [['A', '狗'], ['B', '猫'], ['C', '鸟'], ['D', '鱼']],
  correct: 'B', analyze: 'cat = 猫；dog = 狗，bird = 鸟，fish = 鱼。' });
addQuestion({ level: 1, subject: '英语', type: 3, points: 5, difficult: 1,
  title: '“Thank you.” 的意思是“谢谢你”。', correct: 'A',
  analyze: 'Thank you 表示感谢，可回答 You are welcome。' });
addQuestion({ level: 1, subject: '英语', type: 2, points: 10, difficult: 2,
  title: '下面哪些单词表示水果？',
  items: [['A', 'banana'], ['B', 'apple'], ['C', 'pencil'], ['D', 'orange']],
  correct: 'A,B,D', analyze: 'banana/apple/orange 都是水果；pencil 是铅笔。' });
addQuestion({ level: 1, subject: '英语', type: 4, points: 10, difficult: 2,
  title: '补全句子：— What is your name? — My name ___ Tom.',
  gapAnswers: ['is'], gapScores: [10], analyze: '主语 My name 为第三人称单数，用 is。' });
addQuestion({ level: 1, subject: '英语', type: 5, points: 10, difficult: 3,
  title: '请用英语写两句话介绍你的好朋友（名字、年龄或爱好）。',
  correct: '参考答案：This is my friend. His name is Jack. He is eight years old.',
  analyze: '要求句子完整、语法基本正确，能表达姓名与年龄/爱好即可。' });
addQuestion({ level: 1, subject: '英语', type: 1, points: 5, difficult: 2,
  title: 'Look! The children ___ playing football.',
  items: [['A', 'is'], ['B', 'am'], ['C', 'are'], ['D', 'be']],
  correct: 'C', analyze: 'The children 是复数，be 动词用 are。' });

// ===== 二年级 数学 =====
addQuestion({ level: 2, subject: '数学', type: 1, points: 5, difficult: 1,
  title: '6 × 7 = （　）', items: [['A', '36'], ['B', '42'], ['C', '48'], ['D', '56']],
  correct: 'B', analyze: '六七四十二，所以 6 × 7 = 42。' });
addQuestion({ level: 2, subject: '数学', type: 1, points: 5, difficult: 2,
  title: '下面哪个数既是 2 的倍数又是 5 的倍数？',
  items: [['A', '12'], ['B', '20'], ['C', '25'], ['D', '32']],
  correct: 'B', analyze: '同时是 2 和 5 的倍数末位必须是 0，只有 20 符合。' });
addQuestion({ level: 2, subject: '数学', type: 3, points: 5, difficult: 1,
  title: '所有的直角都一样大。', correct: 'A',
  analyze: '直角都是 90°，与位置和图形大小无关。' });
addQuestion({ level: 2, subject: '数学', type: 2, points: 10, difficult: 2,
  title: '下面各数中，哪些是三位数？',
  items: [['A', '98'], ['B', '105'], ['C', '999'], ['D', '1000']],
  correct: 'B,C', analyze: '三位数范围是 100~999，所以 105 和 999 符合。' });
addQuestion({ level: 2, subject: '数学', type: 4, points: 10, difficult: 2,
  title: '填数：8 × ____ = 56 ，____ ÷ 6 = 9',
  gapAnswers: ['7', '54'], gapScores: [5, 5],
  analyze: '56 ÷ 8 = 7；6 × 9 = 54。' });
addQuestion({ level: 2, subject: '数学', type: 5, points: 10, difficult: 3,
  title: '一根绳子长 24 米，平均剪成 6 段，每段长多少米？每段再剪成 2 小段，每小段长多少米？',
  correct: '参考答案：24 ÷ 6 = 4（米）；4 ÷ 2 = 2（米）。',
  analyze: '先求每大段长度，再对每段二等分。' });

// ===== 二年级 语文 =====
addQuestion({ level: 2, subject: '语文', type: 1, points: 5, difficult: 1,
  title: '“停车坐爱枫林晚”的下一句是（　）',
  items: [['A', '霜叶红于二月花'], ['B', '远上寒山石径斜'], ['C', '白云生处有人家'], ['D', '二月春风似剪刀']],
  correct: 'A', analyze: '出自杜牧《山行》：停车坐爱枫林晚，霜叶红于二月花。' });
addQuestion({ level: 2, subject: '语文', type: 1, points: 5, difficult: 2,
  title: '“亡羊补牢”这个成语告诉我们（　）',
  items: [['A', '羊丢了就不要管了'], ['B', '出了问题及时补救还不算晚'], ['C', '做事要坚持到底'], ['D', '要多养几只羊']],
  correct: 'B', analyze: '“亡羊补牢，为时不晚”强调出了问题及时补救，可避免更大损失。' });
addQuestion({ level: 2, subject: '语文', type: 3, points: 5, difficult: 1,
  title: '“一”字只有一笔。', correct: 'A', analyze: '“一”是单一笔画“横”，共 1 画。' });
addQuestion({ level: 2, subject: '语文', type: 2, points: 10, difficult: 2,
  title: '下面词语书写完全正确的有（　）',
  items: [['A', '精卫填海'], ['B', '守株待免'], ['C', '拔苗助长'], ['D', '掩耳盗铃']],
  correct: 'A,C,D', analyze: 'B 应为“守株待兔”，“免”是错别字。' });
addQuestion({ level: 2, subject: '语文', type: 4, points: 10, difficult: 2,
  title: '照样子写词语：例——白花花，请再写两个 ABB 式词语：____ 、____',
  gapAnswers: ['红彤彤', '绿油油'], gapScores: [5, 5],
  analyze: 'ABB 式词语如红彤彤、绿油油、金灿灿，合理即可。' });
addQuestion({ level: 2, subject: '语文', type: 5, points: 10, difficult: 3,
  title: '请写一段话（不少于三句），介绍你最喜欢的一种小动物。',
  correct: '参考答案：我最喜欢小白兔。它有两只长长的耳朵，眼睛红红的像宝石。它爱吃青草和胡萝卜，跑起来一蹦一跳，非常可爱。',
  analyze: '语句通顺、条理清楚，能抓住外形和习性描写即可。' });

// ===== 二年级 英语 =====
addQuestion({ level: 2, subject: '英语', type: 1, points: 5, difficult: 1,
  title: '— How old are you? — ___',
  items: [['A', 'I am fine'], ['B', 'I am nine'], ['C', 'I am a boy'], ['D', 'It is nine']],
  correct: 'B', analyze: 'How old 询问年龄，回答用年龄数字。' });
addQuestion({ level: 2, subject: '英语', type: 1, points: 5, difficult: 2,
  title: 'The plural form of “box” is ___',
  items: [['A', 'boxs'], ['B', 'boxes'], ['C', 'boxies'], ['D', 'box']],
  correct: 'B', analyze: '以 x 结尾的名词变复数加 -es，即 boxes。' });
addQuestion({ level: 2, subject: '英语', type: 3, points: 5, difficult: 1,
  title: '“Monday” 是表示星期的单词。', correct: 'A',
  analyze: 'Monday（星期一）属于星期类单词。' });
addQuestion({ level: 2, subject: '英语', type: 4, points: 10, difficult: 2,
  title: '补全句子：There ___ two books on the desk.',
  gapAnswers: ['are'], gapScores: [10], analyze: 'two books 是复数，There be 句型用 are。' });
addQuestion({ level: 2, subject: '英语', type: 5, points: 10, difficult: 3,
  title: '请用英语写一写你的一天：I get up at ...',
  correct: '参考答案：I get up at seven. I go to school at eight. I have lunch at twelve.',
  analyze: '能正确使用一般现在时和 at + 时间表达即可。' });

// ===== 三年级 数学 =====
addQuestion({ level: 3, subject: '数学', type: 1, points: 5, difficult: 2,
  title: '一个长方形的长是 8 厘米，宽是 5 厘米，周长是（　）厘米。',
  items: [['A', '13'], ['B', '26'], ['C', '40'], ['D', '18']],
  correct: 'B', analyze: '周长 = (长 + 宽) × 2 = (8 + 5) × 2 = 26 厘米。' });
addQuestion({ level: 3, subject: '数学', type: 1, points: 5, difficult: 3,
  title: '24 时计时法中，下午 3 时 30 分记作（　）',
  items: [['A', '3:30'], ['B', '13:30'], ['C', '15:30'], ['D', '17:30']],
  correct: 'C', analyze: '下午时刻 + 12 小时：3 时 30 分 + 12 时 = 15 时 30 分。' });
addQuestion({ level: 3, subject: '数学', type: 3, points: 5, difficult: 3,
  title: '0 除以任何数都得 0。', correct: 'B',
  analyze: '0 不能作除数，所以“0 除以任何数都得 0”这一说法错误。' });
addQuestion({ level: 3, subject: '数学', type: 2, points: 10, difficult: 3,
  title: '下面各数中哪些是 3 的倍数？',
  items: [['A', '27'], ['B', '35'], ['C', '81'], ['D', '92']],
  correct: 'A,C', analyze: '各位数字之和是 3 的倍数：27→9、81→9；35→8、92→11 都不是。' });
addQuestion({ level: 3, subject: '数学', type: 4, points: 10, difficult: 3,
  title: '填空：1 千米 = ____ 米，1 吨 = ____ 千克',
  gapAnswers: ['1000', '1000'], gapScores: [5, 5],
  analyze: '长度：1 千米 = 1000 米；质量：1 吨 = 1000 千克。' });
addQuestion({ level: 3, subject: '数学', type: 5, points: 15, difficult: 4,
  title: '一个长方形操场，长 60 米，宽 40 米。小明沿操场跑了两圈，一共跑了多少米？',
  correct: '参考答案：(60 + 40) × 2 = 200（米），200 × 2 = 400（米）。',
  analyze: '先求一圈周长，再乘圈数。' });

// ===== 三年级 语文 =====
addQuestion({ level: 3, subject: '语文', type: 1, points: 5, difficult: 2,
  title: '“独在异乡为异客，每逢佳节倍思亲”出自（　）',
  items: [['A', '王维《九月九日忆山东兄弟》'], ['B', '李白《静夜思》'], ['C', '杜甫《春望》'], ['D', '孟浩然《春晓》']],
  correct: 'A', analyze: '这是王维《九月九日忆山东兄弟》中的名句。' });
addQuestion({ level: 3, subject: '语文', type: 1, points: 5, difficult: 3,
  title: '下面句子没有语病的是（　）',
  items: [['A', '通过这次活动，使我懂得了道理。'], ['B', '他大约十岁左右。'], ['C', '我们要养成良好的学习习惯。'], ['D', '同学们基本上全都来了。']],
  correct: 'C', analyze: 'A 缺主语，B 语意重复，D 前后矛盾；只有 C 表达正确。' });
addQuestion({ level: 3, subject: '语文', type: 3, points: 5, difficult: 2,
  title: '“比喻”和“拟人”都是常见的修辞手法。', correct: 'A',
  analyze: '比喻、拟人、排比、夸张等都是常见修辞手法。' });
addQuestion({ level: 3, subject: '语文', type: 2, points: 10, difficult: 3,
  title: '下面属于“四大名著”的是（　）',
  items: [['A', '《水浒传》'], ['B', '《聊斋志异》'], ['C', '《三国演义》'], ['D', '《儒林外史》']],
  correct: 'A,C', analyze: '四大名著：红楼梦、西游记、水浒传、三国演义。' });
addQuestion({ level: 3, subject: '语文', type: 4, points: 10, difficult: 3,
  title: '把成语补充完整：____ 苗助长 、守株待 ____',
  gapAnswers: ['拔', '兔'], gapScores: [5, 5],
  analyze: '拔苗助长、守株待兔。注意“拔”不要写成“拨”。' });
addQuestion({ level: 3, subject: '语文', type: 5, points: 15, difficult: 4,
  title: '“秋天的雨，是一把钥匙。”这句话用了什么修辞手法？请仿写一句。',
  correct: '参考答案：用了比喻的修辞手法，把“秋天的雨”比作“钥匙”。仿写示例：春天的风，是一支画笔。',
  analyze: '能判断比喻并仿写出结构相同的句子即可。' });

// ===== 三年级 英语 =====
addQuestion({ level: 3, subject: '英语', type: 1, points: 5, difficult: 2,
  title: 'She ___ to school by bike every day.',
  items: [['A', 'go'], ['B', 'goes'], ['C', 'going'], ['D', 'went']],
  correct: 'B', analyze: 'every day 表一般现在时，主语 She 为第三人称单数，动词加 -es。' });
addQuestion({ level: 3, subject: '英语', type: 1, points: 5, difficult: 3,
  title: 'Which sentence is correct?',
  items: [['A', 'I have a orange.'], ['B', 'He can sings well.'], ['C', 'There are some milk.'], ['D', 'She likes reading books.']],
  correct: 'D', analyze: 'A 应为 an orange，B 应为 can sing，C 应为 There is some milk。' });
addQuestion({ level: 3, subject: '英语', type: 3, points: 5, difficult: 2,
  title: '“go” 的过去式是 “went”。', correct: 'A',
  analyze: 'go 是不规则动词，过去式为 went。' });
addQuestion({ level: 3, subject: '英语', type: 4, points: 10, difficult: 3,
  title: '补全句子：I ___ (be) good at English. My brother ___ (be) good at math too.',
  gapAnswers: ['am', 'is'], gapScores: [5, 5],
  analyze: '主语 I 用 am；My brother 是第三人称单数，用 is。' });
addQuestion({ level: 3, subject: '英语', type: 5, points: 15, difficult: 4,
  title: '请用英语写 3~4 句介绍你的周末计划（至少用到两处 be going to 或 will）。',
  correct: '参考答案：This weekend I am going to visit my grandparents. We will have dinner together. I am going to play football with my friends on Sunday.',
  analyze: '时态正确、句子完整，能表达周末安排即可。' });

const byKey = (level, subject) => questions.filter((x) => x.level === level && x.subject === subject);
const pick = (arr, n) => arr.slice(0, n);

// ---------------------------------------------------------------------------
// 3. 试卷（按题型分组，跳过空组——后端要求每题都有分组标题）
// ---------------------------------------------------------------------------
const papers = [];

function addPaper(o) {
  const id = next('examPaper');
  const tcId = next('textContent');
  let itemOrder = 1;

  // 按固定顺序组装大题，空组自动剔除
  const TYPE_LABEL = { 1: '单项选择题', 2: '多项选择题', 3: '判断题', 4: '填空题', 5: '简答题' };
  const groups = [];
  for (const t of [1, 3, 2, 4, 5]) {
    const qs = o.qids
      .map((id2) => questions.find((x) => x.id === id2))
      .filter((x) => x && x.type === t);
    if (!qs.length) continue;
    groups.push({
      name: `${'一二三四五'[groups.length]}、${TYPE_LABEL[t]}`, // 分值写在题干里即可
      qids: qs.map((x) => x.id),
    });
  }

  const frame = groups.map((g) => ({
    name: g.name,
    questionItems: g.qids.map((qid) => ({ id: qid, itemOrder: itemOrder++ })),
  }));
  out.textContent.push(`(${tcId}, ${jq(frame)}, ${q(TS)})`);

  const total = o.qids.reduce((s, id2) => s + sc(questions.find((x) => x.id === id2).points), 0);
  out.examPaper.push(
    `(${id}, ${q(o.name)}, ${sid(o.subject, o.level)}, ${o.paperType}, ${o.level}, ` +
      `${total}, ${o.qids.length}, ${o.suggestTime}, ` +
      `${o.limit ? q(o.limit[0]) : 'NULL'}, ${o.limit ? q(o.limit[1]) : 'NULL'}, ` +
      `${tcId}, 2, ${q(TS)}, 0, NULL)`
  );
  const rec = { id, ...o, total, questionIds: o.qids, frame };
  papers.push(rec);
  return rec;
}

const l1m = byKey(1, '数学'), l1c = byKey(1, '语文'), l1e = byKey(1, '英语');
const l2m = byKey(2, '数学'), l2c = byKey(2, '语文'), l2e = byKey(2, '英语');
const l3m = byKey(3, '数学'), l3c = byKey(3, '语文'), l3e = byKey(3, '英语');

const paperL1M = addPaper({ name: '一年级数学 · 期末综合卷（固定试卷）', level: 1, subject: '数学',
  paperType: 1, suggestTime: 60, qids: l1m.map((x) => x.id) });
const paperL1C = addPaper({ name: '一年级语文 · 期末综合卷（时段试卷）', level: 1, subject: '语文',
  paperType: 4, suggestTime: 90, limit: ['2026-09-01 00:00:00', '2027-06-30 23:59:59'],
  qids: l1c.map((x) => x.id) });
const paperL1E = addPaper({ name: '一年级英语 · 期末测评（任务试卷）', level: 1, subject: '英语',
  paperType: 6, suggestTime: 45, qids: l1e.map((x) => x.id) });
const paperL2M = addPaper({ name: '二年级数学 · 单元测试（固定试卷）', level: 2, subject: '数学',
  paperType: 1, suggestTime: 50, qids: l2m.map((x) => x.id) });
const paperL2C = addPaper({ name: '二年级语文 · 期中测评（时段试卷）', level: 2, subject: '语文',
  paperType: 4, suggestTime: 90, limit: ['2026-10-01 00:00:00', '2027-01-31 23:59:59'],
  qids: l2c.map((x) => x.id) });
const paperL2E = addPaper({ name: '二年级英语 · 单元测试（固定试卷）', level: 2, subject: '英语',
  paperType: 1, suggestTime: 40, qids: l2e.map((x) => x.id) });
const paperL3M = addPaper({ name: '三年级数学 · 综合测评（固定试卷）', level: 3, subject: '数学',
  paperType: 1, suggestTime: 60, qids: l3m.map((x) => x.id) });
const paperL3C = addPaper({ name: '三年级语文 · 期末测评（时段试卷）', level: 3, subject: '语文',
  paperType: 4, suggestTime: 100, limit: ['2026-11-01 00:00:00', '2027-03-31 23:59:59'],
  qids: l3c.map((x) => x.id) });
const paperL3E = addPaper({ name: '三年级英语 · 综合测评（固定试卷）', level: 3, subject: '英语',
  paperType: 1, suggestTime: 60, qids: l3e.map((x) => x.id) });

// ---------------------------------------------------------------------------
// 4. 用户（8 名学生 + 1 名管理员；密码密文复用内置账号，即均为 123456）
// ---------------------------------------------------------------------------
const STU_PWD = 'RA6atJcbedAQUA/3jTcC85RuVuedZEgkeWUCiagtwhz6SjEKerC4IvFQe1OGSvbk+tPZGfkInRrmipPgHU6tzcpaQfdJkV9cXSGoxyldrWSFxblfpGGDxVisQrtrH7N1AEyi6u3h4iYrwkf4sPV8xoU8ZpOhlKmLEjDEq/an6rQ=';
const ADMIN_PWD = 'D1AGFL+Gx37t0NPG4d6biYP5Z31cNbwhK5w1lUeiHB2zagqbk8efYfSjYoh1Z/j1dkiRjHU+b0EpwzCh8IGsksJjzD65ci5LsnodQVf4Uj6D3pwoscXGqmkjjpzvSJbx42swwNTA+QoDU8YLo7JhtbUK2X0qCjFGpd+8eJ5BGvk=';

const users = [
  { userName: 'student01', realName: '张小明', sex: 1, level: 1, age: 7 },
  { userName: 'student02', realName: '李欣怡', sex: 2, level: 1, age: 7 },
  { userName: 'student03', realName: '王子涵', sex: 1, level: 1, age: 6 },
  { userName: 'student04', realName: '陈思远', sex: 1, level: 2, age: 8 },
  { userName: 'student05', realName: '刘佳琪', sex: 2, level: 2, age: 8 },
  { userName: 'student06', realName: '赵梓萱', sex: 2, level: 2, age: 9 },
  { userName: 'student07', realName: '孙浩然', sex: 1, level: 3, age: 9 },
  { userName: 'student08', realName: '周梦洁', sex: 2, level: 3, age: 10 },
];
function uuid(seed) {
  const hex = (n, off) =>
    Array.from({ length: n }, (_, i) => '0123456789abcdef'[(seed * 7 + off + i * 13) % 16]).join('');
  return `${hex(8, 1)}-${hex(4, 2)}-4${hex(3, 3)}-a${hex(3, 4)}-${hex(12, 5)}`;
}
users.forEach((u, i) => {
  const id = next('user');
  Object.assign(u, { id, uuid: uuid(i + 11) });
  out.user.push(
    `(${id}, ${q(u.uuid)}, ${q(u.userName)}, ${q(STU_PWD)}, ${q(u.realName)}, ${u.age}, ` +
      `${u.sex}, '${2019 + (u.level - 1)}-06-01 00:00:00', ${u.level}, ` +
      `'1380000${String(1000 + i).slice(-4)}', 1, 1, NULL, ${q(TS)}, ${q(TS)}, ${q(TS)}, 0, NULL)`
  );
});
const admin2 = { id: next('user'), userName: 'teacher', realName: '王老师' };
admin2.uuid = uuid(99);
out.user.push(
  `(${admin2.id}, ${q(admin2.uuid)}, ${q(admin2.userName)}, ${q(ADMIN_PWD)}, ${q(admin2.realName)}, 32, ` +
    `1, '1993-03-15 00:00:00', 13, '13900001111', 3, 1, NULL, ${q(TS)}, ${q(TS)}, ${q(TS)}, 0, NULL)`
);

// ---------------------------------------------------------------------------
// 5. 答卷
// ---------------------------------------------------------------------------
/**
 * @param {object} paper
 * @param {object} user
 * @param {object} o.correctRate 正确率 0~1
 * @param {number} o.doTime 用时（秒）
 * @param {1|2} o.status 1 待批改 / 2 已完成
 */
function addAnswer(paper, user, { correctRate = 0.8, doTime = 1200, status = 2 } = {}) {
  const ansId = next('examPaperAnswer');
  const details = [];
  let itemOrder = 1;
  let systemScore = 0;
  let correctCount = 0;
  let pendingJudge = false;

  for (const g of paper.frame) {
    for (const it of g.questionItems) {
      const qq = questions.find((x) => x.id === it.id);
      const dId = next('questionCustomerAnswer');
      let answer = null;
      let textContentId = null;
      let customerScore = 0;
      let doRight = 0;
      const isRight = chance(correctRate);

      if (qq.type === 1 || qq.type === 3) {
        const right = qq.correct;
        if (isRight) {
          answer = right; customerScore = sc(qq.points); doRight = 1; correctCount++;
        } else {
          const prefixes = (qq.type === 3 ? TF : qq.items).map((o) => o[0]);
          answer = prefixes.find((x) => x !== right) || right;
        }
      } else if (qq.type === 2) {
        const right = qq.correct;
        if (isRight) {
          answer = right; customerScore = sc(qq.points); doRight = 1; correctCount++;
        } else {
          answer = right.split(',')[0]; // 少选
        }
      } else if (qq.type === 4) {
        // 填空：作答存 t_text_content（JSON 数组）
        const tcId = next('textContent');
        const filled = qq.gapAnswers.map((a) => (chance(correctRate) ? a : '错误答案'));
        out.textContent.push(`(${tcId}, ${jq(filled)}, ${q(TS)})`);
        textContentId = tcId;
        if (status === 1) {
          pendingJudge = true; // 未批改：do_right = NULL, customer_score = 0
        } else {
          let s = 0;
          filled.forEach((f, i) => { if (f === qq.gapAnswers[i]) s += sc(qq.gapScores[i]); });
          customerScore = s;
          if (s === sc(qq.points)) correctCount++;
          doRight = s === sc(qq.points) ? 1 : 0;
        }
      } else {
        // 简答：作答存 t_text_content（纯文本）
        const tcId = next('textContent');
        const text = '我的作答：' + qq.correct.replace(/^参考答案：/, '').slice(0, 40);
        out.textContent.push(`(${tcId}, ${q(text)}, ${q(TS)})`);
        textContentId = tcId;
        if (status === 1) {
          pendingJudge = true;
        } else {
          customerScore = sc(qq.points) * (chance(correctRate) ? 1 : 0.5);
          doRight = customerScore === sc(qq.points) ? 1 : 0;
          if (doRight) correctCount++;
        }
      }

      systemScore += customerScore;
      // 未批改的主观题：do_right 必须为 NULL（ExamPaperAnswerController.edit 依赖此判断）
      const doRightDb =
        status === 1 && (qq.type === 4 || qq.type === 5) ? 'NULL' : String(doRight);

      details.push(
        `(${dId}, ${qq.id}, ${paper.id}, ${ansId}, ${qq.type}, ${sid(qq.subject, qq.level)}, ` +
          `${customerScore}, ${sc(qq.points)}, ${qq.tcId}, ` +
          `${answer === null ? 'NULL' : q(answer)}, ${textContentId === null ? 'NULL' : textContentId}, ` +
          `${doRightDb}, ${user.id}, ${q(TS)}, ${itemOrder++})`
      );
    }
  }

  // 含主观题的答卷，status=1 表示待批改；否则一律完成
  const finalStatus = status === 1 && pendingJudge ? 1 : 2;

  out.examPaperAnswer.push(
    `(${ansId}, ${paper.id}, ${q(paper.name)}, ${paper.paperType}, ${sid(paper.subject, paper.level)}, ` +
      `${systemScore}, ${systemScore}, ${paper.total}, ${correctCount}, ${paper.questionIds.length}, ` +
      `${doTime}, ${finalStatus}, ${user.id}, ${q(TS)}, NULL)`
  );
  out.questionCustomerAnswer.push(...details);
  return { ansId, examPaperId: paper.id, status: finalStatus, user };
}

const u = (n) => users.find((x) => x.userName === n);

// 每门课都安排若干份答卷，覆盖“已完成”和“待批改”两种状态
addAnswer(paperL1M, u('student01'), { correctRate: 0.9, doTime: 900, status: 2 });
addAnswer(paperL1M, u('student02'), { correctRate: 0.7, doTime: 1300, status: 1 }); // 待批改
addAnswer(paperL1M, u('student03'), { correctRate: 0.5, doTime: 1800, status: 2 });

addAnswer(paperL2M, u('student04'), { correctRate: 0.85, doTime: 1100, status: 2 });
addAnswer(paperL2M, u('student05'), { correctRate: 0.6, doTime: 1500, status: 1 }); // 待批改

addAnswer(paperL3M, u('student07'), { correctRate: 0.75, doTime: 2000, status: 2 });
addAnswer(paperL3M, u('student08'), { correctRate: 0.9, doTime: 1600, status: 2 });

addAnswer(paperL1C, u('student01'), { correctRate: 0.8, doTime: 2400, status: 2 });
addAnswer(paperL1C, u('student03'), { correctRate: 0.65, doTime: 2700, status: 1 }); // 待批改

addAnswer(paperL2C, u('student06'), { correctRate: 0.8, doTime: 2600, status: 2 });
addAnswer(paperL3C, u('student07'), { correctRate: 0.7, doTime: 3000, status: 2 });

addAnswer(paperL2E, u('student04'), { correctRate: 0.9, doTime: 800, status: 2 });
addAnswer(paperL3E, u('student08'), { correctRate: 0.8, doTime: 1400, status: 2 });

// 任务试卷（一年级英语）：2 名学生作答 -> 同时产生任务答卷
const taskResults = [];
for (const [name, rate] of [['student01', 0.9], ['student02', 0.75]]) {
  taskResults.push(addAnswer(paperL1E, u(name), { correctRate: rate, doTime: 700, status: 2 }));
}

// ---------------------------------------------------------------------------
// 6. 任务
// ---------------------------------------------------------------------------
const taskId = next('taskExam');
const taskTcId = next('textContent');
out.textContent.push(
  `(${taskTcId}, ${jq([{ examPaperId: paperL1E.id, examPaperName: paperL1E.name, itemOrder: null }])}, ${q(TS)})`
);
out.taskExam.push(
  `(${taskId}, ${q('一年级英语期末测评任务')}, 1, ${taskTcId}, 2, ${q('admin')}, ${q(TS)}, 0)`
);

for (const tr of taskResults) {
  const id = next('taskCustomerAnswer');
  const tcId = next('textContent');
  out.textContent.push(
    `(${tcId}, ${jq([{ examPaperId: paperL1E.id, examPaperAnswerId: tr.ansId, status: tr.status }])}, ${q(TS)})`
  );
  out.taskCustomerAnswer.push(`(${id}, ${taskId}, ${tcId}, ${tr.user.id}, ${q(TS)})`);
}

// ---------------------------------------------------------------------------
// 7. 消息
// ---------------------------------------------------------------------------
const messages = [
  { title: '关于期末考试安排的通知',
    content: '各位同学：期末考试定于下月第一周进行，请合理安排复习时间，按时参加考试。',
    receivers: users.filter((x) => x.level === 1), readBy: ['student01'] },
  { title: '新题型上线：多项选择题',
    content: '题库已新增多项选择题型，请注意多选题需全部选对才得分，少选、错选均不得分。',
    receivers: users, readBy: ['student01', 'student04', 'student07'] },
  { title: '关于参加英语周测的提醒',
    content: '一年级英语期末测评任务已发布，请在“任务中心”完成，每位同学只能作答一次。',
    receivers: users.filter((x) => x.level === 1), readBy: [] },
  { title: '错题本使用小技巧',
    content: '答错的题目会自动进入错题本，建议每周整理一次，重点复习其中的高频错题。',
    receivers: users.filter((x) => x.level >= 2), readBy: ['student05'] },
];
for (const m of messages) {
  const id = next('message');
  out.message.push(
    `(${id}, ${q(m.title)}, ${q(m.content)}, ${admin2.id}, ${q('admin')}, ${q('管理员')}, ` +
      `${m.readBy.length}, ${m.receivers.length}, ${q(TS)})`
  );
  for (const r of m.receivers) {
    const muId = next('messageUser');
    const readed = m.readBy.includes(r.userName);
    out.messageUser.push(
      `(${muId}, ${id}, ${r.id}, ${q(r.userName)}, ${q(r.realName)}, ${readed ? 1 : 0}, ` +
        `${readed ? q(TS) : 'NULL'}, ${q(TS)})`
    );
  }
}

// ---------------------------------------------------------------------------
// 8. 用户行为日志（近 14 天，供后台“用户活跃度”折线使用）
// ---------------------------------------------------------------------------
const logTexts = [
  '登录了学之思开源考试系统',
  '开始答题', '提交试卷', '查看考试记录', '查看错题本', '修改了个人资料',
];
const logUsers = [...users, { id: 1, userName: 'student', realName: '学生' }];
for (let d = 0; d < 14; d++) {
  const day = new Date(Date.UTC(2026, 10, 13 + d));
  const ds = day.toISOString().slice(0, 10);
  const count = 2 + ((d * 3) % 4);
  for (let i = 0; i < count; i++) {
    const lu = logUsers[(d * 5 + i * 3) % logUsers.length];
    const id = next('userEventLog');
    const hh = String(8 + ((i * 2 + d) % 12)).padStart(2, '0');
    const mm = String((i * 17 + d * 7) % 60).padStart(2, '0');
    out.userEventLog.push(
      `(${id}, ${lu.id}, ${q(lu.userName)}, ${q(lu.realName)}, ` +
        `${q(`${lu.userName} ${logTexts[(d + i) % logTexts.length]}`)}, '${ds} ${hh}:${mm}:00')`
    );
  }
}

// ---------------------------------------------------------------------------
// 9. 拼装 SQL
// ---------------------------------------------------------------------------
const chunks = [];
chunks.push(`-- ============================================================================
-- 学之思（xzs）MySQL 扩展演示数据 —— 由 sql/seed-extra-demo.mjs 自动生成，请勿手工修改
--
-- 数据规模：
--   学科 ${subjects.length} 门（一/二/三年级 × 语文/数学/英语）
--   题目 ${questions.length} 道（单选/多选/判断/填空/简答）
--   试卷 ${papers.length} 张（固定 ${papers.filter((x) => x.paperType === 1).length} / 时段 ${papers.filter((x) => x.paperType === 4).length} / 任务 ${papers.filter((x) => x.paperType === 6).length}）
--   用户 ${users.length} 名学生 + 1 名管理员（密码统一 123456）
--   答卷 ${out.examPaperAnswer.length} 份 / 逐题作答 ${out.questionCustomerAnswer.length} 条
--   任务 1 个 / 消息 ${messages.length} 条 / 行为日志 ${out.userEventLog.length} 条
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
`);

function insert(table, cols, rows) {
  const list = rows.filter((r) => r && r.length);
  if (!list.length) return;
  for (let i = 0; i < list.length; i += 200) {
    chunks.push(
      `INSERT INTO \`${table}\` (${cols.join(', ')}) VALUES\n` +
        list.slice(i, i + 200).map((r) => `  ${r}`).join(',\n') +
        ';\n'
    );
  }
}

// 学科特殊处理：先按 (name, level) 查已有记录，有就复用其 id，没有才插入。
// 这样脚本既能灌进全新的空库（9 门全部新建），也能灌进已经跑过 demo-data.mjs 的库
// （一年级 3 门复用旧 id，只补二/三年级），不会产生重复学科。
chunks.push(`-- ---------------------------------------------------------------------------
-- 学科：幂等处理。(name, level) 已存在则复用，否则新建。
-- 后续所有题目/试卷/答卷都通过 @sid_<年级>_<科目> 变量引用学科 id。
-- ---------------------------------------------------------------------------
${subjects.map((s, i) => `
SET @${s.variable.slice(1)} = (SELECT id FROM t_subject WHERE name=${q(s.name)} AND level=${s.level} LIMIT 1);
INSERT INTO \`t_subject\` (id, name, level, level_name, item_order, deleted)
SELECT ${SEQ.subject + i}, ${q(s.name)}, ${s.level}, ${q(s.levelName)}, ${s.itemOrder}, 0
 WHERE @${s.variable.slice(1)} IS NULL;
SET @${s.variable.slice(1)} = IFNULL(@${s.variable.slice(1)}, (SELECT id FROM t_subject WHERE name=${q(s.name)} AND level=${s.level} LIMIT 1));`).join('\n')}
`);

// 学科表主键游标要跳过已分配的号段
SEQ.subject += subjects.length;
insert('t_text_content', ['id', 'content', 'create_time'], out.textContent);
insert('t_question', ['id', 'question_type', 'subject_id', 'score', 'grade_level', 'difficult',
  'correct', 'info_text_content_id', 'create_user', 'status', 'create_time', 'deleted'], out.question);
insert('t_exam_paper', ['id', 'name', 'subject_id', 'paper_type', 'grade_level', 'score',
  'question_count', 'suggest_time', 'limit_start_time', 'limit_end_time', 'frame_text_content_id',
  'create_user', 'create_time', 'deleted', 'task_exam_id'], out.examPaper);
insert('t_user', ['id', 'user_uuid', 'user_name', 'password', 'real_name', 'age', 'sex',
  'birth_day', 'user_level', 'phone', 'role', 'status', 'image_path', 'create_time',
  'modify_time', 'last_active_time', 'deleted', 'wx_open_id'], out.user);
insert('t_exam_paper_answer', ['id', 'exam_paper_id', 'paper_name', 'paper_type', 'subject_id',
  'system_score', 'user_score', 'paper_score', 'question_correct', 'question_count', 'do_time',
  'status', 'create_user', 'create_time', 'task_exam_id'], out.examPaperAnswer);
insert('t_exam_paper_question_customer_answer', ['id', 'question_id', 'exam_paper_id',
  'exam_paper_answer_id', 'question_type', 'subject_id', 'customer_score', 'question_score',
  'question_text_content_id', 'answer', 'text_content_id', 'do_right', 'create_user',
  'create_time', 'item_order'], out.questionCustomerAnswer);
insert('t_task_exam', ['id', 'title', 'grade_level', 'frame_text_content_id', 'create_user',
  'create_user_name', 'create_time', 'deleted'], out.taskExam);
insert('t_task_exam_customer_answer', ['id', 'task_exam_id', 'text_content_id', 'create_user',
  'create_time'], out.taskCustomerAnswer);
insert('t_message', ['id', 'title', 'content', 'send_user_id', 'send_user_name',
  'send_real_name', 'read_count', 'receive_user_count', 'create_time'], out.message);
insert('t_message_user', ['id', 'message_id', 'receive_user_id', 'receive_user_name',
  'receive_real_name', 'readed', 'read_time', 'create_time'], out.messageUser);
insert('t_user_event_log', ['id', 'user_id', 'user_name', 'real_name', 'content', 'create_time'],
  out.userEventLog);

chunks.push(`-- 把任务试卷挂到任务上（等价于后台“任务创编”里选择试卷）
UPDATE \`t_exam_paper\` SET \`task_exam_id\` = ${taskId} WHERE \`id\` = ${paperL1E.id};
`);

chunks.push(`
-- 校正 AUTO_INCREMENT，避免后续新增数据主键冲突
ALTER TABLE \`t_subject\` AUTO_INCREMENT = ${SEQ.subject};
ALTER TABLE \`t_text_content\` AUTO_INCREMENT = ${SEQ.textContent};
ALTER TABLE \`t_question\` AUTO_INCREMENT = ${SEQ.question};
ALTER TABLE \`t_exam_paper\` AUTO_INCREMENT = ${SEQ.examPaper};
ALTER TABLE \`t_exam_paper_answer\` AUTO_INCREMENT = ${SEQ.examPaperAnswer};
ALTER TABLE \`t_exam_paper_question_customer_answer\` AUTO_INCREMENT = ${SEQ.questionCustomerAnswer};
ALTER TABLE \`t_task_exam\` AUTO_INCREMENT = ${SEQ.taskExam};
ALTER TABLE \`t_task_exam_customer_answer\` AUTO_INCREMENT = ${SEQ.taskCustomerAnswer};
ALTER TABLE \`t_message\` AUTO_INCREMENT = ${SEQ.message};
ALTER TABLE \`t_message_user\` AUTO_INCREMENT = ${SEQ.messageUser};
ALTER TABLE \`t_user\` AUTO_INCREMENT = ${SEQ.user};
ALTER TABLE \`t_user_event_log\` AUTO_INCREMENT = ${SEQ.userEventLog};

SET FOREIGN_KEY_CHECKS = 1;
-- 完成。
`);

const sql = chunks.join('\n');

// 同步生成清理脚本：删除本脚本写入的全部数据（100+ 主键段），
// 保留建库脚本自带的 admin/student 以及 demo-data.mjs 造的数据。
const cleanupSql = `-- ============================================================================
-- 学之思（xzs）扩展演示数据 · 清理脚本
-- 由 sql/seed-extra-demo.mjs 自动生成，请勿手工修改
--
-- 作用：删除 seed-extra-mysql.sql 写入的所有数据（主键 >= 100 段），
--       保留 sql/xzs-mysql.sql 自带的 admin(2)/student(1) 与 demo-data.mjs 的数据。
-- 用法： mysql -uroot -p --default-character-set=utf8mb4 xzs < seed-extra-cleanup.sql
--       然后重新执行 seed-extra-mysql.sql 即可重置为干净的演示数据。
-- ============================================================================
SET NAMES utf8mb4;

DELETE FROM \`t_user_event_log\` WHERE \`id\` >= 100;
DELETE FROM \`t_message_user\` WHERE \`id\` >= 100;
DELETE FROM \`t_message\` WHERE \`id\` >= 100;
DELETE FROM \`t_task_exam_customer_answer\` WHERE \`id\` >= 100;
DELETE FROM \`t_exam_paper_question_customer_answer\` WHERE \`id\` >= 100;
DELETE FROM \`t_exam_paper_answer\` WHERE \`id\` >= 100;
DELETE FROM \`t_task_exam\` WHERE \`id\` >= 100;
DELETE FROM \`t_exam_paper\` WHERE \`id\` >= 100;
DELETE FROM \`t_question\` WHERE \`id\` >= 100;
DELETE FROM \`t_subject\` WHERE \`id\` >= 100;
DELETE FROM \`t_text_content\` WHERE \`id\` >= 100;
DELETE FROM \`t_user\` WHERE \`id\` >= 100;

-- 重置自增，避免下次导入主键继续膨胀
ALTER TABLE \`t_subject\` AUTO_INCREMENT = 100;
ALTER TABLE \`t_text_content\` AUTO_INCREMENT = 100;
ALTER TABLE \`t_question\` AUTO_INCREMENT = 100;
ALTER TABLE \`t_exam_paper\` AUTO_INCREMENT = 100;
ALTER TABLE \`t_exam_paper_answer\` AUTO_INCREMENT = 100;
ALTER TABLE \`t_exam_paper_question_customer_answer\` AUTO_INCREMENT = 100;
ALTER TABLE \`t_task_exam\` AUTO_INCREMENT = 100;
ALTER TABLE \`t_task_exam_customer_answer\` AUTO_INCREMENT = 100;
ALTER TABLE \`t_message\` AUTO_INCREMENT = 100;
ALTER TABLE \`t_message_user\` AUTO_INCREMENT = 100;
ALTER TABLE \`t_user\` AUTO_INCREMENT = 100;
ALTER TABLE \`t_user_event_log\` AUTO_INCREMENT = 100;
`;

const args = process.argv.slice(2);
if (args.includes('--stdout')) {
  process.stdout.write(sql);
} else {
  const i = args.indexOf('--out');
  const file = i >= 0 ? resolve(args[i + 1]) : resolve(__dirname, 'seed-extra-mysql.sql');
  writeFileSync(file, sql, 'utf8');

  // 清理脚本与数据脚本放在同一目录
  const cleanupFile = resolve(dirname(file), 'seed-extra-cleanup.sql');
  writeFileSync(cleanupFile, cleanupSql, 'utf8');

  console.log(`✓ 已生成 ${file}  (${(Buffer.byteLength(sql, 'utf8') / 1024).toFixed(1)} KB)`);
  console.log(`✓ 已生成 ${cleanupFile}`);
  console.log(
    `  学科 ${subjects.length} / 题目 ${questions.length} / 试卷 ${papers.length} / ` +
      `用户 ${users.length + 1} / 答卷 ${out.examPaperAnswer.length} / ` +
      `逐题作答 ${out.questionCustomerAnswer.length} / 消息 ${messages.length} / 日志 ${out.userEventLog.length}`
  );
}

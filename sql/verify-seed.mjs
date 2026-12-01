/**
 * 学之思（xzs）演示数据一致性校验
 *
 * 用法：
 *   1) 先把各表导出为 TSV（见 sql/README-mysql.md 或下列命令）：
 *        mysql -uroot -p --default-character-set=utf8mb4 -D xzs -N -B \
 *          -e "SELECT * FROM t_question" > _dump/t_question.tsv
 *   2) node sql/verify-seed.mjs [dump目录]      默认 ./_dump
 *
 * 校验思路：模拟后端 service 层的读取路径（JsonUtil 反序列化 + 各字段语义），
 * 逐条验证 JSON 结构、外键引用、分值、题序等是否自洽。只读文件，不连数据库。
 */
import { readFileSync, readdirSync, existsSync } from 'node:fs';
import { resolve, dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const DUMP = resolve(process.argv[2] || join(__dirname, '..', '_dump'));

// ---------------------------------------------------------------------------
// 读取 TSV
// ---------------------------------------------------------------------------
if (!existsSync(DUMP)) {
  console.error(`✗ 找不到导出目录：${DUMP}`);
  console.error('  请先按文件头注释里的命令把各表导出成 TSV。');
  process.exit(1);
}
const cache = new Map();
function rows(table) {
  if (cache.has(table)) return cache.get(table);
  const f = join(DUMP, `${table}.tsv`);
  if (!existsSync(f)) throw new Error(`缺少导出文件：${f}`);
  const text = readFileSync(f, 'utf8');
  const list = text
    .split(/\r?\n/)
    .filter((l) => l.length > 0)
    .map((l) => l.split('\t').map((c) => (c === 'NULL' ? null : c)));
  cache.set(table, list);
  return list;
}
const col = (table, idx) => rows(table).map((r) => r[idx]);
const num = (v) => (v === null ? NaN : +v);
const setOf = (table, idx = 0) => new Set(rows(table).map((r) => +r[idx]));

let pass = 0;
const fails = [];
function check(name, cond, detail = '') {
  if (cond) pass++;
  else fails.push(detail ? `${name} :: ${detail}` : name);
}

// ---------------------------------------------------------------------------
// 主键集合
// ---------------------------------------------------------------------------
const textIds = setOf('t_text_content');
const subjectIds = setOf('t_subject');
const questionIds = setOf('t_question');
const paperIds = setOf('t_exam_paper');
const answerIds = setOf('t_exam_paper_answer');
const userIds = setOf('t_user');
const taskIds = setOf('t_task_exam');
const msgIds = setOf('t_message');

// 列索引常量（按建表顺序）
const Q = { id: 0, type: 1, subjectId: 2, score: 3, level: 4, difficult: 5, correct: 6, tcId: 7 };
const P = { id: 0, name: 1, subjectId: 2, paperType: 3, level: 4, score: 5, qCount: 6,
  limitStart: 8, limitEnd: 9, tcId: 10, taskExamId: 14 };
const A = { id: 0, paperId: 1, paperType: 3, subjectId: 4, systemScore: 5, userScore: 6,
  paperScore: 7, qCorrect: 8, qCount: 9, doTime: 10, status: 11, userId: 12 };
const D = { id: 0, qid: 1, paperId: 2, answerId: 3, qtype: 4, subjectId: 5,
  customerScore: 6, qScore: 7, qTcId: 8, answer: 9, textContentId: 10, doRight: 11, userId: 12, itemOrder: 14 };

const tc = new Map();
for (const r of rows('t_text_content')) tc.set(+r[0], r[1]);

// ---------------------------------------------------------------------------
// 1. 外键与字段域
// ---------------------------------------------------------------------------
for (const r of rows('t_question')) {
  const id = +r[Q.id];
  check(`题目 ${id} 学科存在`, subjectIds.has(+r[Q.subjectId]));
  check(`题目 ${id} 题干内容存在`, textIds.has(+r[Q.tcId]));
  check(`题目 ${id} 分值 > 0`, +r[Q.score] > 0, `score=${r[Q.score]}`);
  check(`题目 ${id} 年级 1~12`, +r[Q.level] >= 1 && +r[Q.level] <= 12, `level=${r[Q.level]}`);
  check(`题目 ${id} 题型 1~5`, +r[Q.type] >= 1 && +r[Q.type] <= 5, `type=${r[Q.type]}`);
  check(`题目 ${id} 难度 1~5`, +r[Q.difficult] >= 1 && +r[Q.difficult] <= 5, `difficult=${r[Q.difficult]}`);
}

for (const r of rows('t_exam_paper')) {
  const id = +r[P.id];
  check(`试卷 ${id} 学科存在`, subjectIds.has(+r[P.subjectId]));
  check(`试卷 ${id} 框架内容存在`, textIds.has(+r[P.tcId]));
  check(`试卷 ${id} 总分 > 0`, +r[P.score] > 0, `score=${r[P.score]}`);
  check(`试卷 ${id} 题数 > 0`, +r[P.qCount] > 0, `count=${r[P.qCount]}`);
  check(`试卷 ${id} 类型合法`, [1, 4, 6].includes(+r[P.paperType]), `type=${r[P.paperType]}`);
  if (r[P.taskExamId] !== null) check(`试卷 ${id} 的任务存在`, taskIds.has(+r[P.taskExamId]));
}

for (const r of rows('t_exam_paper_answer')) {
  const id = +r[A.id];
  check(`答卷 ${id} 试卷存在`, paperIds.has(+r[A.paperId]));
  check(`答卷 ${id} 用户存在`, userIds.has(+r[A.userId]));
  check(`答卷 ${id} 状态 1/2`, [1, 2].includes(+r[A.status]), `status=${r[A.status]}`);
  check(`答卷 ${id} 得分不超总分`, +r[A.systemScore] <= +r[A.paperScore],
    `system=${r[A.systemScore]} total=${r[A.paperScore]}`);
  check(`答卷 ${id} 得分非负`, +r[A.systemScore] >= 0, `system=${r[A.systemScore]}`);
  check(`答卷 ${id} 用时非负`, +r[A.doTime] >= 0, `doTime=${r[A.doTime]}`);
}

for (const r of rows('t_exam_paper_question_customer_answer')) {
  const id = +r[D.id];
  check(`作答 ${id} 题目存在`, questionIds.has(+r[D.qid]));
  check(`作答 ${id} 试卷存在`, paperIds.has(+r[D.paperId]));
  check(`作答 ${id} 答卷存在`, answerIds.has(+r[D.answerId]));
  check(`作答 ${id} 题干内容存在`, textIds.has(+r[D.qTcId]));
  if (r[D.textContentId] !== null)
    check(`作答 ${id} 作答内容存在`, textIds.has(+r[D.textContentId]));
  if (r[D.doRight] !== null)
    check(`作答 ${id} do_right 为 0/1`, ['0', '1'].includes(r[D.doRight]), `do_right=${r[D.doRight]}`);
  check(`作答 ${id} 得分不超分值`, +r[D.customerScore] <= +r[D.qScore],
    `customer=${r[D.customerScore]} q=${r[D.qScore]}`);
}

for (const r of rows('t_task_exam')) {
  check(`任务 ${r[0]} 框架内容存在`, textIds.has(+r[3]));
}
for (const r of rows('t_task_exam_customer_answer')) {
  check(`任务答卷 ${r[0]} 任务存在`, taskIds.has(+r[1]));
  check(`任务答卷 ${r[0]} 内容存在`, textIds.has(+r[2]));
  check(`任务答卷 ${r[0]} 用户存在`, userIds.has(+r[3]));
}
for (const r of rows('t_message_user')) {
  check(`消息接收 ${r[0]} 消息存在`, msgIds.has(+r[1]));
  check(`消息接收 ${r[0]} 用户存在`, userIds.has(+r[2]));
  check(`消息接收 ${r[0]} readed 为 0/1`, ['0', '1'].includes(r[5]), `readed=${r[5]}`);
}

// 任务试卷必须回填 task_exam_id
for (const r of rows('t_exam_paper')) {
  if (+r[P.paperType] !== 6) continue;
  check(`任务试卷 ${r[P.id]} 已挂到任务`,
    r[P.taskExamId] !== null && taskIds.has(+r[P.taskExamId]), `task_exam_id=${r[P.taskExamId]}`);
}

// ---------------------------------------------------------------------------
// 2. JSON 结构（等价于 JsonUtil.toJsonObject / toJsonListObject）
// ---------------------------------------------------------------------------
// 题目信息
for (const r of rows('t_question')) {
  const qid = +r[Q.id];
  const type = +r[Q.type];
  const correct = r[Q.correct] || '';
  let o;
  try { o = JSON.parse(tc.get(+r[Q.tcId])); }
  catch (e) { check(`题目 ${qid} JSON 可解析`, false, e.message); continue; }

  check(`题目 ${qid} 有 titleContent`, typeof o.titleContent === 'string' && o.titleContent.length > 0);
  check(`题目 ${qid} 有 analyze`, typeof o.analyze === 'string');
  check(`题目 ${qid} questionItemObjects 为数组`, Array.isArray(o.questionItemObjects));

  const prefixes = (o.questionItemObjects || []).map((x) => x.prefix);

  if (type === 1 || type === 3) {
    check(`题目 ${qid} 单选/判断有 correct`, !!correct, `correct="${correct}"`);
    check(`题目 ${qid} correct 命中选项`, prefixes.includes(correct),
      `correct=${correct} prefixes=${prefixes.join('/')}`);
    check(`题目 ${qid} 选项数 >= 2`, prefixes.length >= 2, `n=${prefixes.length}`);
  } else if (type === 2) {
    const parts = correct.split(',');
    check(`题目 ${qid} 多选 correct 为逗号串`, parts.length >= 2, `correct="${correct}"`);
    check(`题目 ${qid} 多选答案均命中选项`, parts.every((x) => prefixes.includes(x)),
      `correct="${correct}" prefixes=${prefixes.join('/')}`);
  } else if (type === 4) {
    check(`题目 ${qid} 填空无 t_question.correct`, correct === '', `correct="${correct}"`);
    const items = o.questionItemObjects || [];
    check(`题目 ${qid} 填空至少 1 空`, items.length >= 1, `n=${items.length}`);
    const sum = items.reduce((s, x) => s + (x.score || 0), 0);
    // 后端 validQuestionEditRequestVM 强制：各空分值之和 == 题目总分
    check(`题目 ${qid} 填空空分之和 == 总分`, sum === +r[Q.score],
      `sum=${sum} total=${r[Q.score]}`);
  } else if (type === 5) {
    check(`题目 ${qid} 简答有参考答案`, !!correct);
    check(`题目 ${qid} 简答无选项`, (o.questionItemObjects || []).length === 0);
  }
}

// 试卷框架
for (const r of rows('t_exam_paper')) {
  const pid = +r[P.id];
  let frame;
  try { frame = JSON.parse(tc.get(+r[P.tcId])); }
  catch (e) { check(`试卷 ${pid} 框架可解析`, false, e.message); continue; }

  check(`试卷 ${pid} 框架为数组`, Array.isArray(frame));
  check(`试卷 ${pid} 框架非空`, frame.length > 0);
  check(`试卷 ${pid} 每大题有 name`, frame.every((g) => typeof g.name === 'string' && g.name.length));
  check(`试卷 ${pid} 无空大题`, frame.every((g) => (g.questionItems || []).length > 0));

  const flat = frame.flatMap((g) => g.questionItems || []);
  check(`试卷 ${pid} 题数与框架一致`, flat.length === +r[P.qCount],
    `frame=${flat.length} db=${r[P.qCount]}`);
  check(`试卷 ${pid} 所有题目存在`, flat.every((x) => questionIds.has(x.id)));

  const orders = flat.map((x) => x.itemOrder).sort((a, b) => a - b);
  check(`试卷 ${pid} itemOrder 从 1 连续`, orders.every((v, i) => v === i + 1),
    `orders=${orders.join(',')}`);

  // 分值和 == 试卷总分
  const qscore = new Map(rows('t_question').map((x) => [+x[Q.id], +x[Q.score]]));
  const sum = flat.reduce((s, x) => s + (qscore.get(x.id) || 0), 0);
  check(`试卷 ${pid} 题目分值和 == 总分`, sum === +r[P.score], `sum=${sum} total=${r[P.score]}`);

  if (+r[P.paperType] === 4) {
    check(`时段试卷 ${pid} 有起止时间`,
      r[P.limitStart] !== null && r[P.limitEnd] !== null,
      `start=${r[P.limitStart]} end=${r[P.limitEnd]}`);
    check(`时段试卷 ${pid} 开始早于结束`,
      r[P.limitStart] && r[P.limitEnd] && new Date(r[P.limitStart]) < new Date(r[P.limitEnd]));
  }
}

// 任务框架 / 任务答卷内容
for (const r of rows('t_task_exam')) {
  let arr;
  try { arr = JSON.parse(tc.get(+r[3])); }
  catch (e) { check(`任务 ${r[0]} 框架可解析`, false, e.message); continue; }
  check(`任务 ${r[0]} 框架为数组`, Array.isArray(arr));
  check(`任务 ${r[0]} 引用试卷存在`, arr.every((x) => paperIds.has(x.examPaperId)));
  check(`任务 ${r[0]} 有试卷名`, arr.every((x) => typeof x.examPaperName === 'string'));
}
for (const r of rows('t_task_exam_customer_answer')) {
  let arr;
  try { arr = JSON.parse(tc.get(+r[2])); }
  catch (e) { check(`任务答卷 ${r[0]} 内容可解析`, false, e.message); continue; }
  check(`任务答卷 ${r[0]} 为数组`, Array.isArray(arr));
  check(`任务答卷 ${r[0]} 引用试卷存在`, arr.every((x) => paperIds.has(x.examPaperId)));
  check(`任务答卷 ${r[0]} 引用答卷存在`, arr.every((x) => answerIds.has(x.examPaperAnswerId)));
}

// 主观题作答内容：填空是 JSON 数组，简答是纯文本
for (const r of rows('t_exam_paper_question_customer_answer')) {
  if (r[D.textContentId] === null) continue;
  const raw = tc.get(+r[D.textContentId]);
  check(`作答 ${r[D.id]} 内容存在`, typeof raw === 'string');
  if (+r[D.qtype] === 4) {
    let arr;
    try { arr = JSON.parse(raw); } catch { check(`作答 ${r[D.id]} 填空内容为 JSON 数组`, false); continue; }
    check(`作答 ${r[D.id]} 填空内容为数组`, Array.isArray(arr));
  }
}

// 所有以 { 或 [ 开头的 t_text_content 都必须是合法 JSON
for (const [id, content] of tc) {
  if (typeof content !== 'string') continue;
  const t = content.trim();
  if (!t.startsWith('{') && !t.startsWith('[')) continue;
  try { JSON.parse(t); pass++; }
  catch (e) { check(`t_text_content ${id} 疑似 JSON 但解析失败`, false, e.message); }
}

// ---------------------------------------------------------------------------
// 3. 业务一致性
// ---------------------------------------------------------------------------
// 任务试卷每生只做一次
const seen = new Map();
for (const r of rows('t_exam_paper_answer')) {
  const ptype = +rows('t_exam_paper').find((x) => +x[P.id] === +r[A.paperId])[P.paperType];
  if (ptype !== 6) continue;
  const k = `${r[A.paperId]}#${r[A.userId]}`;
  seen.set(k, (seen.get(k) || 0) + 1);
}
check('任务试卷无同一学生重复作答', [...seen.values()].every((v) => v === 1),
  [...seen.entries()].filter(([, v]) => v > 1).map(([k]) => k).join(','));

// 待批改答卷必须含未批改主观题
const byAnswer = new Map();
for (const r of rows('t_exam_paper_question_customer_answer')) {
  const k = +r[D.answerId];
  if (!byAnswer.has(k)) byAnswer.set(k, []);
  byAnswer.get(k).push(r);
}
for (const r of rows('t_exam_paper_answer')) {
  const aid = +r[A.id];
  const status = +r[A.status];
  const details = byAnswer.get(aid) || [];
  const nullCount = details.filter((d) => d[D.doRight] === null).length;

  check(`答卷 ${aid} 有逐题作答明细`, details.length > 0, `n=${details.length}`);
  check(`答卷 ${aid} 明细题数 == question_count`, details.length === +r[A.qCount],
    `details=${details.length} db=${r[A.qCount]}`);

  if (status === 1) {
    check(`待批改答卷 ${aid} 含未批改题目`, nullCount > 0, `null=${nullCount}`);
  } else {
    check(`已完成答卷 ${aid} 无未批改题目`, nullCount === 0, `null=${nullCount}`);
  }

  // system_score 与明细 customer_score 之和的关系：
  //   后端 judge() 批改时把主观题分数累加进 user_score，system_score 保留交卷时的初判分，
  //   因此批改过的答卷会出现 sum(customer_score) == user_score > system_score。
  //   这里分别校验两种成立的情形。
  const sum = details.reduce((s, d) => s + (+d[D.customerScore] || 0), 0);
  const matchesSystem = sum === +r[A.systemScore];
  const matchesUser = sum === +r[A.userScore];
  check(`答卷 ${aid} 明细得分之和匹配 system_score 或 user_score`,
    matchesSystem || matchesUser,
    `sum=${sum} system=${r[A.systemScore]} user=${r[A.userScore]}`);
  check(`答卷 ${aid} user_score 不低于 system_score`, +r[A.userScore] >= +r[A.systemScore],
    `system=${r[A.systemScore]} user=${r[A.userScore]}`);
  check(`答卷 ${aid} user_score 不超总分`, +r[A.userScore] <= +r[A.paperScore],
    `user=${r[A.userScore]} total=${r[A.paperScore]}`);
}

// 用户名 / 学科唯一
const unames = rows('t_user').map((r) => r[2]);
check('用户名无重复', new Set(unames).size === unames.length,
  unames.filter((v, i) => unames.indexOf(v) !== i).join(','));
const skeys = rows('t_subject').map((r) => `${r[1]}#${r[2]}`);
check('学科(名称,年级)无重复', new Set(skeys).size === skeys.length,
  skeys.filter((v, i) => skeys.indexOf(v) !== i).join(','));

// 试卷内题目年级/学科一致
for (const r of rows('t_exam_paper')) {
  const pid = +r[P.id];
  let frame;
  try { frame = JSON.parse(tc.get(+r[P.tcId])); } catch { continue; }
  const ids = new Set(frame.flatMap((g) => g.questionItems.map((x) => x.id)));
  const qs = rows('t_question').filter((x) => ids.has(+x[Q.id]));
  const badLevel = qs.filter((x) => +x[Q.level] !== +r[P.level]).map((x) => `q${x[Q.id]}:${x[Q.level]}`);
  const badSubj = qs.filter((x) => +x[Q.subjectId] !== +r[P.subjectId]).map((x) => `q${x[Q.id]}:${x[Q.subjectId]}`);
  check(`试卷 ${pid} 内题目年级一致`, badLevel.length === 0, badLevel.join(','));
  check(`试卷 ${pid} 内题目学科一致`, badSubj.length === 0, badSubj.join(','));
}

// 消息的 receive_user_count / read_count 与实际接收记录一致
const muByMsg = new Map();
for (const r of rows('t_message_user')) {
  const k = +r[1];
  if (!muByMsg.has(k)) muByMsg.set(k, []);
  muByMsg.get(k).push(r);
}
for (const r of rows('t_message')) {
  const mid = +r[0];
  const recv = muByMsg.get(mid) || [];
  const readed = recv.filter((x) => x[5] === '1').length;
  check(`消息 ${mid} receive_user_count 正确`, recv.length === +r[7],
    `实际=${recv.length} 记录=${r[7]}`);
  check(`消息 ${mid} read_count 正确`, readed === +r[6], `实际已读=${readed} 记录=${r[6]}`);
}

// ---------------------------------------------------------------------------
// 4. 汇总
// ---------------------------------------------------------------------------
console.log('');
console.log(`通过 ${pass} 项检查，失败 ${fails.length} 项`);
if (fails.length) {
  console.log('\n失败明细：');
  for (const f of fails) console.log('  ✗ ' + f);
  process.exitCode = 1;
} else {
  console.log('✓ 数据结构与后端读取规则完全自洽');
}

const cnt = (t) => rows(t).length;
console.log('\n数据概览：');
console.log(`  学科        ${cnt('t_subject')}`);
console.log(`  题目        ${cnt('t_question')}`);
console.log(`  试卷        ${cnt('t_exam_paper')}`);
console.log(`  用户        ${cnt('t_user')}`);
console.log(`  答卷        ${cnt('t_exam_paper_answer')}`);
console.log(`  逐题作答    ${cnt('t_exam_paper_question_customer_answer')}`);
console.log(`  任务        ${cnt('t_task_exam')}`);
console.log(`  消息/接收   ${cnt('t_message')} / ${cnt('t_message_user')}`);
console.log(`  行为日志    ${cnt('t_user_event_log')}`);
console.log(`  富文本内容  ${cnt('t_text_content')}`);

/**
 * 学之思（xzs）MySQL 演示数据生成脚本
 * ---------------------------------------------------------------------------
 * 用法：先启动后端（http://localhost:8000），然后在项目根目录执行
 *     node sql/demo-data.mjs
 * 依赖：Node 18+（自带 fetch），无需 npm install
 *
 * 生成内容：
 *   3 个学科（语文/数学/英语，一年级）
 *   21 道题（单选、多选、判断、填空、简答）
 *   3 张 100 分试卷：数学=固定试卷、语文=时段试卷、英语=任务试卷
 *   1 个任务（把英语周测打包成任务）
 *   1 份学生答卷（数学 90 分，留 1 道填空题待批改，用来演示批改流程）
 *
 * 注意：脚本通过后端接口写入（和你在后台页面上一题一题录进去等价），
 *       所以数据结构一定正确；重复运行会生成重复数据，脚本已做重复检测。
 *       想彻底重来：先重新导入 sql/xzs-mysql.sql（会 DROP 重建表），再跑本脚本。
 */
const BASE = process.env.XZS_BASE || 'http://127.0.0.1:8000';
const ADMIN = { userName: 'admin', password: '123456' };
const STUDENT = { userName: 'student', password: '123456' };

let cookie = '';

async function post(path, body) {
  const res = await fetch(BASE + path, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', ...(cookie ? { Cookie: cookie } : {}) },
    body: JSON.stringify(body === undefined ? {} : body),
  });
  const sc = res.headers.getSetCookie ? res.headers.getSetCookie() : [res.headers.get('set-cookie')].filter(Boolean);
  for (const c of sc) {
    const m = String(c).match(/JSESSIONID=[^;]+/);
    if (m) cookie = m[0];
  }
  const text = await res.text();
  let json;
  try { json = JSON.parse(text); } catch { json = { raw: text }; }
  if (json && json.code !== undefined && json.code !== 1) {
    throw new Error(`${path} -> ${JSON.stringify(json).slice(0, 300)}`);
  }
  return json;
}

async function login(user) {
  cookie = '';
  const r = await post('/api/user/login', { ...user, remember: false });
  if (r.code !== 1) throw new Error(`登录失败：${user.userName}`);
}

const p = (t) => `<p>${t}</p>`;
const opts = (arr) => arr.map(([prefix, text]) => ({ prefix, content: p(text) }));
const TF = [['A', '是'], ['B', '否']];

// ---------------------------------------------------------------------------
const subjects = [
  { name: '语文', level: 1, levelName: '一年级' },
  { name: '数学', level: 1, levelName: '一年级' },
  { name: '英语', level: 1, levelName: '一年级' },
];

const questions = [
  // ===== 数学（9 题 / 100 分）=====
  { key: 'm1', subject: '数学', type: 1, score: '10', difficult: 1,
    title: p('1 米 = （　）厘米'), items: opts([['A', '10'], ['B', '100'], ['C', '1000'], ['D', '10000']]),
    correct: 'B', analyze: p('1 米 = 100 厘米，这是长度单位的基本换算。') },
  { key: 'm2', subject: '数学', type: 1, score: '10', difficult: 1,
    title: p('下面哪个数最大？'), items: opts([['A', '0.5'], ['B', '0.05'], ['C', '0.55'], ['D', '0.505']]),
    correct: 'C', analyze: p('比较小数大小：先比整数部分，再从十分位开始依次比较，0.55 最大。') },
  { key: 'm3', subject: '数学', type: 1, score: '10', difficult: 2,
    title: p('一个三角形的三个内角都是 60°，这个三角形是（　）'),
    items: opts([['A', '直角三角形'], ['B', '钝角三角形'], ['C', '等边三角形'], ['D', '等腰直角三角形']]),
    correct: 'C', analyze: p('三个角都相等的三角形是等边三角形。') },
  { key: 'm4', subject: '数学', type: 1, score: '10', difficult: 1,
    title: p('3 × 4 = （　）'), items: opts([['A', '7'], ['B', '12'], ['C', '34'], ['D', '9']]),
    correct: 'B', analyze: p('三四十二，所以 3 × 4 = 12。') },
  { key: 'm5', subject: '数学', type: 1, score: '10', difficult: 3,
    title: p('一年中有（　）个月份是 31 天'), items: opts([['A', '5'], ['B', '6'], ['C', '7'], ['D', '8']]),
    correct: 'C', analyze: p('1、3、5、7、8、10、12 月都是 31 天，共 7 个月。') },
  { key: 'm6', subject: '数学', type: 3, score: '10', difficult: 1,
    title: p('0 是最小的自然数。'), items: opts(TF), correct: 'A',
    analyze: p('自然数从 0 开始，所以 0 是最小的自然数。') },
  { key: 'm7', subject: '数学', type: 3, score: '10', difficult: 1,
    title: p('长方形的四个角都是直角。'), items: opts(TF), correct: 'A',
    analyze: p('长方形（矩形）的四个内角都是 90°。') },
  { key: 'm8', subject: '数学', type: 2, score: '20', difficult: 2,
    title: p('下面哪些数是偶数？'), items: opts([['A', '2'], ['B', '3'], ['C', '4'], ['D', '5']]),
    correctArray: ['A', 'C'], analyze: p('能被 2 整除的整数是偶数，2 和 4 是偶数。') },
  { key: 'm9', subject: '数学', type: 4, score: '10', difficult: 2,
    title: p('计算：12 ÷ 3 = ____ ，7 + 8 = ____'),
    items: [{ prefix: '1', content: p('4'), score: '5' }, { prefix: '2', content: p('15'), score: '5' }],
    analyze: p('12 ÷ 3 = 4；7 + 8 = 15。') },

  // ===== 语文（7 题 / 100 分）=====
  { key: 'c1', subject: '语文', type: 1, score: '10', difficult: 1,
    title: p('“春眠不觉晓”的下一句是（　）'),
    items: opts([['A', '处处闻啼鸟'], ['B', '夜来风雨声'], ['C', '花落知多少'], ['D', '白日依山尽']]),
    correct: 'A', analyze: p('出自孟浩然《春晓》：春眠不觉晓，处处闻啼鸟。') },
  { key: 'c2', subject: '语文', type: 1, score: '10', difficult: 2,
    title: p('下面词语没有错别字的是（　）'),
    items: opts([['A', '再接再励'], ['B', '专心致志'], ['C', '迫不急待'], ['D', '川流不熄']]),
    correct: 'B', analyze: p('正确写法：再接再厉、迫不及待、川流不息。') },
  { key: 'c3', subject: '语文', type: 1, score: '10', difficult: 1,
    title: p('“欲穷千里目”的下一句是（　）'),
    items: opts([['A', '更上一层楼'], ['B', '白日依山尽'], ['C', '黄河入海流'], ['D', '一览众山小']]),
    correct: 'A', analyze: p('出自王之涣《登鹳雀楼》：欲穷千里目，更上一层楼。') },
  { key: 'c4', subject: '语文', type: 3, score: '10', difficult: 1,
    title: p('李白是我国唐代诗人。'), items: opts(TF), correct: 'A',
    analyze: p('李白（701—762），唐代浪漫主义诗人，被称为“诗仙”。') },
  { key: 'c5', subject: '语文', type: 2, score: '20', difficult: 2,
    title: p('下面属于“四大名著”的有（　）'),
    items: opts([['A', '《西游记》'], ['B', '《聊斋志异》'], ['C', '《水浒传》'], ['D', '《红楼梦》']]),
    correctArray: ['A', 'C', 'D'],
    analyze: p('四大名著：西游记、水浒传、三国演义、红楼梦。《聊斋志异》不在其中。') },
  { key: 'c6', subject: '语文', type: 4, score: '10', difficult: 1,
    title: p('《静夜思》的作者是 ____'),
    items: [{ prefix: '1', content: p('李白'), score: '10' }],
    analyze: p('《静夜思》是唐代诗人李白的作品。') },
  { key: 'c7', subject: '语文', type: 5, score: '30', difficult: 2,
    title: p('请用一句话写出你最喜欢的季节，并说明理由。'), items: [],
    correct: '参考答案：我最喜欢秋天，因为天气凉爽，树叶金黄，景色很美。',
    analyze: p('本题为主观题，言之有理即可，按要点给分。') },

  // ===== 英语（5 题 / 100 分）=====
  { key: 'e1', subject: '英语', type: 1, score: '20', difficult: 2,
    title: p('What is the plural form of “child”?'),
    items: opts([['A', 'childs'], ['B', 'children'], ['C', 'childes'], ['D', 'childrens']]),
    correct: 'B', analyze: p('child 的复数是不规则形式 children。') },
  { key: 'e2', subject: '英语', type: 1, score: '20', difficult: 1,
    title: p('I ___ a student.'), items: opts([['A', 'am'], ['B', 'is'], ['C', 'are'], ['D', 'be']]),
    correct: 'A', analyze: p('主语是 I，be 动词用 am。') },
  { key: 'e3', subject: '英语', type: 1, score: '20', difficult: 1,
    title: p('Which word is a color?'),
    items: opts([['A', 'apple'], ['B', 'blue'], ['C', 'book'], ['D', 'bag']]),
    correct: 'B', analyze: p('blue 表示“蓝色”，其余都是名词。') },
  { key: 'e4', subject: '英语', type: 1, score: '20', difficult: 1,
    title: p('— How many days are there in a week? — ___'),
    items: opts([['A', 'five'], ['B', 'six'], ['C', 'seven'], ['D', 'eight']]),
    correct: 'C', analyze: p('一周有 7 天，seven。') },
  { key: 'e5', subject: '英语', type: 3, score: '20', difficult: 1,
    title: p('“Good morning” 用于早上问候。'), items: opts(TF), correct: 'A',
    analyze: p('Good morning 是早上好，用于上午见面时的问候。') },
];

const papers = [
  { name: '一年级数学 · 单元测试（固定试卷）', subject: '数学', paperType: 1, suggestTime: 60,
    groups: [
      { name: '一、单项选择题（每题 10 分）', keys: ['m1', 'm2', 'm3', 'm4', 'm5'] },
      { name: '二、判断题（每题 10 分）', keys: ['m6', 'm7'] },
      { name: '三、多项选择题（每题 20 分）', keys: ['m8'] },
      { name: '四、填空题（每题 10 分）', keys: ['m9'] },
    ] },
  { name: '一年级语文 · 期中小测（时段试卷）', subject: '语文', paperType: 4, suggestTime: 90,
    limitDateTime: ['2026-01-01 00:00:00', '2030-12-31 23:59:59'],
    groups: [
      { name: '一、单项选择题（每题 10 分）', keys: ['c1', 'c2', 'c3'] },
      { name: '二、判断题（每题 10 分）', keys: ['c4'] },
      { name: '三、多项选择题（每题 20 分）', keys: ['c5'] },
      { name: '四、填空题（每题 10 分）', keys: ['c6'] },
      { name: '五、简答题（每题 30 分）', keys: ['c7'] },
    ] },
  { name: '一年级英语 · 周测A（任务试卷）', subject: '英语', paperType: 6, suggestTime: 40,
    groups: [
      { name: '一、单项选择题（每题 20 分）', keys: ['e1', 'e2', 'e3', 'e4'] },
      { name: '二、判断题（每题 20 分）', keys: ['e5'] },
    ] },
];

// 数学卷按题目顺序的作答（最后一题填空为主观题，留待批改）
const mathAnswers = [
  { content: 'B' }, { content: 'C' }, { content: 'C' }, { content: 'B' }, { content: 'C' },
  { content: 'A' }, { content: 'A' }, { contentArray: ['A', 'C'] }, { contentArray: ['4', '15'] },
];

const ids = { subjects: {}, questions: {}, papers: {} };

async function main() {
  await login(ADMIN);
  console.log('✓ 管理员登录成功');

  // 重复检测
  const exist = await post('/api/admin/education/subject/list', {});
  const clash = exist.response.filter((s) => s.level === 1 && subjects.some((x) => x.name === s.name));
  if (clash.length) {
    console.log(`⚠ 已存在演示学科：${clash.map((s) => s.name).join('、')}`);
    console.log('  想重新生成，请先重新导入 sql/xzs-mysql.sql 重置数据库。');
    return;
  }

  // 1) 学科
  for (const s of subjects) await post('/api/admin/education/subject/edit', s);
  const list = await post('/api/admin/education/subject/list', {});
  for (const s of list.response) {
    if (subjects.some((x) => x.name === s.name && x.level === s.level)) ids.subjects[s.name] = s.id;
  }
  console.log('✓ 学科：' + Object.entries(ids.subjects).map(([k, v]) => `${k}#${v}`).join('、'));

  // 2) 题目（接口不返回新 id，取该学科最新一条）
  for (const q of questions) {
    const body = {
      questionType: q.type, subjectId: ids.subjects[q.subject], gradeLevel: 1,
      title: q.title, items: q.items, analyze: q.analyze, score: q.score, difficult: q.difficult,
    };
    if (q.correctArray) body.correctArray = q.correctArray;
    if (q.correct) body.correct = q.correct;
    await post('/api/admin/question/edit', body);
    const page = await post('/api/admin/question/page', { pageIndex: 1, pageSize: 100, subjectId: body.subjectId });
    ids.questions[q.key] = page.response.list[0].id;
  }
  console.log(`✓ 题目 ${Object.keys(ids.questions).length} 道`);

  // 3) 试卷
  for (const paper of papers) {
    const titleItems = [];
    for (const g of paper.groups) {
      const qs = [];
      for (const key of g.keys) {
        const vm = await post(`/api/admin/question/select/${ids.questions[key]}`, {});
        qs.push(vm.response);
      }
      titleItems.push({ name: g.name, questionItems: qs });
    }
    const body = {
      level: 1, subjectId: ids.subjects[paper.subject], paperType: paper.paperType,
      name: paper.name, suggestTime: paper.suggestTime, titleItems,
    };
    if (paper.limitDateTime) body.limitDateTime = paper.limitDateTime;
    const res = await post('/api/admin/exam/paper/edit', body);
    ids.papers[paper.name] = res.response.id;
    console.log(`✓ 试卷 #${res.response.id} ${paper.name} —— ${res.response.score} 分`);
  }

  // 4) 任务
  const englishPaperId = ids.papers['一年级英语 · 周测A（任务试卷）'];
  await post('/api/admin/task/edit', {
    title: '一年级英语周测任务', gradeLevel: 1,
    paperItems: [{ id: englishPaperId, name: '一年级英语 · 周测A（任务试卷）' }],
  });
  console.log('✓ 任务：一年级英语周测任务');

  // 5) 学生做一份数学卷（演示判分 / 成绩 / 待批改）
  //    先用管理员身份把卷子结构（questionId / itemOrder）读出来，再切学生身份提交
  const paper = await post(`/api/admin/exam/paper/select/${ids.papers['一年级数学 · 单元测试（固定试卷）']}`, {});
  const flat = [];
  for (const t of paper.response.titleItems) for (const q of t.questionItems) flat.push(q);
  await login(STUDENT);
  const answerItems = flat.map((q, i) => {
    const a = mathAnswers[i] || {};
    return {
      questionId: q.id, itemOrder: q.itemOrder,
      content: a.content === undefined ? null : a.content,
      contentArray: a.contentArray || [],
    };
  });
  const submit = await post('/api/student/exampaper/answer/answerSubmit', {
    id: ids.papers['一年级数学 · 单元测试（固定试卷）'], doTime: 360, answerItems,
  });
  console.log(`✓ student 提交数学卷，得分：${submit.response}（1 道填空题待批改）`);

  console.log('\n完成。管理端 admin/123456，学生端 student/123456');
  console.log('语文「时段试卷」和英语「任务」还没人做过，可以自己体验。');
}

main().catch((e) => { console.error('✗ 失败：' + e.message); process.exitCode = 1; });

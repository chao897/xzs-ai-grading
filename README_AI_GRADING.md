# 学之思（Xzs）主观题 AI 智能辅助批改模块说明文档

## 1. 功能概述
本项目基于开源在线考试系统 `mindskip/xzs` 在本地开发分支 `feat/ai-grading` 上进行二次开发，围绕**“教师主导、AI 辅助、权限隔离”**的原则，补齐了主观题（填空题、简答题）的阅卷闭环：
- **管理端（教师）**：支持在答卷列表中一键触发主观题 AI 预批改（异步非阻塞）、实时轮询批改状态、查看 AI 建议分与评语，并支持**一键采纳**或**人工微调打分**，最终得分自动回写至原答卷表并重新汇总总分。
- **学生端（前台）**：移除了原版学生自评入口，交卷后明确提示“客观题得分”；教师批改完成后，学生可在“查看试卷”页面只读查看每道题的**实际得分 / 满分**以及 **AI 批注评语**。

---

## 2. AI 辅助开发与人工贡献分工说明

在本次编码实现过程中，采用了 **“人工主导架构与业务决策 + AI 编程助手辅助生成样板与核心代码 + 人工联调测试与逻辑纠偏”** 的协同开发模式。具体分工如下：

| 模块 / 阶段 | 具体内容 | 完成方式 | 说明 |
| :--- | :--- | :--- | :--- |
| **需求分析与架构设计** | 确定“教师主导+权限隔离”闭环方案、表结构设计思路、异步批改与状态流转设计 | **人工主导** | 结合原系统缺陷（学生可自评、无教师阅卷入口）制定改造方案 |
| **数据库与持久层** | `sql/t_ai_grading_record.sql` 建表语句、`AiGradingRecord` 实体类、`AiGradingRecordMapper` 及 XML 映射 | **AI 辅助生成** | 根据表字段需求由 AI 生成基础 DDL 与 MyBatis CRUD 样板代码，人工核对字段类型与索引 |
| **大模型接入与异步框架** | `LlmClient.java`（DeepSeek API 请求与 JSON 解析）、`AsyncConfig.java`（线程池配置）、`AiGradingAsyncTask.java` | **AI 辅助生成** | AI 生成 HTTP 调用封装、超时控制与异步任务骨架，人工配置环境变量与异常兜底 |
| **核心批改与回写逻辑** | `AiGradingService.java`、`AiGradingController.java`、`StudentAiGradingController.java` | **人机协同** | AI 生成初版批改与查询接口；**人工在测试中发现并提出业务修正**：① 将填空题（type=4）纳入批改范围；② 将及格判定从“满分才算对”修正为“得分 $\ge 60\%$ 即正确”；③ 新增教师人工打分覆盖逻辑并同步重算整卷总分 |
| **管理端前端页面** | `src/api/aiGrading.js`、`src/views/answer/list.vue`（AI 批改弹窗、2 秒轮询、教师打分输入框与采纳按钮） | **人机协同** | AI 生成弹窗布局与轮询逻辑；人工补充“教师手动打分”交互需求并完成联调验证 |
| **学生端体验优化** | `do.vue`（交卷提示改为客观题得分）、`record/index.vue`（移除学生自评按钮）、`read.vue`（AI 评语卡片）、`QuestionAnswerShow.vue`（单题实得分/满分） | **人工主导 + AI 辅助** | 由人工梳理前台业务漏洞并提出具体修改点，AI 辅助生成对应 Vue 模板与样式，人工修复 ESLint 格式规范 |
| **联调测试与安全交付** | 全流程端到端测试、API Key 环境变量脱敏、Git 分支规范提交、精简依赖打包 | **人工完成** | 验证填空/简答全链路流转，确保无真实密钥泄露与多余构建产物 |

---

## 3. 核心改动文件清单
- **数据库**：`sql/t_ai_grading_record.sql`（新增 AI 批改记录表）、`sql/xzs-mysql.sql`（原版基础表）。
- **后端（`source/xzs`）**：
  - `configuration/spring/AsyncConfig.java`
  - `domain/AiGradingRecord.java`
  - `repository/AiGradingRecordMapper.java` & `resources/mapper/AiGradingRecordMapper.xml`
  - `service/ai/LlmClient.java`、`AiGradingAsyncTask.java`、`AiGradingService.java`
  - `controller/admin/AiGradingController.java`、`controller/student/StudentAiGradingController.java`
  - `resources/application-dev.yml`（新增 AI 配置项，API Key 已脱敏）
- **前端（`source/vue`）**：
  - 管理端：`xzs-admin/src/api/aiGrading.js`、`xzs-admin/src/views/answer/list.vue`
  - 学生端：`xzs-student/src/views/exam/paper/do.vue`、`record/index.vue`、`exam/paper/read.vue`、`exam/components/QuestionAnswerShow.vue`

---

## 4. 本地运行说明
1. **初始化数据库**：在 MySQL 中依次执行 `sql/xzs-mysql.sql` 和 `sql/t_ai_grading_record.sql`。
2. **配置 API Key**：在 `source/xzs/src/main/resources/application-dev.yml` 中配置 `DEEPSEEK_API_KEY`（或通过系统环境变量注入）。
3. **启动后端**：运行 `com.mindskip.xzs.XzsApplication`。
4. **启动前端**：分别进入 `source/vue/xzs-admin` 和 `source/vue/xzs-student`，执行 `npm install` 后运行 `npm run serve`。




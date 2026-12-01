# 学之思考试系统 · MySQL 数据库搭建（Navicat 图文步骤）

本项目的数据库已从 PostgreSQL 改为 MySQL，建库脚本为 **`sql/xzs-mysql.sql`**（13 张表 + 2 个初始账号）。
下面是从零在 Navicat 里把库建起来的完整流程。

---

## 一、准备环境

| 项目 | 要求 |
| --- | --- |
| MySQL | 8.0 / 8.4（5.7 也可用），端口 3306 |
| Navicat | Navicat Premium 或 Navicat for MySQL |
| 字符集 | utf8mb4（脚本内已指定，避免中文、emoji 乱码） |

确认 MySQL 服务已启动（Windows 服务名通常是 `MySQL80` / `MySQL84`），且 3306 端口在监听。

---

## 二、在 Navicat 里新建连接

1. 打开 Navicat → 左上角 **连接** → **MySQL**。
2. 填写：
   - 连接名：`xzs-local`（随便起）
   - 主机：`localhost`
   - 端口：`3306`
   - 用户名：`root`
   - 密码：安装 MySQL 时设置的密码
3. 点 **测试连接** → 提示成功后点 **确定**。
4. 双击左侧连接图标（变绿即为已连接）。

---

## 三、创建数据库 `xzs`

### 方式 A：图形界面（推荐初学者）

1. 右键刚建好的连接 → **新建数据库**；
2. 填写：
   - 数据库名：`xzs`
   - 字符集：`utf8mb4`
   - 排序规则：`utf8mb4_general_ci`
3. 点 **确定**。

### 方式 B：执行 SQL

右键连接 → **新建查询** → 粘贴执行：

```sql
CREATE DATABASE `xzs` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
```

> 注意：数据库名用小写 `xzs`，要和 `application-dev.yml` 里的 URL 一致。

---

## 四、导入表结构和初始数据

1. 双击左侧的 **xzs** 库，让它变成当前库（图标高亮）；
2. 右键 **xzs** → **运行 SQL 文件…**（Run SQL File）；
3. 在弹出的窗口里：
   - 文件：选择项目目录下的 **`sql/xzs-mysql.sql`**
   - 编码：`UTF-8`（默认 65001）
   - “遇到错误继续”**不要**勾选，方便第一时间发现错误
4. 点 **开始**，等进度条走完 → 出现 `[Msg] Finished - 成功` → **关闭**；
5. 右键 **xzs** → **刷新**，展开 **表**，应该看到 **13 张表**：
   `t_exam_paper`、`t_exam_paper_answer`、`t_exam_paper_question_customer_answer`、
   `t_message`、`t_message_user`、`t_question`、`t_subject`、`t_task_exam`、
   `t_task_exam_customer_answer`、`t_text_content`、`t_user`、`t_user_event_log`、`t_user_token`。

> 脚本开头是 `DROP TABLE IF EXISTS`，所以可以重复运行：每次都会清空重建。
> 如果嫌麻烦，脚本里两行 `CREATE DATABASE` / `USE` 的注释可以打开，一条龙建库 + 建表。

---

## 五、检查导入结果

1. 双击 **t_user** 表 → 应看到 2 行数据：`admin`（管理员，role=3）、`student`（学生，role=1），
   两行的 `deleted` 都应为 `0`。
2. 新建查询执行下面的验证语句，结果应与注释一致：

```sql
SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'xzs';   -- 13
SELECT id, user_name, role, deleted FROM t_user;                            -- 1 student/1/0, 2 admin/3/0
SHOW CREATE TABLE t_user;                                                   -- 字符集应为 utf8mb4
```

---

## 六、把连接信息填到后端

四个环境的配置文件都已改成 MySQL（按需修改用户名 / 密码 / 端口 / 库名）：

- `source/xzs/src/main/resources/application-dev.yml`（本地开发，默认启用）
- `application-test.yml`、`application-pre.yml`、`application-prod.yml`

```yaml
spring:
  datasource:
    driver-class-name: com.mysql.cj.jdbc.Driver
    url: "jdbc:mysql://localhost:3306/xzs?useUnicode=true&characterEncoding=utf8&useSSL=false&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true&allowMultiQueries=true"
    username: root
    password: 123456      # ← 改成你自己的 MySQL 密码
```

URL 里的几个参数建议保留：

| 参数 | 作用 |
| --- | --- |
| `characterEncoding=utf8` | 中文不乱码（配合库表 utf8mb4） |
| `serverTimezone=Asia/Shanghai` | 避免时间差 8 小时 |
| `allowPublicKeyRetrieval=true` | MySQL 8 默认 `caching_sha2_password` 认证，非 SSL 连接必须带 |
| `allowMultiQueries=true` | 批量批改主观题时 MyBatis 会发多条 update，MySQL 默认不允许 |

---

## 七、启动项目并登录

1. 后端：IDEA 里运行 `XzsApplication`，或命令行
   ```
   mvn clean package -DskipTests
   java -jar target/xzs-3.9.0.jar
   ```
   看到 `Started XzsApplication ... Undertow started on port 8000` 即成功。
2. 前端：见 README 中 `source/vue/xzs-admin`（管理端）、`source/vue/xzs-student`（学生端）。
3. 初始账号（已实测可登录）：

| 角色 | 用户名 | 密码 |
| --- | --- | --- |
| 管理员 | `admin` | `123456` |
| 学生 | `student` | `123456` |

> 数据库里存的是 RSA 加密后的密文，不要手工改 `t_user.password`；改密码请走后台“用户管理”。

---

## 七点五、导入演示数据（可选）

`sql/xzs-mysql.sql` 只带 2 个账号，学科/题目/试卷都是空的。想要一套能直接演示的数据：

```powershell
# 前提：后端已启动（http://localhost:8000），在项目根目录执行
node sql/demo-data.mjs
```

脚本通过后台接口录入（等价于在管理端一题一题点进去，数据结构一定正确），生成：

| 内容 | 说明 |
| --- | --- |
| 3 个学科 | 语文 / 数学 / 英语（一年级，`level=1`，与学生账号的 `user_level` 匹配） |
| 21 道题 | 单选 12、多选 2、判断 4、填空 2、简答 1 |
| 3 张 100 分试卷 | 数学=固定试卷（9 题）、语文=时段试卷（7 题）、英语=任务试卷（5 题） |
| 1 个任务 | 一年级英语周测任务（打包英语周测卷） |
| 1 份答卷 | `student` 做了数学卷：90 分，留 1 道填空题给在“成绩管理”里批改 |

> 脚本带重复检测，重复运行只会提示；想彻底重来，先重新导入 `sql/xzs-mysql.sql` 重置数据库，再跑脚本。

---

## 七点六、导入扩展演示数据（推荐，数据量大得多）

`demo-data.mjs` 走接口、只有 21 道题；想一次灌入一整套“像真在用”的数据，用下面这套离线脚本（**不需要启动后端**）。

### 1. 生成 SQL

```powershell
node sql/seed-extra-demo.mjs
# 生成 sql/seed-extra-mysql.sql（约 64 KB）+ sql/seed-extra-cleanup.sql
# 也可指定输出： node sql/seed-extra-demo.mjs --out D:\tmp\seed.sql
```

### 2. 导入

```powershell
# 命令行
mysql -uroot -p --default-character-set=utf8mb4 xzs < sql/seed-extra-mysql.sql
```

或 Navicat：双击 `xzs` 库 → 右键 **运行 SQL 文件…** → 选 `sql/seed-extra-mysql.sql` → 编码选 **UTF-8**。

### 3. 这批数据包含什么

| 内容 | 数量 | 说明 |
| --- | --- | --- |
| 学科 | 9 门 | 一/二/三年级 × 语文/数学/英语（已存在则复用，不会重复） |
| 题目 | 54 道 | 单选/多选/判断/填空/简答五种题型齐全，含解析 |
| 试卷 | 9 张 | 固定卷 5、时段卷 3、任务卷 1；每张都按题型分好大题 |
| 学生账号 | 8 个 | `student01` ~ `student08`，密码都是 `123456`，分布在 1~3 年级 |
| 教师账号 | 1 个 | `teacher` / `123456`（role=3，可进管理端） |
| 答卷 | 15 份 | 覆盖“已完成(2)”和“待批改(1)”两种状态，含逐题作答明细 |
| 任务 | 1 个 | 一年级英语期末测评任务 + 2 份任务答卷 |
| 站内消息 | 4 条 | 按年级群发，含已读/未读状态 |
| 行为日志 | 49 条 | 近 14 天分布（叠加原有日志后库内共 70+ 条），后台首页折线图有数据 |

### 4. 校验数据是否自洽

```powershell
# 先把各表导出成 TSV（脚本只读文件，不连数据库）
$m = 'C:\Program Files\MySQL\MySQL Server 8.4\bin\mysql.exe'
foreach ($t in 't_subject','t_text_content','t_question','t_exam_paper','t_user',
  't_exam_paper_answer','t_exam_paper_question_customer_answer','t_task_exam',
  't_task_exam_customer_answer','t_message','t_message_user','t_user_event_log') {
  & $m --default-character-set=utf8mb4 -uroot -p -D xzs -N -B -e "SELECT * FROM $t" |
    Out-File "D:\softwareclass\xzs\_dump\$t.tsv" -Encoding utf8
}

node sql/verify-seed.mjs
```

脚本会做 **2300+ 项检查**，覆盖：外键引用、JSON 结构（题目/试卷框架/任务框架/主观题作答）、
分值一致性（试卷总分 = 各题分值和、填空题各空分值和 = 题目总分）、题序连续、
任务试卷每生只做一次、待批改与已完成答卷的状态和得分匹配、用户名/学科不重复等。

### 5. 演示账号一览

| 角色 | 用户名 | 密码 | 年级 |
| --- | --- | --- | --- |
| 管理员 | `admin` | `123456` | — |
| 教师 | `teacher` | `123456` | — |
| 学生 | `student` | `123456` | 一年级 |
| 学生 | `student01` ~ `student03` | `123456` | 一年级 |
| 学生 | `student04` ~ `student06` | `123456` | 二年级 |
| 学生 | `student07` ~ `student08` | `123456` | 三年级 |

> **账号的可见范围由年级决定**：学生只能看到与自己 `user_level` 相同的学科的试卷。
> 用 `student04`（二年级）登录能看到二年级的卷子，用 `student`（一年级）能看到一年级的卷子。

### 6. 想重新灌一遍

脚本**不是幂等**的（重复执行会因主键冲突报 `Duplicate entry`）。重置方法：先执行清理脚本，再重新导入。

```powershell
mysql -uroot -p --default-character-set=utf8mb4 xzs < sql/seed-extra-cleanup.sql
mysql -uroot -p --default-character-set=utf8mb4 xzs < sql/seed-extra-mysql.sql
```

`seed-extra-cleanup.sql`（由生成器一并产出）会删掉主键 `>= 100` 段的全部演示数据，
保留 `xzs-mysql.sql` 自带的 `admin` / `student` 以及 `demo-data.mjs` 造的数据，并把自增重置回 100。

> **两种数据库都能用**：学科部分做了幂等处理——`(name, level)` 已存在就复用它的 id，不存在才新建。
> 所以本脚本既能灌进刚建好的空库（9 门学科全部新建），也能灌进已经跑过 `demo-data.mjs` 的库
> （一年级 3 门复用旧 id，只补二、三年级），都不会产生重复学科。

---

## 八、常见问题

| 现象 | 原因 / 解决 |
| --- | --- |
| `1045 - Access denied for user 'root'@'localhost'` | `application-*.yml` 里的密码和 MySQL 实际密码不一致 |
| `Public Key Retrieval is not allowed` | URL 少了 `allowPublicKeyRetrieval=true` |
| `The server time zone value ... is unrecognized` | URL 少了 `serverTimezone=Asia/Shanghai`，或改用 `serverTimezone=UTC` |
| 中文显示成 `???` 或乱码 | 库/表不是 utf8mb4，或导入时 Navicat 编码没选 UTF-8 |
| 批改主观题报 SQL 语法错误 | URL 少了 `allowMultiQueries=true` |
| `Table 'xzs.t_user' doesn't exist` | 脚本没导成功 / 导到了别的库；确认双击选中了 `xzs` 再“运行 SQL 文件” |
| 想彻底重来 | 删掉 `xzs` 库，重新执行第三、四步 |

---

## 九、PostgreSQL → MySQL 都改了什么

| 位置 | PostgreSQL 版 | MySQL 版 |
| --- | --- | --- |
| `pom.xml` 依赖 | `org.postgresql:postgresql` | `mysql:mysql-connector-java`（8.0.22） |
| 数据源 | `jdbc:postgresql://localhost:5432/xzs`，用户 `postgres` | `jdbc:mysql://localhost:3306/xzs`，用户 `root` |
| 主键 | `int4 DEFAULT nextval('..._seq')` + 13 个 sequence | `int NOT NULL AUTO_INCREMENT` |
| `t_user.user_uuid`、`t_user_token.token` | `uuid` 类型，SQL 里要写 `#{...}::uuid` | `varchar(36)`，去掉 `::uuid` 强制转换 |
| 布尔字段 `deleted` / `readed` / `do_right` | `bool`，SQL 里写 `deleted='f'`、`do_right=FALSE` | `tinyint(1)`，SQL 里写 `deleted=0`、`do_right=0` |
| 日期分组统计 | `to_char(create_time,'yyyy-mm-dd')` | `DATE_FORMAT(create_time,'%Y-%m-%d')` |
| 消息已读自增 | 同表子查询 | 用派生表包一层，规避 MySQL 1093 报错 |
| 字段定义 | `text`、无界 `varchar`、`COLLATE "pg_catalog"."default"` | `text`、`varchar(255)`、`utf8mb4_general_ci` |

Mapper 共修改 10 个文件（`source/xzs/src/main/resources/mapper/*.xml`），Java 代码无需改动：
`BaseEntity` / 实体里的布尔字段仍是 `Boolean`，MyBatis 的 `jdbcType=BIT` 对 `tinyint(1)` 正常工作。

> `sql/xzs-postgresql.sql` 仍然保留，方便对照或回滚。

---

## 十、如果用 Docker 部署

`docker/docker-compose.yml` 里的 MySQL 已经会把 `./sql` 目录当作初始化脚本目录，
但仓库里没有 `docker/sql` 目录。用 Docker 时把脚本复制过去即可：

```
copy sql\xzs-mysql.sql docker\sql\
```

（`docker/release/xzs-3.9.0.jar` 还是旧的 PostgreSQL 版包，Docker 部署前需要用新配置重新 `mvn package` 后替换。）

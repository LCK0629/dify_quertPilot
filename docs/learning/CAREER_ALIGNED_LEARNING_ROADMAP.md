# QueryPilot AI — Career-Aligned Engineering Learning Roadmap
# QueryPilot AI — 边开发边学习的求职路线

**Live learning checklist / 可勾选进度表：** [Development × Interview Checklist](DEVELOPMENT_INTERVIEW_CHECKLIST.md) — keep learner evidence, not AI-created code, as the completion standard.  
**Version / 版本:** v1.0 — 2026-11-30  
**Purpose / 目的:** Learn transferable, demonstrable skills while building a secure retail analytics portfolio; do not treat AI-written code as evidence of personal mastery. / 通过真实工程任务学习可向招聘方证明的技能；AI 生成代码不自动等于自己掌握。
**Target roles / 目标岗位:** Junior Data Engineer (primary), Data Analyst / BI Analyst and Analytics Engineer (parallel), Junior AI Application Engineer (stretch).  
**Project source:** [S1 draft PR #10](https://github.com/LCK0629/dify_quertPilot/pull/10) and [Phase 1 board](../phase-1/28_DECISION_CLOSURE_EXECUTION_BOARD.md).  
**Authorization caveat / 授权边界:** The repository currently has a scope-limited S1 foundation. Full Development GO is NOT issued. This is an **education plan only**: no database DDL/migrations, customer data, unrestricted SQL, user provisioning, AI data access, or deployed authorization is authorized by this document.

## 1. Employment skills / 招聘能力方向

Recent Singapore role descriptions and the IMDA Skills Framework show recurring SQL, Python, data pipelines, data models, testing, API integration, Git and cloud fundamentals. AI application roles add FastAPI, structured LLM outputs, evaluation, safety and operations. These are representative requirements, not promises about job openings or hiring outcomes.

- [IMDA Skills Framework for ICT — Data Engineer](https://www.imda.gov.sg/-/media/imda/images/programmes/skills-framework-for-ict/consolidated-career-maps.pdf)
- [Representative junior Data Engineer posting](https://www.mci.com.sg/jobs/junior-data-engineer-python-and-sql-immediate-hiring-f52e4a53)
- [Representative AI Engineer posting](https://www.mycareersfuture.gov.sg/job/589977ace600bcd0e89c2cb10aeecc52)

**Suggested emphasis (learning time, not market statistics) / 建议学习占比：** SQL/PostgreSQL **30%**, Python/Data Engineering **30%**, Backend + AI **25%**, Git/Testing/DevOps + portfolio **15%**. Adjust after comparing 10 actual desired job descriptions.

## 2. Learning agreement / 每次开发采用的学习流程

For every feature or code review, use the same five-part format / 每次任务固定五步：

1. **Concept / 原理:** Explain in Chinese with short English interview definitions. State *why* the technique is needed.
2. **Read / 读代码:** Walk through real repository files, function by function and the request/data flow.
3. **Do / 自己做:** Learner writes or corrects a small task **without copy-pasting a complete AI answer**; AI may hint but does not claim authorship.
4. **Test / 验证:** Unit tests or independent expected result; inspect failures and explain any fix.
5. **Explain / 面试表达:** Answer one English interview question, and write a concise evidence log or project bullet only after actual work is completed.

**Mastery rubric / 掌握标准:** 0 Not learned; 1 Recognize terms; 2 Explain; 3 Implement independently with help from documentation; 4 Implement/debug and defend trade-offs. A concept at level 3+ may be used in portfolio interview demonstrations if backed by real work.

## 3. Development-to-learning matrix / 工程与求职学习对应表

| Track / 阶段 | Learn / 学习知识 | Practical learner deliverable / 亲手完成 | Evidence / 能展示的能力 | Prerequisite |
|---|---|---|---|---|
| **L1 S1** Python + Git + FastAPI | `import`, function/class, type hints, decorator, GET/POST, HTTP 200/503, pytest fixtures/parametrize, branches and CI / Python 导入、函数/类、装饰器、HTTP、测试、Git | Explain [S1 app](../../apps/api/src/querypilot_api/main.py) and tests from PR #10; run `pytest` locally; explain why all queries return 503. Write a self-contained offline Python exercise before touching project code. | Can trace request/response and failure-by-default behavior. | **Available now**, no DB/LLM/DDL |
| **L2 SQL** SQL + relational modeling | SELECT/WHERE/HAVING, JOIN types, GROUP BY, CTE, subquery, window functions, PK/FK, normal forms, indexing and EXPLAIN / 聚合、关联、窗口函数、键、优化 | Write 10 independently checked SQL queries on a **separate learning dataset**, then (after full GO) implement approved NovaMart business-query goldens with validation. | Interviews: explain join fanout, date boundaries and MoM formulas. | Concepts anytime; project SQL/data access after GO |
| **L3 Data Engineering** Python/pandas + ETL | Extract/transform/load, schema validation, null/duplicate handling, batch idempotency, immutable snapshots, data quality, decimal money and reconciliation | Build a **separate toy offline** transformation exercise; after GO, construct approved reproducible synthetic pipeline and fixtures. | Data quality report, input/output manifest, deterministic reruns. | Project ingestion after GO |
| **L4 Backend/Security** FastAPI + PostgreSQL | REST, Pydantic validation, typed plans, authn vs authz, RBAC/scopes, parameter binding, transaction lifecycle, logging and error policy | Review actual approved ADRs #2/#3, explain privilege escalation cases; only after GO implement restricted API with tests. | Can explain least privilege and why a model cannot execute arbitrary SQL. | Security design review, then GO |
| **L5 Applied AI** LLM app development | Structured outputs, prompt ambiguity, deterministic planner, evaluations, failure modes, token cost, retrieval/RAG only if independently justified | After GO, compare a deterministic baseline with a guarded IntentAdapter on a versioned test set; report exact metrics, errors and cost. | Reproducible LLM evaluation, grounded explanation and trust boundary. | Approved AI ADR and trusted API after GO |
| **L6 Delivery** React, Docker, CI and storytelling | Chart logic, UI states, testing layers, GitHub CI, local Docker, documentation, performance and technical presentation | After GO, build/verify a reviewable demo and explain architecture using a 2–3 minute English project story. | Live demo, tests, README, diagrams, traceable metrics and code reviews. | Scoped approvals, no public deployment before release gate |

Do not create a RAG pipeline simply to mention RAG on a resume. QueryPilot's initial job-relevant AI task is **governed natural-language query interpretation and evaluation**; RAG is optional only if a real document-retrieval need is demonstrated. / 不为凑技能而硬加 RAG。

## 4. First lesson — today / 第一课

**Title:** Read and explain an existing FastAPI application and its tests. / 阅读 FastAPI 主程序及测试。

**Existing source:** [`main.py`](https://github.com/LCK0629/dify_quertPilot/blob/feat/s1-foundation-safe-start/apps/api/src/querypilot_api/main.py), [`test_safe_foundation.py`](https://github.com/LCK0629/dify_quertPilot/blob/feat/s1-foundation-safe-start/apps/api/tests/test_safe_foundation.py).

### Objectives / 学习目标
- Explain the `FastAPI()` application object and `@app.get` / `@app.post` decorators.
- Explain `BaseModel`, `Literal` and JSON response validation.
- Know why `/healthz` returns 200 while `/v1/analytics/query` returns 503.
- Understand why disabled query behavior is NOT the same as future authorization proof.
- Read `pytest.fixture`, `pytest.mark.parametrize` and `assert`.

### Local exercise / 本地练习（不修改受控数据库）
1. From your local checkout of the feature branch, run `python -m pytest -q` in `apps/api`. Keep the true output, including any failures.
2. Predict the exact body/status for `GET /healthz` and `POST /v1/analytics/query`, then compare to tests.
3. Explain in Chinese and three simple English sentences **what happens** if a user requests `DELETE FROM retail.orders`. Why does a 503 on a globally disabled API not prove SQL-injection resistance?
4. In a separate scratch file **outside the project** (not committed), write a pure function using `Decimal` that returns the absolute revenue delta and returns `None` for percentage change if prior revenue is nonpositive. Check: prior=120000, current=100000 → delta=-20000, percentage≈-16.6667%; prior=0 → percent unavailable. Do not read or write a database.
5. Write a test for your scratch function. The learner owns the solution; AI provides hints and review.

### Mini interview question / 小面试
**Q:** “What is the difference between a unit test and an integration test?”  
**Expected ideas:** Unit test checks one isolated component or behavior; integration test checks interactions between components/services. The current S1 tests are local API behavior tests, not database/LLM integration tests.

**Completion / 验收:** Learner explains routes, shows actual local test output, writes and defends an independently checked Decimal example, and can answer the interview question without reading an AI script.

## 5. SQL interview practice queue / SQL 必学题型

1. `WHERE` vs `HAVING`; `INNER JOIN` vs `LEFT JOIN`.
2. COUNT(DISTINCT order_id) vs COUNT(*) after line-item joins.
3. Why a sale line joined to two refund lines can duplicate gross sales.
4. Write `GROUP BY store_id` and calendar-month revenue grouping with explicit timezone.
5. Calculate top 10 products using stable tie-breaking.
6. Use `LAG()` for prior-month comparisons and guard zero denominator.
7. Diagnose a missing data period versus a genuine zero-revenue period.
8. Use CTEs to separate sales and refunds before aggregation.
9. Explain an index, index selectivity and when `EXPLAIN ANALYZE` is appropriate.
10. Explain transactions, idempotent ingestion and why money uses exact decimal rather than floating point.

These questions are educational exercises, not authorization to run SQL against project data.

## 6. What earns a resume bullet? / 什么能写进简历？

| Evidence / 证据 | Resume/Interview value / 求职价值 | Must actually be true |
|---|---|---|
| PostgreSQL schema + reviewed SQL and golden answers | Relational modeling, aggregate accuracy and data integrity | DDL executed in approved environment, tests recorded |
| Python ETL with validation and idempotency | Data pipeline design and troubleshooting | Real reproducible pipeline and failure cases |
| FastAPI API with auth and policy checks | Backend + secure data access | Threat/privilege tests actually passed |
| LLM planner benchmark with deterministic baseline | AI evaluation and engineering judgment | Exact dataset, run logs and results available |
| Docker/CI and versioned docs | Deployment discipline and collaboration | CI runs and build artifacts verifiable |

**Do not claim** implemented PostgreSQL, running ETL, production AI, security certification, or shipped React dashboard merely because a PRD or ADR exists. Currently only S1 fail-closed FastAPI scaffold is in [Draft PR #10](https://github.com/LCK0629/dify_quertPilot/pull/10).

## 7. Session log / 每次学习记录模板

- **Date / 日期:** 
- **Issue/PR/commit / 任务与版本:** 
- **Concept understood / 理解的知识:** 
- **Code I personally wrote or reviewed / 我亲自写或审核的代码:** 
- **Expected vs actual test results / 测试预期与实际:** 
- **Bug found / 遇到的问题:** 
- **English interview answer / 英文面试回答:** 
- **Next weak skill / 下一步要补的内容:** 
- **Mastery level 0–4 / 掌握程度:** 

**Workflow:** Learn → practice → test → explain → log → (when authorized) commit/review. / 学习→练习→测试→解释→记录→在获准范围内提交。

# QueryPilot AI — Development × Job Interview Learning Checklist
# 开发与求职同步学习清单

**Version:** 1.0 | **Date:** 2026-11-30 | **Learner:** Project Owner | **Primary target:** Junior Data Engineer  
**Secondary roles:** Data Analyst / BI Analyst, Analytics Engineer; **stretch:** Junior AI Application Engineer  
**Companion:** [Career Learning Roadmap](CAREER_ALIGNED_LEARNING_ROADMAP.md) · [S1 API PR #10](https://github.com/LCK0629/dify_quertPilot/pull/10) · [Execution Board](../phase-1/28_DECISION_CLOSURE_EXECUTION_BOARD.md)

> **Tracking rule / 完成标准：** Every learning checkbox starts unchecked even if AI already wrote a code file or GitHub CI passed. Mark **[x] only when the learner can explain it, implement or debug an analogous example, and produce evidence**. An AI-written answer or a passing CI alone does not demonstrate personal mastery.
>
> **Project authorization / 项目权限边界：** Limited S1 fail-closed foundation only; Full Development GO is **NOT** issued. SQL/data exercises below use a separate offline *learning* dataset and must not create or query QueryPilot's controlled business database, run migrations, provision credentials, connect Dify to data, or bypass safety gates before approval. All current statuses are **learning tasks** rather than claims of implementation.

## How to use this checklist / 使用方法

1. Open this file before starting an engineering task. Select the matching **S-stage** and pick 2–4 unchecked learning items.
2. **Learn:** explain the concept in Chinese, then give a short English interview definition.
3. **Do:** write a small function, SQL query, test, or diagram **yourself**; request AI hints or review rather than pasting an answer.
4. **Verify:** run tests or compare to an independently computed expected answer, include edge cases and failure behavior.
5. **Interview:** answer one related English question aloud or in writing; only then tick the item, adding evidence in the log below.
6. Keep code and learning evidence traceable to the correct branch/commit. Never check an item just because the PR exists.

**Mastery grading:** 0 = not started; 1 = recognize term; 2 = explain; **3 = independently write/solve with documentation**; **4 = independently debug, justify trade-offs, and teach**. Aim for ≥3 in SQL/Python; aim for ≥2–3 in architecture/security/LLM and improve through working evidence.

---

## S1 — Python + FastAPI + Git + Testing (CURRENT / 现在)

**Existing engineering artifact:** [`main.py`](https://github.com/LCK0629/dify_quertPilot/blob/feat/s1-foundation-safe-start/apps/api/src/querypilot_api/main.py), [`test_safe_foundation.py`](https://github.com/LCK0629/dify_quertPilot/blob/feat/s1-foundation-safe-start/apps/api/tests/test_safe_foundation.py), [Draft PR #10](https://github.com/LCK0629/dify_quertPilot/pull/10). CI for the stub passed; **your own learning checks remain unchecked**.

- [ ] **S1-01 [P0] Git branches:** In a local clone, explain `main` vs `feat/s1-foundation-safe-start`; run `git status`, `git fetch`, `git branch --show-current`. **Interview:** What is the difference between `git fetch` and `git pull`?
- [ ] **S1-02 [P0] Project setup:** Create your own Python 3.11+ virtual environment and install editable dev dependencies from `pyproject.toml`. Explain what `.venv`, pip and TOML do.
- [ ] **S1-03 [P0] Python fundamentals:** Explain `import`, `def`, arguments, `return`, `class`, type hints and `Literal`; write a tiny standalone function with annotations.
- [ ] **S1-04 [P0] Request flow:** Trace `GET /healthz` from HTTP routing to Python function to JSON, and explain HTTP 200. **Interview:** What is an API?
- [ ] **S1-05 [P0] Safe denial:** Explain why `POST /v1/analytics/query` always returns HTTP 503, and why this is not proof the future SQL system is secure.
- [ ] **S1-06 [P0] Testing basics:** Run `python -m pytest -q` locally, save real output (success or error), explain `assert`, fixtures and parametrization; do not copy the CI result as local evidence.
- [ ] **S1-07 [P0] Write a test:** In your own separate scratch exercise, create a function and at least three tests including an edge case; show a failing test and correct it.
- [ ] **S1-08 [P0] Exact money:** In a separate scratch file (not controlled project code), implement a `Decimal` delta function: prior=120000, current=100000 → -20000; percentage ≈ -16.67%; when prior=0, percentage is unavailable. Test all cases.
- [ ] **S1-09 [P1] HTTP semantics:** Explain GET vs POST and 200/400/401/403/404/503, and distinguish authentication from authorization.
- [ ] **S1-10 [P1] CI/CD:** Read `.github/workflows/s1-foundation.yml`; explain push/PR triggers, runner, dependencies and why passing this workflow is not an end-to-end security assessment.
- [ ] **S1-11 [P1] Review a PR:** Read all seven S1 PR files, find one potential improvement or explicitly justify no change, and write a review note without claiming independent Security/QA sign-off.
- [ ] **S1-12 [P0] English mock interview:** Answer in your own words: “What is FastAPI?”, “What is a unit test versus an integration test?”, and “What is the difference between Git and GitHub?”.

**S1 evidence / 验收证据:** local terminal output; scratch code + tests; 3 short English answers; link to your GitHub review comment if any. **Definition of Done:** you can explain the real `main.py` without reading an AI explanation.

---

## S2 — SQL + PostgreSQL + Data Modeling (TOP JOB PRIORITY / 求职第一优先级)

**Before full GO:** practice on standalone offline tutorial tables. **After approval:** adapt tests to exact owner-approved NovaMart business definitions and the reviewed DB design.

- [ ] **S2-01 [P0] SELECT basics:** Write `SELECT`, `WHERE`, `ORDER BY`, `LIMIT`; explain query filtering.
- [ ] **S2-02 [P0] Aggregation:** Write `COUNT`, `SUM`, `AVG`, `GROUP BY`, `HAVING`; explain **WHERE vs HAVING** in English.
- [ ] **S2-03 [P0] JOINs:** Write INNER/LEFT JOIN examples, explain NULL and unmatched rows; diagnose a duplicated total from a one-to-many JOIN.
- [ ] **S2-04 [P0] CTE and subqueries:** Solve one multi-step retail aggregation with both a CTE and a subquery; compare readability.
- [ ] **S2-05 [P0] Window functions:** Independently write `ROW_NUMBER()`, `RANK()`, `DENSE_RANK()`, and `LAG()` examples, including ties.
- [ ] **S2-06 [P0] Revenue query:** On an offline toy dataset with explicit paid/cancelled/refunded statuses, compute a chosen sample business revenue definition and verify by hand. Do **not** pass it off as the approved M01 definition without checking the metric dictionary.
- [ ] **S2-07 [P0] Month-over-month:** Compute previous/current revenue, delta and % growth with a zero-denominator rule and explicit Asia/Singapore month boundaries.
- [ ] **S2-08 [P0] Data modeling:** Draw a toy ERD for customer/order/order_item/product/store, identify PK/FK/cardinality and describe normalization vs analytical star schema.
- [ ] **S2-09 [P0] Duplicates & NULLs:** Find duplicate business keys and missing values, explain `COUNT(*)` vs `COUNT(col)` vs `COUNT(DISTINCT col)`.
- [ ] **S2-10 [P1] Indexes:** Explain B-tree index, why some filters need indexes, `EXPLAIN` plans and the cost of too many indexes; no invented performance gains.
- [ ] **S2-11 [P1] Transactions:** Explain ACID, commit/rollback and isolation with a basic transfer or multi-step load example; differentiate transactional consistency from business correctness.
- [ ] **S2-12 [P0] Live coding:** Complete 5 SQL problems (easy 2, medium 3) without copying solutions; record query, expected result, actual result, and a brief English explanation.

**Interview practice:** “How can a JOIN double-count revenue?” “How would you find the top three customers by spend?” “Why is MoM % invalid when the previous month is zero?”

**S2 evidence:** SQL scripts and small independent fixtures with expected result tables, ERD, query explanations. SQL code against QueryPilot governed schemas waits for Full Development GO.

---

## S3 — Python Data Engineering + ETL/ELT + pandas

- [ ] **S3-01 [P0] Core Python structures:** List/tuple/set/dict, slicing, list comprehensions, iteration and mutability; solve 3 small coding tasks.
- [ ] **S3-02 [P0] pandas:** Read a toy CSV, inspect `dtypes`, `isna`, `groupby`, `merge`, sort and export; explain differences from SQL.
- [ ] **S3-03 [P0] Data cleaning:** Handle nulls, duplicates, invalid dates, wrong currency types and negative values based on explicit rules; preserve rejected rows.
- [ ] **S3-04 [P0] ETL vs ELT:** Draw a source → extract → validate → transform → load diagram; explain batch vs streaming and why this MVP starts batch-oriented.
- [ ] **S3-05 [P0] Idempotency:** Build a **separate offline toy script** where reprocessing the same batch does not duplicate totals; demonstrate rerun result.
- [ ] **S3-06 [P0] Data quality:** Define and test schema, uniqueness, referential integrity, amount reconciliation and completeness checks; log real failures.
- [ ] **S3-07 [P1] Traceability:** Record source version, batch ID, row counts, rejects, start/end time and a deterministic output checksum without secrets.
- [ ] **S3-08 [P1] Scale/complexity:** Explain memory-safe chunking, time complexity `O(n)`, and when SQL aggregation is preferable to loading a large fact table into pandas.
- [ ] **S3-09 [P0] Practical interview:** Solve two pandas coding cases and one scenario: “The daily ETL job accidentally loads yesterday's orders twice—what do you do?”

**Project implementation of synthetic data pipelines requires a separate approved Development GO.** Toy offline learning tasks may proceed now.

---

## S4 — Backend + Database Authorization + Security (design study now; implementation later)

- [ ] **S4-01 [P0] REST/Pydantic:** Explain HTTP methods, request/response schemas, validation, idempotency and error codes.
- [ ] **S4-02 [P0] AuthN vs AuthZ:** Explain authentication, RBAC, store scope, deny by default, and why `role="admin"` in request JSON cannot be trusted.
- [ ] **S4-03 [P0] SQL Injection:** Describe attack patterns and why parameterization + allowlisted operations + read-only privileges provide distinct protections.
- [ ] **S4-04 [P0] Design review:** Read [PostgreSQL Authorization ADR](../phase-1/26_POSTGRESQL_AUTHORIZATION_ADR_CANDIDATE.md) and explain independent DB principal binding and restricted routines in Chinese and simple English.
- [ ] **S4-05 [P0] Identity review:** Read [Identity & Session ADR](../phase-1/35_IDENTITY_SESSION_TRUSTED_APPROVAL_ADR_V1_0.md); explain session expiry, CSRF, revocation, dual approval and fail-closed recovery.
- [ ] **S4-06 [P1] Transactions and concurrency:** Describe a race between approval revocation and response handoff; explain why a fresh authorization check is necessary.
- [ ] **S4-07 [P1] Tests and safe logs:** Write toy tests for allow/deny logic (not actual security sign-off); explain unit vs integration vs authorization negative tests.
- [ ] **S4-08 [P0] Interview:** Answer “How do you make a Text-to-SQL application safe?” without saying an LLM is itself a trusted authorization system.

**Not permission to implement production auth, DB roles, migrations or SQL execution before the full gate.**

---

## S5 — AI Engineering (LLM, Dify/IntentAdapter, Evaluation)

- [ ] **S5-01 [P0] LLM foundations:** Explain token, prompt, hallucination, temperature and limitations without claiming deterministic correctness from a generative model.
- [ ] **S5-02 [P0] Structured output:** Write a toy JSON Schema for intent, metric, period, filters and clarification; reject invalid or unauthorized fields.
- [ ] **S5-03 [P0] Planner vs executor:** Draw question → validated intent → policy authorization → bounded query plan → data → deterministic explanation. The LLM does **not** directly execute arbitrary SQL.
- [ ] **S5-04 [P0] AI evaluation:** Define independent golden answers, intent accuracy, unsupported/ambiguous cases, adversarial cases, failure modes and reproducible run manifests.
- [ ] **S5-05 [P1] Prompt injection:** Explain direct vs indirect injection and safe handling of untrusted instructions; give two examples.
- [ ] **S5-06 [P1] RAG comparison:** Explain what RAG is and **why QueryPilot does not automatically need RAG** for structured SQL analytics.
- [ ] **S5-07 [P1] Cost/latency:** Explain tokens, per-request cost, timeouts, model/provider fallback and why estimates ≠ measured benchmark results.
- [ ] **S5-08 [P0] Interview:** Answer “Why not let the LLM execute SQL?” and “How would you evaluate a Text-to-SQL system?” using real design facts and labeling unexecuted tests.

**Real model/data connections follow the approved IntentAdapter ADR and trusted execution gate.**

---

## S6 — Frontend + DevOps + Portfolio Delivery

- [ ] **S6-01 [P1] React:** Explain state, props, component rendering, async requests, loading/empty/error and 403 vs 503 UI handling.
- [ ] **S6-02 [P1] Visualization:** Choose line/bar/table intentionally; avoid misleading axes, double-counted data and unsupported causal claims.
- [ ] **S6-03 [P0] Git discipline:** Explain PR, review, rebasing/merging, conflict resolution, CI and why an open Draft PR is not in `main`.
- [ ] **S6-04 [P1] Docker:** Explain image vs container, environment variables and minimal local reproducibility without publishing secrets.
- [ ] **S6-05 [P0] Testing layers:** Distinguish unit, integration, end-to-end, performance and security negative tests; attach real evidence for executed checks.
- [ ] **S6-06 [P0] Portfolio README:** Publish only **true** features, architecture, your personal contribution, limitations, setup and test evidence.
- [ ] **S6-07 [P0] English project demo:** Give a 2-minute walkthrough: problem → architecture → your decisions → validation → limitation → next step.
- [ ] **S6-08 [P1] Debugging interview:** Explain a real bug from reproduction through root cause to regression test. Do not fabricate bugs or metrics.

---

## Interview readiness gate / 面试准备完成条件（跨阶段）

### Junior Data Engineer — Must-pass / 优先
- [ ] Independently solve 5 medium SQL problems including JOIN + WINDOW and explain output.
- [ ] Independently solve 2 Python coding tasks and 2 pandas data-cleaning tasks.
- [ ] Explain ETL vs ELT, idempotency, duplicate ingestion, null handling, PK/FK and batch retries.
- [ ] Trace QueryPilot's real backend code, tests and CI without AI reading the answer aloud.
- [ ] Answer at least 10 random SQL/Python/DE questions in concise English with corrections.

### Data Analyst / BI Analyst — Parallel readiness
- [ ] Calculate toy Revenue, AOV and MoM with correct definitions, denominators and edge cases.
- [ ] Describe 2 valid visualizations and 2 misleading analytical conclusions to avoid.
- [ ] Explain a business recommendation as evidence-based *contribution*, not unproved causation.
- [ ] Describe a pandas or SQL analysis with documented data limitations.

### Junior AI Application Engineer — Stretch readiness
- [ ] Explain typed tool calling, trusted authorization and prompt-injection boundaries.
- [ ] Show a reproducible evaluation plan with golden answers, unsupported intent and failure classes.
- [ ] Explain how Dify fits as an adapter rather than a database security authority.
- [ ] Demonstrate *implemented* AI results only after real test evidence exists.

### Behavioural & portfolio interview / HR 与项目面试
- [ ] 60–90 sec English introduction: education, skills, target role and concrete projects.
- [ ] STAR answer: difficult technical problem **personally resolved**.
- [ ] STAR answer: teamwork disagreement or prioritization decision.
- [ ] Explain QueryPilot AI: goal, current delivered scope, selected stack, data protection and honest limitations.
- [ ] Explain your churn project (Random Forest/XGBoost/linear baseline) without inventing scores.
- [ ] Explain your IDS human-feedback work, distinguishing design from measured model results.
- [ ] Tailor one resume version for Data Engineer and one for Data Analyst / AI entry roles.

---

## Next 5 actions / 现在首先完成

- [ ] **NOW-01:** `git fetch origin` → switch to `feat/s1-foundation-safe-start`, show exact `git branch --show-current` and `git status`.
- [ ] **NOW-02:** Set up Python env, run `pytest` locally, paste the actual test summary (including any errors).
- [ ] **NOW-03:** Explain `GET /healthz` vs `POST /v1/analytics/query`, HTTP 200 vs 503, and why no SQL/LLM is invoked.
- [ ] **NOW-04:** Independently write the offline `Decimal` revenue delta + MoM percentage scratch exercise with 3 tests.
- [ ] **NOW-05:** Practice two spoken/written English answers: “What is FastAPI?” and “WHERE vs HAVING?”. Record what you could not explain.

Suggested session cadence / 每次学习: 15m concept → 35m self-written exercise → 20m testing/debug → 10m interview answer → 5m evidence log. These are planning blocks, not asynchronous work commitments.

---

## Learning evidence log / 学习证据记录（每次更新追加）

| Date SGT | Task ID | Personal work / 亲自完成 | Evidence (local path/commit/test result) | English answer/topic | Mastery 0–4 | Reviewed by |
|---|---|---|---|---|---|---|
| — | — | Not yet evidenced / 尚未提交个人学习成果 | — | — | 0 | — |

**Mark completion only once evidence exists.** If learning work is kept in an untracked scratch area, log the expected/actual output; do not commit credentials or real customer data. The AI may write explanations and review comments but cannot award itself human independent security sign-off.

## Project evidence baseline (NOT learner completion) / 现有项目证据（非学习完成）
- [S1 Draft PR #10](https://github.com/LCK0629/dify_quertPilot/pull/10): 7 changed files, 9 existing offline test cases, workflow success at last recorded check; code only on feature branch and not yet merged to `main`.
- [Owner design direction + limited foundation authorization](../phase-1/36_OWNER_DESIGN_APPROVAL_LIMITED_START_2026_11_28.md); [execution and role tracking board](../phase-1/28_DECISION_CLOSURE_EXECUTION_BOARD.md).
- **Never** treat approval documents, AI-generated source files or S1 stub CI as proof of production DB, LLM, React, authorization or passed security integration tests.

# QueryPilot AI

**A Secure, Evidence-Based Retail Analytics Workbench**  
**安全、可验证、面向零售业务的 AI 数据分析工作平台**

## Current execution strategy — Portfolio-First Lean MVP (2026-12-08)

**Goal:** Build a **working, testable, explainable end-to-end Data / AI Engineering portfolio** with PostgreSQL, Python, FastAPI, a constrained AI adapter and React — rather than implementing an enterprise production system before the first demo.

**Why the approach changed:** The previous 39-table physical design, 16-object security registry and extensive approval/audit architecture remain valuable **future-state reference architecture**, but implementing every enterprise control immediately would over-engineer a solo portfolio and delay observable engineering results. **No prior architecture file or approval was deleted or silently overwritten.**

- [**Decision 40 — Portfolio-First Lean MVP execution, rationale, retained architecture and milestone gates**](docs/phase-1/40_PORTFOLIO_FIRST_LEAN_MVP_EXECUTION_DECISION_2026_12_08.md) — current execution-priority authority.
- [**Decision 39 — Owner-approved isolated Local PostgreSQL Prototype GO**](docs/phase-1/39_OWNER_LOCAL_POSTGRESQL_PROTOTYPE_GO_2026_12_03.md) — permits only local, fictional schema/SQL/testing.
- [**Draft DB-01 Pull Request #12**](https://github.com/LCK0629/dify_quertPilot/pull/12) and [**DB-01 execution tracker #13**](https://github.com/LCK0629/dify_quertPilot/issues/13) — prototype source authored; actual local PostgreSQL test results are **not yet verified**.
- [DB-01 Windows localhost setup and reproducible test commands](https://github.com/LCK0629/dify_quertPilot/blob/feat/db01-local-postgres-prototype/prototypes/postgresql/db01/README.md).

**Immediate next task:** Set up PostgreSQL 17 on a verified localhost-only instance, create only the disposable `qp_local_prototype` database, run `01_schema.sql`, `02_seed_fictional.sql` and `03_assert_local.sql`, then record **actual** PASS/FAIL evidence. Last local Codex report found no server or `psql`; installation was not approved at that time.

**Safety gate:** Full Development GO remains **NO-GO**. The prototype is not authorized for real data, external/public database connections, authenticated FastAPI analytics, Dify/LLM-to-database access or unapproved privilege changes. Existing approved M01–M09, OD-01–07 and Role & Permission Matrix are unchanged.

## Historical planning and architecture log (preserved)

The records below are retained for design provenance. **Earlier "no code" or "NO-GO" statements describe their own historical dates; later scope-limited Owner decisions (Docs 36, 39 and 40) take precedence for permitted local engineering work.** This does not issue a full security or release approval.

> **Status / 状态:** Phase 1 – Pre-Development Planning. MVP, metric, database design and development readiness plan baselines and seven OD policy decisions and role/permission design approved; architecture direction approved with conditions. **Development NO-GO.**
>
> MVP、指标、数据库设计及开发准备计划基线已批准，系统架构方向附条件批准；七项 OD 政策及角色权限设计已批准；完整 PRD、安全注册表、数据库授权及开发准入仍待审核。

## November 27, 2026 — Decision Closure Follow-up

- [Current verified status and next blockers](docs/phase-1/27_STATUS_2026_11_27.md)
- [Security Registry Data Model v1.0 — Review Notes](docs/phase-1/25_SECURITY_REGISTRY_REVIEW_NOTES.md) — **review draft, not approved**.
- [Formal Security Registry Security Review — For Approval](docs/phase-1/29_SECURITY_REGISTRY_SECURITY_REVIEW_FOR_APPROVAL.md) — **v1.1 review direction approved (5/5 RV decisions)**; targeted design revisions authorized; registry not approved.
- [PostgreSQL Nonforgeable Authorization ADR — Candidate](docs/phase-1/26_POSTGRESQL_AUTHORIZATION_ADR_CANDIDATE.md) — **proposal only; no selected implementation**.

Owner approvals QP-APR-007 (OD-01–OD-07) and QP-APR-008 (role/permission) are recorded. The 15-object registry, database execution-identity binding, AI provider ADR, full PRD v1.1 and Development GO still require separate decisions and evidence. **No code, DDL, data generation, deployment or implementation tests are authorized.**

## Project vision / 项目目标

Enable retail business users to ask questions in everyday language, obtain safe and reproducible PostgreSQL query results, and inspect evidence-grounded analytics.

让零售业务用户通过自然语言查询 PostgreSQL 数据库，获得安全、可复核且有数据依据的分析结果。

**Core scenario / 核心场景:** “Why did our revenue decrease last month?”  
The MVP will investigate numerical contributions and show supporting calculations, **not claim unproven causal explanations**.

## Planned technology / 拟采用技术

- **Database:** PostgreSQL
- **Backend / Query Governance:** Python + FastAPI
- **AI interpretation:** LLM, with Dify vs direct API integration still under review
- **Frontend:** React
- **Version control:** GitHub

## Historical product decision update / 历史产品决策（2026-11-23）

The project owner **approved five MVP product recommendations** (NovaMart/SGD/Singapore time, demo revenue policy, sales-focused MVP, English-first questions, and structured-intent → governed SQL principle). This is **not** approval of PRD v1 in full, detailed metric contracts, the Dify implementation choice, security architecture, or the Phase 1 development gate.

项目负责人已批准五项 MVP 产品方向，但**尚未批准** PRD v1 全文、详细指标合同、Dify 最终选型、安全架构或开发准入。系统尚未开始开发。

- [PRD v1.0 Draft / 新版需求草案](docs/phase-1/09_PRD_V1_0_DRAFT.md)
- [Metric Definition Review / 指标审核](docs/phase-1/10_METRIC_DEFINITION_REVIEW.md)
- [Product Decision Record / 产品决策日志](docs/phase-1/11_PRODUCT_DECISION_RECORD.md)

## Current approval update / 当前审批状态（2026-11-26）

- [Architecture v1.1](docs/phase-1/12_SYSTEM_ARCHITECTURE_SECURITY_DESIGN_V1_1.md) — [conditional approval](docs/phase-1/13_ARCHITECTURE_APPROVAL_RECORD.md).
- [Conceptual ERD & Data Model v1.0](docs/phase-1/14_CONCEPTUAL_ERD_DATA_MODEL_V1_0.md) — approved baseline.
- [Physical Database Design v1.0](docs/phase-1/15_PHYSICAL_DATABASE_DESIGN_V1_0.md) — approved baseline.
- [Database Design Approval Record](docs/phase-1/16_DATABASE_DESIGN_APPROVAL_RECORD.md) — QP-APR-003/004; OD-01–07 policy decisions subsequently approved under QP-APR-007. GitHub design references summarize the Word candidates.

- [Development Readiness & Implementation Plan v1.0](docs/phase-1/17_DEVELOPMENT_READINESS_IMPLEMENTATION_PLAN_V1_0.md) — [plan approval QP-APR-006](docs/phase-1/18_DEVELOPMENT_READINESS_APPROVAL_RECORD.md). Planning baseline approved; implementation not authorized.

- [Business Metric Dictionary v1.0](docs/phase-1/19_BUSINESS_METRIC_DICTIONARY_V1_0_APPROVED.md) — DEC-BA-001 approved business baseline; tests specified, not executed.
- [OD Decision Resolution v1.0](docs/phase-1/20_OD_DECISION_RESOLUTION_V1_0.md) — seven owner-approved policy dispositions; [approval QP-APR-007](docs/phase-1/21_OD_DECISION_APPROVAL_RECORD.md). Independent verification pending.
- [Database Design v1.1 Change Proposal](docs/phase-1/DB_DESIGN_V1_1_CHANGE_PROPOSAL.md) — proposed security-registry and database authorization amendments; not approved.

- [Role & Permission Matrix v1.0](docs/phase-1/22_ROLE_PERMISSION_MATRIX_V1_0.md) — owner-approved design; [QP-APR-008](docs/phase-1/23_ROLE_PERMISSION_APPROVAL_RECORD.md). Independent verification pending; no actual grants deployed.

- [Security Registry Data Model v1.0](docs/phase-1/24_SECURITY_REGISTRY_DATA_MODEL_V1_0.md) — FOR APPROVAL; separate proposed security schema and versioned authorization data model.

Next: review the security registry, identity/session and nonforgeable database scope binding, reconcile and sign off the PRD, close PRE-01–PRE-10, and obtain a separate Development GO decision. See the current decision index in [00 Start Here](docs/phase-1/00_START_HERE.md).

## Phase 1 planning pack / 第一阶段文件

| Document | Description / 说明 |
|---|---|
| [00 Start Here](docs/phase-1/00_START_HERE.md) | Read this first; approval status and document map / 使用说明及审核状态 |
| [01 Research & User Validation](docs/phase-1/01_RESEARCH_AND_USER_VALIDATION.md) | Market, competitors, personas and validation plan / 市场、竞品、用户研究 |
| [02 PRD v0.1](docs/phase-1/02_PRD_V0_1.md) | Product scope, user stories and acceptance criteria / 产品需求及验收 |
| [03 Metrics & Data Design](docs/phase-1/03_METRICS_AND_DATA_DESIGN.md) | KPI definitions, conceptual data model / 指标定义、概念数据库设计 |
| [04 Architecture & Security](docs/phase-1/04_ARCHITECTURE_SECURITY_ADRS.md) | Proposed architecture and security boundaries / 架构与安全 |
| [05 Evaluation & Test Plan](docs/phase-1/05_EVALUATION_AND_TEST_PLAN.md) | Ground-truth testing and evaluation strategy / 测试评估方案 |
| [06 Roadmap & Backlog](docs/phase-1/06_ROADMAP_BACKLOG_GATE.md) | Dependencies, tasks and development approval gate / 路线图及开发准入 |
| [07 Scenario Catalog](docs/phase-1/07_TEST_SCENARIO_CATALOG.md) | 60 supported, 20 ambiguous/unsupported and 50 security test specifications / 测试场景目录 |

## What is done / 已有资料

Phase 1 **draft documents** and **test specifications** have been prepared. They are **not equivalent to executed tests, approved requirements, a deployed database or working software**.

## Next steps / 下一步

1. Complete user/competitor evidence or explicit risk acceptance and full PRD alignment.
2. Complete independent BA/DB/security reviews of the approved OD and role/permission policies and proposed registry.
3. Execute the approved readiness plan's decision-closure workflow and approve the evaluation specifications; do not begin implementation.
4. Obtain separate development GO before implementation; no executed tests or working database claimed.

---

**Document version:** v0.1 · Initial planning baseline: 2026-11-10. Uploaded documents preserve their original content and draft status.
## Historical Project Owner review disposition — 2026-11-27 (superseded for current review)

[Project Owner disposition — Document 30](docs/phase-1/30_SECURITY_REGISTRY_REVIEW_DISPOSITION_RECORD.md) records QP-DEC-SR-REVIEW-001: **REVISE & RESUBMIT accepted; design-only DB-R01–DB-R06 authorized.** SR-D01–SR-D06 remain unapproved. Issue #1 remains open pending revised registry v1.1 and independent review. QP-APR-009 and QP-APR-DEV-GO-001 remain unissued. **Development NO-GO.**


## Current Security Review v1.1 — 2026-11-27

[Document 31 — QP-DEC-SR-REVIEW-002](docs/phase-1/31_SECURITY_REVIEW_V1_1_APPROVAL_RECORD.md) records Project Owner approval of all five Document 29 v1.1 review decisions (RV-D01–RV-D05). The risk-based review framework and design-only DB-R01–DB-R06 revision scope are approved; SG-01–SG-04 remain open. SR-D01–SR-D06, exact DB identity/authorization choices and individual R01–R04 risk acceptances remain pending. Issue #1 remains open. QP-APR-009 and QP-APR-DEV-GO-001 are unissued. **Registry NOT APPROVED; Development NO-GO.**

Next deliverable: Security Registry Data Model v1.1 — For Approval. Independent Security/DB/BA review of the revised exact candidate precedes any separate registry approval. Approved business metrics, OD policies and role matrix remain unchanged. No implementation or tests executed.

## Registry v1.1 limited design disposition — 2026-11-27

[Document 33 — Limited Design Approval Record](docs/phase-1/33_SECURITY_REGISTRY_V1_1_LIMITED_DESIGN_APPROVAL_RECORD.md) (QP-DEC-SR-REVIEW-003) controls over earlier pending-selection statements: SEL-01–04 approved. Model A (16 logical objects) selected; SR-D02 direction and SR-D06 framework approved within limited scope; T1–T5 design revisions authorized. Final registry schema/interfaces, SR-D03–05, AUTH-D01–07, R01–04 and SG-01–04 remain outstanding. PRE-04 remains open. QP-APR-009 and Development GO remain unissued. Preserve approved business and RPM rules; no implementation or tests authorized.

## Controlling targeted design disposition — 2026-11-27

[Document 34 — Targeted Security Design Approval Record](docs/phase-1/34_TARGETED_SECURITY_DESIGN_APPROVAL_RECORD.md) (QP-DEC-SR-REVIEW-004) records Owner approval of SEC-T1, SEC-T2, AUTH-D01 (Option A selection only), SEC-T3 and SEC-T4 against exact reviewed commit 6dbeb00d30e415ffdaf098f06bbe1ac097681a4e. Earlier pending-selection statements are historical. Immutable binding/terminal retirement, JCS + SHA-256, per-principal restricted PostgreSQL logins, single-process gateway/fresh transaction and global analytics quarantine directions are accepted within limited scope. Exact attacker/trust model, credential/server attestation, routine privileges, handoff/writer exclusivity, durable quarantine/recovery, authenticated dual approvals, T5, AUTH-D02–07, R01–04 and SG-01–04 remain open. Timing parameters provisional. Final SR-D03–05 and registry/interface acceptance remain pending. No QP-APR-009 or Development GO; no implementation or tests authorized.

## Security ADR v1.0 submissions — 2026-11-27

[Document 26 — PostgreSQL Authorization ADR v1.0](docs/phase-1/26_POSTGRESQL_AUTHORIZATION_ADR_CANDIDATE.md) and [Document 35 — Identity, Session & Trusted Approval ADR v1.0](docs/phase-1/35_IDENTITY_SESSION_TRUSTED_APPROVAL_ADR_V1_0.md) are submitted **FOR APPROVAL**, with concrete remaining AUTH and SR-D03–05 recommendations, risk dispositions and acceptance specifications. Model A and Option A selections remain approved; exact contracts, independent DB/Backend/BA/QA reviews and individual R01–04 acceptance are pending. Issues #2/#3 remain open. No QP-APR-009, Development GO or executed tests. Preserve all approved business policies.

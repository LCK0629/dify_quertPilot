# QueryPilot AI — Project Owner Local PostgreSQL Prototype GO

**Record:** QP-DEC-DB-PROTOTYPE-001  
**Date:** 2026-12-03 (Asia/Singapore)  
**Authority:** Project Owner — explicit instruction in current project conversation  
**Decision:** **APPROVED — ISOLATED LOCAL POSTGRESQL PROTOTYPE ONLY**  
**Prior controlling baseline:** `f77956d82eb790d339e3dbaee4f06f1dd0438de4` on `main`.

## 1. Exact Owner authorization

> 作为 QueryPilot AI Project Owner，我批准受限的 Local PostgreSQL Prototype GO：仅允许在隔离的本地 PostgreSQL 环境使用虚构零售数据进行 Schema、SQL 和测试开发，不允许外部数据访问、LLM 连接或未经批准的权限变更。请记录 GitHub 审批并立即开始数据库优先的实际开发。

English meaning: The Owner approves a restricted, isolated **local PostgreSQL** development prototype using fictional retail data only, for schema implementation, SQL analytics and testing. External data access, LLM integration and unapproved privilege or permission changes are not authorized.

## 2. Authorized scope / 允许

- Create an independently named, disposable **local-only PostgreSQL development database**, with loopback-only connections; no public network listener, port forwarding, cloud/shared database or real data.
- Implement a narrow **DB-01 retail schema and SQL prototype** consistent with the approved M01–M09, OD-01–07 and the relevant portions of [Physical Database Design v1.1](37_PHYSICAL_DATABASE_DESIGN_V1_1_FINAL_REVIEW.md), explicitly identifying simplifications; do not claim this prototype equals the full 39-table design.
- Populate only deterministic **fictional** test fixtures; demonstrate correct completed sales vs confirmed refunds, refunds recognized at confirmation date, exact cents, missing/complete coverage distinction and no sale/refund join fanout.
- Write local PostgreSQL test scripts that include independent expected numerical assertions and negative constraint checks. Retain exact evidence, errors and limitations. A test is PASSED only when actually run successfully on an isolated local PostgreSQL instance.
- Prepare code on a feature branch and open a Draft Pull Request for DB/BA/QA review; branch publication to GitHub is for **source code**, never production data or secrets.

## 3. Explicitly not authorized / 禁止

- No external, customer or production database/data connections, network-hosted or public PostgreSQL, live credentials, public deployment, third-party DB services or remote business data access.
- No LLM/Dify integration, FastAPI data-query endpoint, React/BI real data feature, model tools executing SQL, or automated arbitrary SQL execution.
- No `CREATE ROLE`, `GRANT`, `REVOKE`, changes to security registry/protected database authorization or unapproved user privilege alterations. A disposable prototype database's ordinary table-owner DDL is **not** the selected PostgreSQL Option A role implementation.
- No import/generation against the protected future QueryPilot production database; no rollout of a partial schema as if it had satisfied Document 37's complete entity/revision/snapshot and policy requirements.
- No claim of full Development GO (QP-APR-DEV-GO-001), Registry approval (QP-APR-009), Security or QA human sign-off, or production/release acceptance.

## 4. Guardrails and fail-fast behavior

- Preserve M01–M09, MR-01–10, OD-01–07, Role & Permission Matrix, 16-object Registry Model A and PostgreSQL Authorization Option A as the **design baseline**, unchanged by this prototype.
- The prototype is **not** a trusted authorization boundary. Use only its own fictional samples and never connect it to an API/LLM or accept users as runtime principals.
- Publish exact local start, seed and validation commands; require the operator to confirm database name **`qp_local_prototype`** before any DDL or test-run cleanup. Fail if database identity differs. Never add an automated external connection option.
- Surface unresolved design items clearly (manifest, historical labels, canonical security policy, approvals, query-window limit); distinguish numeric demonstration from actual coverage assurance.

## 5. Evidence / approval gates

**Milestone DB-01:** one reviewed isolated PostgreSQL schema prototype + deterministic fictional fixture + SQL M01–M04 and initial comparison + executable tests, reproducible locally with versioned source.

**QA:** crosswalk to QA-PD-01–17 and original T01–11; mark cases not demonstrated, not execute the entire suite prematurely.  
**Security:** validate local-only restrictions and absence of privilege/LLM interfaces.  
**Owner:** separately decide physical design conditions and final GO once documented blockers are closed.

**Gate after this decision:** `LOCAL_DB_PROTOTYPE_GO` only. **Trusted DB / FastAPI / Dify / full Development GO remains NO-GO.** Existing Draft PR #10/#11 are unchanged. Issue #5 remains OPEN until independent review and final physical-design disposition.

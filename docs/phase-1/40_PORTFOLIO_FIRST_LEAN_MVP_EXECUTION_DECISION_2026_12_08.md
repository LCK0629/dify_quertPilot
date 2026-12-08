# QueryPilot AI — Portfolio-First Lean MVP Execution Decision

**Record ID:** QP-DEC-PORTFOLIO-001  
**Date:** 2026-12-08 (Asia/Singapore)  
**Decision authority:** Project Owner's explicit instruction to readjust the delivery approach while retaining previous architecture files  
**Decision:** **APPROVED DIRECTION — PORTFOLIO-FIRST, DATABASE-FIRST, LEAN MVP EXECUTION**  
**Type:** Delivery strategy and scope prioritization; **NOT** a replacement business-metric, security-authorization, physical-model or Full Development GO approval.

## 1. Why this decision was made / Decision rationale

The previous QueryPilot AI architecture considered an enterprise-grade target: a versioned physical database design with 39 proposed tables (including the selected 16-object security registry), nonforgeable PostgreSQL identity binding, signed approvals, immutable snapshots, revocation, audit/recovery guarantees, and broad QA/security gates. Those files contain valuable architecture and threat-modeling work and **will be preserved** as design history, reference material and a possible future expansion baseline.

However, implementing the entire enterprise architecture before showing any working analysis would impose **disproportionate complexity for the current project goal**. It increases development and review overhead, extends time to first working evidence, requires security-operational infrastructure outside a typical solo portfolio project, and creates the risk of many design documents but no reproducible end-to-end result.

**The choice is not "the old architecture was wrong." The choice is "the old architecture is too heavy to implement all at once for a job-search portfolio."**

> **New English rationale:**  
> "We deliberately narrowed the implementation to avoid premature overengineering. QueryPilot AI is an engineering portfolio project intended to demonstrate practical, reproducible skills in PostgreSQL, data modeling, Python ETL, analytical SQL, secure API design, AI integration and testing. The earlier enterprise architecture remains documented as a future-state reference; we are now prioritizing a small, working vertical slice that can be tested, explained and demonstrated in technical interviews. This is a delivery-scope decision, not a claim that security controls are unnecessary or already implemented."

**The primary purpose / success criterion:** Create a **working, testable, explainable and maintainable end-to-end Data / AI Engineering portfolio**, not an enterprise-grade production platform or a generic chatbot/e-commerce website.

## 2. Architecture strategy — retain both, do not overwrite history

| Layer | Earlier architecture (retained) | Lean portfolio execution approach | Boundary |
|---|---|---|---|
| Data model | Full business/governance/security physical design v1.1, 39 proposed tables, immutable revisions | Start with DB-01's 11 isolated toy tables + exact SQL tests; expand only when a concrete vertical-slice requirement demands it | The 11-table prototype is **not** a substitute for the 39-table trusted design |
| Data quality | Independent signed manifests, coverage, quarantine, snapshot publication | Demonstrate deterministic fictional fixture controls, missing-vs-zero behavior, and cent-level reconciliation first | A toy fixture cannot prove actual source completeness or historical snapshot integrity |
| Business logic | Approved M01–M09, MR-01–10, OD-01–07 | Prioritize M01–M04 and the "Why did revenue decrease?" contribution calculation, then complete supported metric contracts | **Do not change** approved formulas or rules for convenience |
| Security | 16-object Model A, PostgreSQL Option A, trusted approvals, revocation/audit | **Do not implement or simulate unapproved permission grants as real security.** Keep isolated local toy SQL separate from a future trusted data-access path | No LLM / API querying prototype tables until separate authorized design + tests + Full GO |
| Backend and AI | Modular FastAPI monolith, intent adapter, Dify or direct LLM option, governed SQL | After a later explicit authorization, add a small fixed-intent read-only analytics API and constrained AI adapter; no arbitrary SQL | Current approval does **not** authorize these live data connections |
| Frontend | Shared React analyst interface, evidence panel, 6-role access | After later authorization, prioritize one genuinely useful revenue-analysis screen | No claim of production access control or real customer data |
| Documentation | Full architecture review, ADRs, security threats, QA catalogs | Keep old files unchanged; add short implementation notes, meaningful tests, reproducible run steps, and one demo-oriented README | A design document alone is not test evidence |

**Previous artifacts stay in Git history and at their existing paths**: [Architecture v1.1](12_SYSTEM_ARCHITECTURE_SECURITY_DESIGN_V1_1.md), [Physical DB v1.0](15_PHYSICAL_DATABASE_DESIGN_V1_0.md), [Metric Dictionary approved](19_BUSINESS_METRIC_DICTIONARY_V1_0_APPROVED.md), [Role & Permission Matrix](22_ROLE_PERMISSION_MATRIX_V1_0.md), [PostgreSQL Authorization ADR](26_POSTGRESQL_AUTHORIZATION_ADR_CANDIDATE.md), [Registry Model A v1.1](32_SECURITY_REGISTRY_DATA_MODEL_V1_1.md), [Identity ADR](35_IDENTITY_SESSION_TRUSTED_APPROVAL_ADR_V1_0.md), [Physical DB v1.1 review](37_PHYSICAL_DATABASE_DESIGN_V1_1_FINAL_REVIEW.md), [Targeted Security Review](38_PHYSICAL_DATABASE_DESIGN_V1_1_SECURITY_REVIEW.md), and [QA acceptance review](QA_PHYSICAL_DATABASE_V1_1_ACCEPTANCE_REVIEW.md).

Prior approvals and unresolved security conditions are **not revoked, silently simplified into unsafe defaults, or marked closed** by this prioritization decision. Earlier plans remain historical baseline documents. **This document supersedes only the implementation *order*, workload allocation and portfolio success criteria**, not the approved business and security contracts.

## 3. Lean MVP user story / Portfolio vertical slice

**Primary question:** "Why did our revenue decrease last month?"

A complete portfolio demonstration should eventually show, using fictional NovaMart data in SGD and Asia/Singapore business-time semantics:

1. The database stores fictional completed sales, order lines, discounts, confirmed refunds and reversals at correct business grain.
2. A repeatable data-loading/validation process identifies duplicates, incorrect event relations, missing expected feeds and inconsistent totals.
3. SQL calculates approved M01–M04, then matching-period M08 and M09 store/category contribution arithmetic, **without double-counting sales from multiple refunds**.
4. A scoped application (only after security GO) returns typed approved analysis results with provenance, completeness state and no untrusted SQL execution.
5. A constrained AI adapter (only after separate approval) interprets a business question into an allowlisted request; the server controls SQL and refuses unsupported/unauthorized requests.
6. A simple React interface (only after approval) presents KPI change, store/category drivers, evidence/coverage and transparent limitations.
7. Golden tests demonstrate complete-zero vs `insufficient_data`, refund timing, category-at-sale, reconciliation and rejection behavior. The product states **numerical contributions, not unsupported causality**.

**Explicit exclusions for MVP:** checkout, payments, customer accounts, POS CRUD, inventory/profit forecasting, arbitrary NL-to-SQL, public deployment, real commercial/PII data, unsupported unrestricted permissions and full enterprise operations. Dify is a possible adapter, not the initial database prerequisite; tool selection remains tracked in Issue #6.

## 4. Updated execution sequence, concrete evidence and gates

| Order | Deliverable / Owner | Acceptance evidence (not aspirational documentation) | Authorization |
|---|---|---|---|
| **DB-01 NOW** | **Database Engineer + QA:** isolated PostgreSQL setup; `01_schema.sql`, fictional seed, `03_assert_local.sql` | PostgreSQL server/version/listener evidence; real psql output; Sep M04 S$150, Oct M04 S$90 on current fictional fixture; negatives verified; no claim of results before execution | **Authorized** by [Local PostgreSQL GO, Doc 39](39_OWNER_LOCAL_POSTGRESQL_PROTOTYPE_GO_2026_12_03.md) |
| DB-02 NEXT | DB + Data Engineer: review actual SQL failures; validate relationships and coverage; expand only necessary local fixtures | Repeatable clean setup, exact cent calculations, failure and rerun evidence, reviewed SQL diff | Limit actions to Doc 39; request additional Owner scope if new ETL/runtime actions exceed it |
| DE-01 PLANNED | Data Engineer: reproducible Python data generation and ingestion pipeline, typed data validation | Run artifacts, source/control reconciliation, idempotency and invalid-row tests | **Not yet authorized beyond Doc 39's schema/SQL/testing scope** |
| SQL-02 PLANNED | DB + BA + QA: implement all *in-scope* approved metric queries and revenue decline contribution | Independent golden SQL oracles, no fanout, gap/negative/reversal examples, explainable query plans | Extend approval as needed |
| API-01 GATED | Backend + Security: authenticated, approved fixed-query FastAPI path | Independent DB login/scope enforcement, deny probes, audit and redaction; no model SQL authority | **Full Development GO required** |
| AI-01 GATED | AI Engineer: limited intent adapter; evaluate known/ambiguous/adversarial prompts | Measured correct intent, refusal, safe outputs, no DB credentials to LLM | **Separate architecture/security approval + Full GO** |
| UI-01 GATED | Frontend + QA: focused revenue-workbench screen | Demonstrable approved and insufficient-data scenarios; screenshot/video and accessible flows | **Approved access path required** |
| PORTFOLIO DONE | Owner + QA: README, short architecture diagram, demo, test evidence, lessons and interview explanation | Another developer can reproduce tests, see actual failures/successes, distinguish implemented vs planned | Release/public access requires its own decisions |

**Minimum current checkpoint:** complete **DB-01 actual local execution** before drafting additional broad planning artifacts. Current Draft PR #12 contains DB-01 source; [Issue #13](https://github.com/LCK0629/dify_quertPilot/issues/13) tracks execution. At the time of this record the user's Codex report confirmed PostgreSQL server was not installed, UAC installation was declined, and **no PostgreSQL SQL tests executed**. Do not imply the database is operational until real results arrive.

## 5. Lightweight delivery process — build / prove / explain

For each development task, allocate roughly **80% of effort to working software + verification** and **20% to contextual learning, English interview practice and concise documentation**:

- **Build:** small branch/PR, scoped code change, explicit inputs/outputs.
- **Prove:** real repeatable test, error logs, correct expected-value reconciliation, clear "NOT RUN" when execution is absent.
- **Explain:** one short note on why the design was chosen and 1–2 genuine English interview answers rooted in code actually run.
- **Next:** advance one testable vertical slice, not a new multi-role approval cycle for every harmless local-only code edit. Escalate only when scope, business semantics, user data exposure or trusted security boundaries change.

Use a small number of role responsibilities even if one person/AI assistant fills multiple roles: Owner/PM chooses scope; DB/Data Engineer implements; BA checks metric semantics; QA independently specifies expected behavior; Security reviews boundaries when they are actually crossed. **AI-authored outputs are not independent human approvals**.

## 6. Risks intentionally retained and not waived

1. Prototype data accuracy is not production ingestion correctness; synthetic complete controls do not establish independent real-world feed completeness.
2. The toy `qp_proto` schema does not enforce the approved 16-object Registry, full historical immutability or production-grade authorization.
3. Giving an AI-generated SQL statement unrestricted execution remains prohibited, even in a portfolio.
4. A fast MVP must not overstate a working feature. The GitHub README must separate **DONE + VERIFIED**, **SOURCE CREATED / NOT YET RUN**, **PLANNED**, and **BLOCKED BY GATE**.
5. Full trusted DB/API/Dify/React data path remains **NO-GO** under [Issue #9](https://github.com/LCK0629/dify_quertPilot/issues/9). Prior approved scope-limited work (Doc 36 foundation and Doc 39 local prototype) remains permissible.

## 7. Decision and next action

**Decision:** Retain the existing enterprise architecture files unchanged; adopt this document as the **current execution-priority and portfolio-delivery strategy**. Avoid premature overengineering; prioritize a real PostgreSQL test result, then incrementally develop a narrow end-to-end analysis feature under the relevant approvals.

**Next accountable action:** Database Engineer / local operator installs PostgreSQL 17 in a controlled localhost-only environment after appropriate OS approval, verifies `qp_local_prototype` and executes DB-01 SQL assertions; QA reviews actual outcomes. Do not open another high-level architecture redesign before these results are available.

**How to describe this in interviews:**
> "I initially designed a broader security-aware analytics architecture. I then reduced the implementation scope to avoid overengineering a portfolio project, while preserving the original architecture as a future-state design. I prioritized PostgreSQL data modeling, reliable revenue calculations and reproducible tests before integrating the API and LLM. The goal was to demonstrate real engineering trade-offs and working evidence rather than documentation alone."

**Status:** Delivery strategy adopted by Owner. **No new broad implementation authorization or passing tests inferred.**

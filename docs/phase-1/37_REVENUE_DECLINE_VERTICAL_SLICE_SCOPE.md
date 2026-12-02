# QueryPilot AI — Revenue Decline Investigation Vertical Slice

**Version:** 0.1 · **Status:** Execution scope / independent design review required · **Date:** 2026-12-02  
**Product direction:** Prioritize trusted, evidence-based retail decline analysis **instead of building a general merchant operations website**. This is a scoped priority/handoff, not a replacement for the Owner-approved PRD, M01–M09, OD-01–07, Role & Permission Matrix, Registry Model A, or security ADRs.  
**Development gate:** Existing S1 fail-closed API foundation only; **Full Development GO not issued**. Standalone numeric reference/test artifacts are allowed as *offline design/evaluation evidence*. No SQL/LLM/database/identity/business endpoint implementation, seed/ingestion, or service deployment is authorized by this document.

## 1. Outcome — the first real user question

> "Why did our net merchandise revenue decrease last month?"

**Expected P0 analytical outcome (when authorized and implemented):** determine two fully completed local Singapore calendar months; authorize requested identity, M04/M08/M09 operations and explicit store scope; verify same approved metric/snapshot/version and complete source coverage; reconcile M04 = M01 − M02 − M03; reconcile independent store/category changes to the total; show exact SGD delta, conditional percentage, evidence/as-of, and a **non-causal** explanation of which dimensions contributed negatively or positively. If input is ambiguous, unauthorized, incomplete/stale, or unreconciled, fail closed/clarify.

**Do NOT build for MVP:** checkout, payment, POS, stock management, membership, marketing campaign CRUD, demand forecasting, financial profit/margins without costs, arbitrary generated SQL, customer PII exports, or unsupported root-cause attribution.

## 2. Source-of-truth guardrails (unchanged)

- [19 Metric Dictionary](19_BUSINESS_METRIC_DICTIONARY_V1_0_APPROVED.md): M01 gross, M02 discounts, M03 signed confirmed refunds on their own event dates, **M04=M01−M02−M03**, M08 absolute and percentage change (only if prior >0), M09 category contributions; negative net and genuine zero are permitted only with complete coverage.
- [20 OD Decisions](20_OD_DECISION_RESOLUTION_V1_0.md) / [21 Owner Approval](21_OD_DECISION_APPROVAL_RECORD.md): OD-03 completeness/FINAL, OD-05 snapshot publication, OD-06 fixed store + category contributions; each dimension independently reconciles. OD-07 prior real SGT calendar month, no silent fixture-month substitution, 06:00 publication deadline.
- [22 Role & Permission Matrix](22_ROLE_PERMISSION_MATRIX_V1_0.md) / [23 Approval](23_ROLE_PERMISSION_APPROVAL_RECORD.md): M04-only users cannot see M01/02/03 bridge components; M09 diagnosis requires M09 + M04 + diagnose rights, effective current store scope and approved outputs. Explicit unauthorized store request denies, not silently narrowed.
- [26 Postgres Authorization ADR](26_POSTGRESQL_AUTHORIZATION_ADR_CANDIDATE.md), [35 Identity ADR](35_IDENTITY_SESSION_TRUSTED_APPROVAL_ADR_V1_0.md), [36 limited owner start](36_OWNER_DESIGN_APPROVAL_LIMITED_START_2026_11_28.md): safety and identity design direction approved as proposals; actual independent reviews, privilege contracts, implementation and security tests are outstanding.

## 3. Capability slice / 功能切片

| Layer | Deliverable | Review gate |
|---|---|---|
| A — Arithmetic proof (NOW) | Offline stdlib Python [reference prototype](../../prototypes/revenue_reference/README.md): M04/M08/M09, exact-cent aggregation and independent reconciliations, fail-closed fixture checks, toy tests. | Unit tests on standalone fictitious aggregates; **not production**, no data access |
| B — Data contract (design-only NOW) | Dataset/source event grains, as-of/coverage metadata, metric-version and scope/permission preconditions; mapping from canonical business events to aggregates. | BA+DB+Security independent review and accepted data contract |
| C — Governed PostgreSQL execution (AFTER FULL GO) | Authenticated principal-specific DB access, fixed approved metric operations, snapshot/coverage checks, parameter binding, sanitized evidence; no arbitrary SQL. | Signed security & DB approval, actual negative tests |
| D — IntentAdapter (AFTER FULL GO) | Typed natural-language intent, clarifications, permitted metric/query plan, independent golden evaluation. | Solution/AI/Security ADR choice, independently witnessed evaluation |
| E — UI evidence (AFTER FULL GO) | Ask question → metric comparison → store/category delta → provenance + warnings; correct empty/error/403/503 states. | BA acceptance, auth boundary, end-to-end test evidence |

## 4. P0 response contract — FOR REVIEW, not implemented

**Successful response only when fully authorized + validated:** requested question/period; `M04` net prior/current; delta and M08 percentage (N/A if nonpositive baseline); signed changes by **permitted** category and store; immutable same-snapshot/source-as-of/version; explicit fiscal currency and timezone; coverage and freshness outcome; sanitized evidence reference; deterministic limitation text ("Numerical contribution, not proof of cause").

**Reject or clarify cases:** vague period requiring clarification; explicit unauthorized store; M04 without diagnosis grant asking for breakdown; missing/stale source; partial month; zero/negative prior baseline percentage; refund-only negative month (valid, not clipped); mismatched period snapshot, metric version or scope; category or store total mismatch; inferred profit without cost data. Percentage N/A may still allow validated absolute changes.

**Important:** An API **must not** accept a caller-supplied 'authorized scope' hash as security evidence. It must derive rights and scope from the authenticated and current protected authorization system. The offline reference's `scope_fingerprint` is only a consistency precondition for a synthetic fixture.

## 5. Acceptance/evidence matrix / 未来验收规格（未执行）

| ID | Required behavior | Source |
|---|---|---|
| REV-01 | Net is M01−M02−M03 on same authorized period, with confirmed refund timing | M04, T01/T02, MR-02/05 |
| REV-02 | `current−prior` exact; percent only when prior >0 | M08, T07/T09 |
| REV-03 | Category new/old/Unassigned; signed deltas independently reconcile | M09, T07, G-038 |
| REV-04 | Store signed deltas independently reconcile to total | OD-06, G-039 |
| REV-05 | Incomplete/unknown/stale coverage never becomes invented zero | OD-03/07, T10 |
| REV-06 | Refund-only M04 can be negative; never clamped | M04, T03 |
| REV-07 | M04-only/other-store user cannot access hidden components or breakdowns | RPM-01–28, T11 — requires DB/identity security tests later |
| REV-08 | Confirmed refund event attribution is original store/category at sale | MR-05/06 — requires actual authorized event data later |
| REV-09 | Evidence version/as-of/scope and output allowlist reflect trusted gateway | MR-10, ADRs — requires signed proof later |
| REV-10 | Clarifying, unsupported or denied input executes **zero business SQL** | ADRs / golden suite — requires integration testing later |
| REV-11 | Deterministic summary labels contribution, not unproven cause | G-037/G-048 |
| REV-12 | Golden-answer tests check outputs independently; no LLM-supplied truth | [07 Golden Catalog](07_TEST_SCENARIO_CATALOG.md), [#7](https://github.com/LCK0629/dify_quertPilot/issues/7) |

**Offline prototype exercises a subset of numerical checks** (REV-01 arithmetic only, REV-02–06 and synthetic rejection of provenance mismatches). It does **not** prove refund-event recognition/authority, completeness publication, independent security constraints or the P0 response contract.

## 6. Development work queue / 下一步责任

1. **S1 PR #10:** Backend + Security + QA independent review; keep existing 503 analytics endpoint fail-closed; do not merge production-path changes without review.
2. **Issue #2/#3:** Security + DB + Backend independently validate auth/identity ADRs, authorizations, revocation, runtime attestation, trust recovery and future security oracles.
3. **Issue #1/#5:** Security + DB reconcile exact 16-object registry interface and DB v1.1 physical contract, then Owner final gate.
4. **Issue #4/#7:** BA+QA approve narrowed P0 **Revenue Decline Investigation** response schema, M04/M08/M09 goldens and T5 coverage; record review, not claimed test passes.
5. **Issue #6:** Solution Architect + AI Engineer select Dify or direct-LM adapter with constrained typed intent and egress design.
6. **Issue #8/#9:** PM collect genuine user/competitor evidence (or explicitly accepted limitations) and submit evidence-led final Development GO/NO-GO.

## 7. Interview integration / 本次开发对应英文面试

**Q: What makes your project different from a normal retail dashboard?**

> "Our goal is to answer business questions with traceable, permission-controlled analysis rather than display predefined charts. For our first workflow, we are implementing numerical revenue-change reconciliation. At this stage we have an offline Python calculation reference, while database authorization and the LLM query workflow still require implementation and testing."

**Q: How do you calculate month-over-month net revenue change?**

> "We calculate net merchandise revenue using gross sales minus discounts and confirmed refunds, on the approved event dates. Then we subtract the prior month's net revenue from the current month's value. We show percentage change only if the prior value is positive and independently reconcile breakdown totals."

Keep replies strictly accurate to what actually has been executed and reviewed. Passing a toy test is not a customer-data analysis result.

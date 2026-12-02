# Physical Database Design v1.1 — QA Acceptance Criteria Review (Issue #5)

**QA review ID:** QP-QA-PD-REV-001 | **Version:** 1.0 — FOR QA OWNER REVIEW  
**Date:** 2026-12-03 (Asia/Singapore)  
**Scope:** Design-level acceptance/oracle review, **not execution** or final independent-human sign-off.  
**Proposed disposition:** **CONDITIONAL ACCEPTANCE RECOMMENDED — targeted oracle/contract revisions required.**  
**Physical DB implementation:** **NO-GO**; QP-APR-DEV-GO-001 and QP-APR-009 unissued.

## 1. Reviewed baseline and authority

- [Doc 37 Physical Database Design v1.1](37_PHYSICAL_DATABASE_DESIGN_V1_1_FINAL_REVIEW.md), Git blob `9c80f4973cc45f34aecd1fd67ad0e5f1873c6fad` — conditional DB recommendation, 39 proposed physical tables including 16 selected security objects.
- [Doc 38 targeted Security Review](38_PHYSICAL_DATABASE_DESIGN_V1_1_SECURITY_REVIEW.md), Git blob `9c83220bfade35bb7e4a40d5bb6d8f13ca8aa73d` — conditional security recommendation; PD-SEC-08 requests BA/QA field-level oracles.
- [Doc 19 Approved Business Metric Dictionary](19_BUSINESS_METRIC_DICTIONARY_V1_0_APPROVED.md) (M01–M09, MR-01–10), [Doc 20 OD rules](20_OD_DECISION_RESOLUTION_V1_0.md) with [owner approval 21](21_OD_DECISION_APPROVAL_RECORD.md), [Doc 22 RPM](22_ROLE_PERMISSION_MATRIX_V1_0.md) with [owner approval 23](23_ROLE_PERMISSION_APPROVAL_RECORD.md).
- [Doc 26 PostgreSQL ADR](26_POSTGRESQL_AUTHORIZATION_ADR_CANDIDATE.md), [Doc 35 Identity ADR](35_IDENTITY_SESSION_TRUSTED_APPROVAL_ADR_V1_0.md) and [Doc 36 limited Owner design/start record](36_OWNER_DESIGN_APPROVAL_LIMITED_START_2026_11_28.md).
- BA review supplied to QA in project conversation, dated 2026-12-02, **CONDITIONAL ACCEPTANCE RECOMMENDED** with BA-D01–D07; that BA review is *not represented as a committed/Owner-approved GitHub record*. The current text here is prepared with AI assistance for QA ownership and must not be mistaken for a separate human signer's approval.

**Preserve unchanged:** M04 = M01 − M02 − M03; event-date confirmed refunds and signed reversals; original store/category attribution; OD-01–07; RPM component disclosure; the selected 16-object security registry; PostgreSQL Option A. **Do not** create a new source-of-truth metric, grant or entity.

## 2. QA design outcome

| Area | Disposition | Open requirement before final QA design sign-off |
|---|---|---|
| Sale/refund arithmetic | **PASS — specification-level logic** | Pin event timestamps, original-line keys, refund caps and independent golden cents; no DB execution claimed |
| Data completeness | **CONDITIONAL** | Independent expected feed/cell manifest, source-control totals/watermark, rejection quarantine and exact insufficient-data envelope |
| Snapshot/category/history | **CONDITIONAL** | Frozen category-at-sale, snapshot-specific display labels, historical correction/quarantine behavior; current-privilege revocation oracle |
| M04-only T5 disclosure | **CONDITIONAL** | Exact closed field allowlist and negative API/chart/evidence/AI/log outputs; no M01–M03 or hidden store metadata |
| Query window/limits | **BLOCKING PRODUCT DECISION** | 366 days/window, 500 rows, 1–50 top_n, 256 KiB and 10s remain **provisional**; confirm supported-PRD impact and explicit Owner disposition |

### 2.1 Independent test oracles (design specifications; NOT EXECUTED)

**Preconditions for all numerical tests:** isolated fictional SGD fixtures, correct independent source manifests, one pinned immutable snapshot, same metric version and approved explicit store scope, full expected feed coverage and no unresolved quarantined correction. P0 data/role tests are only executable once a trusted identity/authorization stack exists. Use exact `NUMERIC(18,2)`/cent amounts, not floats. For a negative case, assert an explicit typed outcome AND absence of any forbidden rows, labels, components or further unsafe SQL operations.

| QA ID | Fixture / input | Exact expected result / refusal | Crosswalk |
|---|---|---|---|
| **QA-PD-01** | One completed sale line of **SGD 100.00**, eligible discount **SGD 10.00**; two **distinct confirmed refund events** of **SGD 12.00** and **SGD 8.00** on the *same original line* and in the *same local reporting month*; complete controls | M01 **100.00**, M02 **10.00**, M03 **20.00**, M04 **70.00**; original sale counted exactly **once**. Verify source order/line/revision IDs and two unique refund events. Confirmed line total <= post-discount 90.00. Refunded quantities independently within cap | M01–04, MR-05/08, BA-AT-01, T01/T05, AT-05/07, PD-12 |
| **QA-PD-02** | Same event facts, but original sale completed **September 2026** and both refunds confirmed **October 2026**; no other activity and both periods independently final | September M04 **90.00** (M03=0); October M03 **20.00**, October M04 **−20.00**, not a retroactive reduction to September. Current vs original snapshot remains reproducible | M03/04, MR-02/05, T02, OD-05 |
| **QA-PD-03** | A refund header for order A attempts to reference an original order line in order B | Composite order/refund FK or atomic publisher validation rejects; **no published refund, no partial publication or affected numeric answer** | PD-F02, PD-01 |
| **QA-PD-04** | Same completed sale net SGD 90; multiple *eligible* confirmed refunds whose cumulative net value reaches **90.01** or a prefix exceeds cap | Reject/quarantine candidate, do not clip to 90.00 or rewrite prior immutable snapshot; no affected new final numeric output | MR-05, OD-05, PD-02 |
| **QA-PD-05** | Declared expected `(date,store,channel,feed_type)` cells all independently complete/final with **zero controls and zero events** | Applicable additive sales/refund/net/count/units **0**, valid `COMPLETE_ZERO`. M05=0 and **M07=AOV N/A**. Return proper snapshot/coverage provenance, not fabricated transactions | OD-03, MR-07, T03/T10, BA-AT-03, AT-18 |
| **QA-PD-06** | Required expected REFUNDS cell absent, observed REFUNDS feed missing/partial, or entire expected manifest universe missing (even when sales are complete) | Affected **M04 = `insufficient_data`**, with **no numeric M04** and no false 0. Empty expected universe does *not* mean complete. Allow unaffected metrics only under their independently proven dependencies and current quarantine rules | OD-03/07, BA-AT-04, T10, AT-19, PD-03 |
| **QA-PD-07** | A completed September Electronics sale later reclassified to Accessories; October refund references original September line. Historical snapshot is explicitly requested | Sale and linked confirmed refund retain **Electronics category-at-sale ID**; neither is moved into Accessories retrospectively. Same pinned historical business snapshot returns stable labels/IDs. Label-rename treatment and known historical correction warning/deny must be contractually decided, not guessed | MR-06/10, BA-AT-07, AT-12, PD-12, DB-B01 |
| **QA-PD-08** | Previously entitled user can read a final historical snapshot; their M04/store grant or identity is revoked before a new request, evidence fetch, or response handoff | **Denied** with no historical value, labels, charts, evidence or model text; no old snapshot restores old access. Mid-flight revocation must suppress new unauthorized handoff; bytes already transported are bounded separately by R02 | RPM-19/27/28, T11, SR-22–25, DBA-11/12 |
| **QA-PD-09** | User with valid M04 KPI permission and Store A scope, but *no* M01/M02/M03/M09 diagnose grants, requests net revenue | Authorized M04 aggregate and permitted period/currency/snapshot/finality/label only. **Never** expose M01/M02/M03 values, raw transactions/SQL, principal/binding/private policy, or unauthorized Store B info in API, chart, evidence, audit response, model prompt or narrative | RPM-07/27, BA-AT-08, T5-01/02, PD-SEC-08 |
| **QA-PD-10** | Same M04-only user explicitly requests gross/discount/refund bridge or category/store **M09 diagnostic** without M09 + diagnose grants | **Explicit deny for disallowed operation/fields** (do not silently add a bridge or display deltas), no raw/private data or hidden store names. The server may compute internal M01/02/03 for M04 but they are not user-visible | RPM-07/11, OD-06, BA-D06 |
| **QA-PD-11** | Fully authorized comparison with previous M04 **0.00** or **−20.00**, current M04 **50.00**, consistent final snapshots | Absolute delta is **50.00** (from 0), or **70.00** (from −20), percentage **N/A** in both. Do not divide by zero or present misleading percentage | M08, T09, BA-AT-05 |
| **QA-PD-12** | M09 breakdown includes disappearing and new categories and positive offsets; compare matched finalized periods under same scope/snapshot | Each category and each store delta = current−prior; **Σ category delta = total delta** and **Σ store delta = total delta** exactly before display rounding, including Unassigned and offsets. If mismatch, suppress diagnostic rather than invent explanation | M09, OD-06, BA-AT-10, T07, G-037–048 |
| **QA-PD-13** | Proposed limit **366 calendar days** inclusive duration on half-open SGT `[start,end)`; compare with **367 days** under otherwise identical authorized context | **Only IF Owner approves 366/day rule:** 366-day request passes **window-length validation**, still subject to all other controls; 367-day request returns a defined **typed validation error** and **zero business-query execution**, with no silent shortening or partition workaround | Doc26 §4; Doc37 PD-F07/DB-B05; Doc38 PD-SEC-08; BA-D07 / BA-AT-11 |
| **QA-PD-14** | Compare operation with two independently specified windows, both exactly 366 days; contrast one side set to 367; identical grants and compatible metrics | **If limit approved:** both 366-day windows pass **per-window length** validation (not automatic business success); one 367-day window rejects the **entire comparison**, no partial result. Matched-window and month/business context rules also independently enforced | M08, Doc26 §4; Doc37; BA-D07 |
| **QA-PD-15** | Proposed output caps: exactly 500 rows vs 501; `top_n` = 1, 50 vs 0, 51; response 256 KiB vs 256 KiB+1 | **Only if limits approved:** at/below boundary passes **that particular limit check**; above boundary explicitly rejects, **never truncate** rank/KPI/period. Other independent limits can still deny. Exact HTTP code and closed error envelope need BA/Backend/Security approval | Doc26 §4, Doc37 PD-F07/DB-B05, Doc38 PD-SEC-08 |
| **QA-PD-16** | Valid sale SGD 100, discount SGD 10; source header discount kind SUMMARY with line discount 10 vs separately evidenced ADDITIONAL amount 5 | SUMMARY is **not charged again**: M02=10, M04=90 (no refunds). Valid ADDITIONAL results in M02=15, M04=85 when independent controls and line caps pass; unproven header provenance quarantined | OD-02, PD-F03/04, BA-D01 |
| **QA-PD-17** | Relevant rejected correction remains unresolved after a historical final snapshot was published | Do not silently promote stale/rejected data into a current valid answer. If explicitly requested historical as-of, include BA-approved affected-warning behavior **or refuse affected historical numeric output if safe warning contract unavailable**; original snapshot bytes never mutated | OD-01/05/07, BA-D04, PD-03 |

### 2.2 Required output oracle (T5) — PROPOSED, NOT FINAL

**Positive M04-only response:** only trusted, authorized `status`, `metric_code=M04`, `operation=kpi`, `period`, `authorized_store_scope`, `currency=SGD`, `unit`, `net_result`, `snapshot_id`, `data_as_of`, `coverage/finality`, `metric_version`, sanitized `evidence_ref`, approved policy-version reference and `request_id` as applicable to exact final envelope. Ensure backend return `rows` shape, template ID/hash and error schema are **settled by BA/Backend/Security** before freezing bytes. UI, API, chart tooltips, evidence retrieval, logs and LLM input/narrative each undergo separate field-level negative scan.

**Forbidden for M04-only:** gross M01, discounts M02, refunds M03, raw sale/refund events, hidden store IDs/names, SQL text, internal principals/bindings/credential generations, policy internals and authorization failure details. A result requiring M09 diagnose needs additional rights; permission to view M04 **does not** imply right to view breakdown.

**Non-success envelopes:** `insufficient_data` or `denied/unsupported/clarification` must be closed typed schemas, never include stale amounts, hidden dimensions or private error details. Exact status codes, 'zero business SQL' call-count oracles and coverage exceptions should follow existing RPM/DBA contracts; distinguish independently authorized coverage checks from prohibited business data execution. DO NOT assume that the model was never invoked when only a later-stage semantic permission check denied the query.

### 2.3 Test-manifest requirements (for future post-GO execution)

Every case must capture: unique QA ID + linked original test ID, approved source blob/version, independent fixture creator and immutable fixture digest, scope/role/policy version, exact timestamps/timezone, source event grain & status, expected feed/cell/control totals, snapshot cutoff/version, explicit request, expected response status/typed error, allowed/forbidden field set, expected DB/adapter call counts where applicable, expected audit/revocation transition, exact signed cents/percentage, expected relation-level rejection vs publisher quarantine, actual sanitized execution trace/result, independent witness, PASS/FAIL and timestamp.

**Until full Development GO, all QA-PD-01–17 are `DESIGNED / NOT EXECUTED`; no row is marked PASS.** Proposed BA review text and automated S1/standalone Python-reference CI results are not database acceptance evidence.

## 3. Targeted blockers / evidence needed

| Blocker | Owner / Next evidence | QA acceptance criterion |
|---|---|---|
| **QA-B01** Expected source/cell coverage and independent control-manifest schema; quarantine release | BA + DB | Exact expected universe, amount/count controls, applicability, watermark, reject scope and release rules are versioned and tested in future fixture; missing ≠ zero |
| **QA-B02** Original category label and affected historical correction behavior | BA + DB | Deterministic category-at-sale + snapshot label policy; known historical anomalies either explicitly labeled or withheld; no silent rewrite |
| **QA-B03** Field-level positive/negative T5 envelope and derived permission cases | BA + Security + Backend + QA | All API/UI/chart/evidence/AI/log outputs only approved fields; M04-only bridge and M09 denied; deny current-grant revoked history |
| **QA-B04** Exact query limits (366d vs 36 months, 500 vs 1000 rows, 256KiB, `top_n`, 10s, concurrency) and API error shapes | Solution Architect + PM + BA → Project Owner | Written supported-PRD impact, explicit limit decision, **then** QA-13–15 become binding oracles; no invented status/auto-truncation |
| **QA-B05** Independent runtime/security test integration and witnesses | Security + DB + Backend + QA | Selected 16-object Registry/Option A and exact privileged routines aligned, executable negative cases designed; post-GO real runs and evidence required before separate release |

## 4. Formal recommendation / sign-off boundary

**QA proposed verdict: CONDITIONAL DESIGN ACCEPTANCE — TARGETED REVISIONS REQUIRED.** Existing 39-table physical mapping, selected 16 security objects and approved retail business metric model need not be reopened wholesale. **Do not** close Issue #5 or publish final QA/Owner approval until QA-B01–04 design contracts and QA-B05 security evidence responsibilities have explicit dispositions. The BA review is conditionally favorable but is not a replacement for independent QA sign-off.

**No database implementation authorization:** Full Development remains **NO-GO**, no DDL/migrations, synthetic ingest, credentials, privilege grants or real DB/security test execution. Do not confuse this QA *test design* with executed acceptance.

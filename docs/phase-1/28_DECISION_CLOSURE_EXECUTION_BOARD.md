# QueryPilot AI — Pre-Development Decision Closure Execution Board

## Assignment register — 2026-11-30 / 正式任务分配

**GitHub account assignee:** `LCK0629` for Issues **#1–#9 and PR #10**, as Project Owner / coordination only. The repository has no confirmed individual engineer accounts attached to those roles. Professional responsibilities below are **work assignments, not proof that external engineers accepted or completed tasks**.

| GitHub | Accountable role | Supporting independent reviewers | Current required submission |
|---|---|---|---|
| [#1 Security Registry](https://github.com/LCK0629/dify_quertPilot/issues/1) | Security Architect | Database Engineer, BA, QA | 16-object final registry review; SR-D03–D05 and T5; not QP-APR-009 yet |
| [#2 PostgreSQL authorization](https://github.com/LCK0629/dify_quertPilot/issues/2) | Security Architect + DB Engineer | Backend, BA, QA | Exact AUTH-D02–D07 reviews against Document 26, accepted threat/risk boundaries |
| [#3 Identity/session](https://github.com/LCK0629/dify_quertPilot/issues/3) | Security Architect + Backend Engineer | Solution Architect, DB, QA | ID-D01–D07 / SR-D03–D05 independent review of Document 35 |
| [#4 PRD v1.1](https://github.com/LCK0629/dify_quertPilot/issues/4) | Senior Technical PM + BA | Security, DB | ALIGN-01–12 traceable PRD v1.1 review contract and owner approval |
| [#5 DB v1.1](https://github.com/LCK0629/dify_quertPilot/issues/5) | Database Engineer | Security, Backend, BA | 16-object registry + Option A actual physical interface design proposal |
| [#6 Dify/LLM ADR](https://github.com/LCK0629/dify_quertPilot/issues/6) | Solution Architect + AI Engineer | Security, PM | IntentAdapter, egress/cost/licensing choice, no unrestricted SQL |
| [#7 Evaluation/T5](https://github.com/LCK0629/dify_quertPilot/issues/7) | QA Engineer + BA | Security, DB, Backend | Independent oracle/test manifest; no false pass claims |
| [#8 Research evidence](https://github.com/LCK0629/dify_quertPilot/issues/8) | Senior Technical PM + BA | Project Owner | Real interviews/benchmarks or explicitly accepted evidence limitations |
| [#9 Development Gate](https://github.com/LCK0629/dify_quertPilot/issues/9) | Senior Technical PM | Security, QA, DB, Backend, BA; Owner decision | Evidence-based Full GO/NO-GO; gate still not issued |
| [PR #10 Safe S1](https://github.com/LCK0629/dify_quertPilot/pull/10) | Backend Engineer | Security Architect + QA | Independent review of fail-closed scaffold; still Draft and unmerged |

**Current phase/gate:** Owner-approved ADR **design direction** and **limited safe S1 foundation start**, with full DB/data-path Development **NO-GO** until evidence-backed approval. Current repo has the S1 stub only in feature branch; SQL/data/model execution remains disabled. No actual independent reviewer signoff or tests for database/identity/AI are implied by assignment. Keep approved M01–M09, OD-01–07, RPM and selected 16-object registry Model A unchanged without change control.

**Priority execution:** #2 and #3 independent design review in parallel → #1/#5 exact registry/physical design closure → #4 PRD and #7 evaluation signoff; #6 and #8 in parallel; PR #10 review in parallel; #9 final written GO/NO-GO last.

---


## Status update — 2026-11-28 (PM verified; no owner decisions inferred)

**Source:** GitHub `main` latest observed commit `878569bd90c8` (2026-11-27 09:32 UTC / 17:32 SGT). All nine Issues #1–#9 remain OPEN, none assigned to a named GitHub user. These are role owners, not proof of actual engineer availability.

### Newly submitted since the original board
- [Document 31](31_SECURITY_REVIEW_V1_1_APPROVAL_RECORD.md): Security Review v1.1 decisions RV-D01–RV-D05 **owner approved**, registry still unapproved.
- [Document 32](32_SECURITY_REGISTRY_DATA_MODEL_V1_1.md): DB Engineer revised Security Registry v1.1; Model A selected with 16 logical objects but full schema **NOT approved**.
- [Document 33](33_SECURITY_REGISTRY_V1_1_LIMITED_DESIGN_APPROVAL_RECORD.md): SEL-01–SEL-04 **approved in limited scope**; SR-D02 direction and SR-D06 test framework approved, no implementation.
- [Document 34](34_TARGETED_SECURITY_DESIGN_APPROVAL_RECORD.md): SEC-T1, SEC-T2, AUTH-D01 **Option A selection only**, SEC-T3 and SEC-T4 **limited design approvals**. AUTH-D02–07, T5 and exact contracts remain unapproved.
- [Document 26](26_POSTGRESQL_AUTHORIZATION_ADR_CANDIDATE.md): **PostgreSQL Authorization ADR v1.0 FOR APPROVAL**, not approved; next reviewers DB Engineer, Backend Engineer, BA and QA.
- [Document 35](35_IDENTITY_SESSION_TRUSTED_APPROVAL_ADR_V1_0.md): **Identity, Session & Trusted Approval ADR v1.0 FOR APPROVAL**, not approved; next reviewers Solution Architect, Backend Engineer, DB Engineer, BA/QA as relevant.

### Immediate action and roles
1. **#2 DB authorization:** DB Engineer signs exact mapping/role/routine/privilege analysis; Backend signs single-process trust boundary, session routing, race and handoff semantics; BA checks metric/disclosure contract; QA reviews new DBA oracles. Security Architect reconciles conflicting feedback, Owner separately chooses AUTH-D02–D07 and any residual R01–R04 acceptance. **Not approved yet.**
2. **#3 Identity/session:** Solution Architect + Backend validate local authentication/session/CSRF, independent reviewer custody, trust manifest, durable quarantine/recovery and audit. DB validates registry implications. Security Architect submits final reviewed ballot for Owner decisions ID-D01–D07 and SR-D03–D05. **Not approved yet.**
3. **#1 + #5 Registry/DB v1.1:** After #2/#3 contract reconciliation, review precise 16-object schema/FKs/approval integrity, ownership and identity binding; then request separate whole-registry QP-APR-009 disposition. **Not approved yet.**
4. **#4 + #7:** PM/BA work on PRD v1.1 and T5 output-oracle mapping; QA approves specifications, not claimed test results.
5. **#6 + #8:** Solution Architect/AI must still produce Dify vs direct API decision; PM/BA must collect user/competitor evidence or obtain explicit limitation acceptance. Neither has recorded new closure evidence.
6. **#9 final gate:** Remains **DEVELOPMENT NO-GO**. No `QP-APR-009` or `QP-APR-DEV-GO-001` issued, and no physical DDL/implementation/test run is evidenced.

**Management decision:** Do **not** create another comprehensive project plan or redo already approved M01–M09, OD-01–OD-07 or RPM. Obtain independent ADR review and explicit remaining owner decisions first. The final conditional/GO/NO-GO decision must be a later, separately evidenced gate.

---


**ID:** QP-PM-EXEC-2026-11-27  
**Baseline:** 27 November 2026, Asia/Singapore  
**Project state:** Pre-Development Decision Closure  
**Gate:** **DEVELOPMENT NO-GO** (approved plans and design baselines are not approval to implement)  
**Purpose:** Turn remaining P0 decisions into tracked, reviewable work with exact prerequisites, evidence and accountable *roles*. GitHub issues are opened, but none is assigned to a named engineer or scheduled for background execution.

## 1. Confirmed baseline — do not reopen without change request

- MVP product directions approved; M01–M09 and MR-01–MR-10 business baseline approved.
- Conceptual and physical retail DB v1.0 approved with implementation conditions.
- Architecture/security direction v1.1 approved with conditions; modular FastAPI controls policy/execution; Dify not trusted for SQL or authorization.
- Readiness plan v1.0 approved, **not** Development GO.
- OD-01–07: owner approval QP-APR-007, independent validation pending.
- Role & Permission Matrix: owner approval QP-APR-008, independent validation pending.
- Security Registry v1.0: proposed only, **not owner-approved**.
- Nonforgeable DB principal binding, identity/session ADR, Dify choice, full PRD v1.1, quality/research evidence and final GO: outstanding.
- No actual DDL, database fixtures, app code, model integration, or implementation tests represented as done.

## 2. GitHub execution board — nine issues

| Order | Issue | Responsible roles | Dependency / required evidence | Status |
|---|---|---|---|---|
| 1 | [#1 PRE-04 Security Registry](https://github.com/LCK0629/dify_quertPilot/issues/1) | Security + DB, Product Owner approval | [Formal Security Review 29](29_SECURITY_REGISTRY_SECURITY_REVIEW_FOR_APPROVAL.md) recommends REVISE & RESUBMIT; revise SR-D01–06, trust model, tests and exact candidate | OPEN; v1.1 review approved (5/5); revised registry candidate pending; registry NOT APPROVED |
| 2 | [#2 PRE-05 PostgreSQL authorization](https://github.com/LCK0629/dify_quertPilot/issues/2) | Security + DB + Backend | Coordinate #1 and #3; sign nonforgeable DB identity/privilege ADR, no caller-asserted scope | BLOCKER |
| 3 | [#3 PRE-06 Identity/session](https://github.com/LCK0629/dify_quertPilot/issues/3) | Security + Solution Architect | Coordinate #1, #2; verified session, CSRF, bootstrap, revocation, audit, credential lifecycle | OPEN |
| 4 | [#4 PRE-01 PRD v1.1](https://github.com/LCK0629/dify_quertPilot/issues/4) | PM + BA, Security/DB reviewers | Draft in parallel; full signoff requires #1–3, reconcile ALIGN-01–12 | OPEN |
| 5 | [#5 DB v1.1 design reconciliation](https://github.com/LCK0629/dify_quertPilot/issues/5) | DB + Security + BA | Depends on #1–3, preserve approved retail grain/metrics | OPEN |
| 6 | [#6 PRE-07 Dify/direct ADR](https://github.com/LCK0629/dify_quertPilot/issues/6) | Solution Architect + AI | Coordinate #3/4; provider, egress, licensing, cost and typed adapter selection | OPEN |
| 7 | [#7 PRE-08 Evaluation protocol](https://github.com/LCK0629/dify_quertPilot/issues/7) | QA + BA + Security | Independent goldens, acceptance and adversarial test specs; #2, #4 | OPEN |
| 8 | [#8 PRE-09 User/competitor evidence](https://github.com/LCK0629/dify_quertPilot/issues/8) | PM + BA + Product Owner | Conduct and record actual work or explicit risk acceptance; may run in parallel | OPEN |
| 9 | [#9 PRE-10 Final Development Gate](https://github.com/LCK0629/dify_quertPilot/issues/9) | PM + Product Owner + Security | All #1–8, no critical open blocker; written QP-APR-DEV-GO-001 | NO-GO |

**Owners are role responsibilities, not GitHub account assignments.** No team member's consent, schedule or availability is assumed.

## 3. Proposed review cadence — estimates, not booked meetings

| Window (SGT) | Working focus | Decision checkpoint |
|---|---|---|
| **Nov 27 (Fri)** | Verify baselines, publish SR review and DB auth candidate, open GitHub issue board | Initial backlog and risk order recorded |
| **Nov 30–Dec 1 (Mon–Tue)** | Security Registry SR-D01–06 review; begin DB identity/options and session design; start research outreach | Explicit SR design disposition or revision request; no implied approval |
| **Dec 2–3 (Wed–Thu)** | Nonforgeable DB authorization ADR and identity/session decision; parallel PRD v1.1 and Dify comparison | Security/DB cross-review of trust boundary, before DB v1.1 freeze |
| **Dec 4–7 (Fri–Mon)** | DB v1.1/PRD alignment, Dify decision, reference-test specification and user/competitor evidence | Drafts submitted for owner/independent review |
| **Dec 8–9 (Tue–Wed)** | Integrate all signed decisions, security risk reviews and remaining evidence | Determine whether all G-01–17 requirements have evidence |
| **Dec 10–11 (Thu–Fri)** | **Earliest tentative final gate window only if dependencies complete** | Separate Development GO or documented NO-GO; no automatic development start |

**Timing risk:** If credible identity isolation cannot be demonstrated within accepted architectural assumptions, the schedule slips; this is a safety gate, not a feature to waive. If interviews/access are unavailable, document limitation and obtain explicit risk acceptance rather than claiming completion. No background work or automatic future delivery is claimed by these planned windows.

## 4. Sequence, parallel work, hard gates

- **Primary critical path:** #1 registry → #2 + #3 identity/DB authorization → #5 integrated DB design → #4 PRD owner signoff → #9 gate.
- **Parallel allowed:** #4 PRD drafting, #6 Dify comparison, #7 test planning, #8 real user/competitor research.
- **Cannot start:** SQL migrations, security registry DDL, app/backend/AI/frontend implementation, synthetic dataset generation or execution of system tests until written Development GO.
- **No partial authorization:** A staff chatbot user may have `chat.use` without financial metrics. Any permitted request still requires independent metric, action, store, disclosure and DB boundary checks.

## 5. Required signoffs and definition of done

| Deliverable | Acceptance evidence |
|---|---|
| Security registry | Reviewed exact schema/versions, SR-D01–D06 owner disposition, independent Security/DB review, negative test design |
| DB authorization + identity | Signed ADR for verified principal mapping and protected grants, RLS/definer privilege test plan, session/revocation, residual risk |
| Database v1.1 | Separate approved design amendment consistent with M01–M09, OD-01–07, QP-APR-008 and DB privilege model |
| PRD v1.1 | Owner signoff with requirement/metric/permission traceability, English-first scope and sanitized evidence contract |
| Dify choice | Signed vendor/adapter ADR with license, cost, egress, retention and fallback analysis |
| Evaluation/research | Independent oracle methods and signed test specs; actual interviews/competitor findings or explicit limitations |
| Final gate | Every critical design issue has signed resolution; Security and Product Owner issue distinct GO/NO-GO record |

## 6. PM controls

1. GitHub Issues #1–9 are the active task tracker, `docs/phase-1/` stores versioned decisions.
2. Do not close issues on document creation alone; closure requires accepted evidence and decision record linked in issue.
3. Historical review drafts do not override later approval records.
4. Any change to approved business metrics, OD policies, permission grants or database grain requires formal change request and upstream re-review.
5. The PM will report **approved decisions, drafts, blockers and actual implementation** separately; no invented progress percentages.

**Historical v1.0 Security Architect disposition (2026-11-27):** [Formal Security Registry Security Review 29](29_SECURITY_REGISTRY_SECURITY_REVIEW_FOR_APPROVAL.md) submitted under [Issue #1](https://github.com/LCK0629/dify_quertPilot/issues/1), recommending **REVISE & RESUBMIT**. Project Owner accepted the review recommendation; Database Engineer design revisions and subsequent registry approval remain pending. The document is not QP-APR-009, PRE-04 remains open and Development is NO-GO.

## Historical Project Owner review disposition — 2026-11-27 (superseded for current review)

[Project Owner disposition — Document 30](30_SECURITY_REGISTRY_REVIEW_DISPOSITION_RECORD.md) records QP-DEC-SR-REVIEW-001: **REVISE & RESUBMIT accepted; design-only DB-R01–DB-R06 authorized.** SR-D01–SR-D06 remain unapproved. Issue #1 remains open pending revised registry v1.1 and independent review. QP-APR-009 and QP-APR-DEV-GO-001 remain unissued. **Development NO-GO.**


## Current Security Review v1.1 — 2026-11-27

[Document 31 — QP-DEC-SR-REVIEW-002](31_SECURITY_REVIEW_V1_1_APPROVAL_RECORD.md) records Project Owner approval of all five Document 29 v1.1 review decisions (RV-D01–RV-D05). The risk-based review framework and design-only DB-R01–DB-R06 revision scope are approved; SG-01–SG-04 remain open. SR-D01–SR-D06, exact DB identity/authorization choices and individual R01–R04 risk acceptances remain pending. Issue #1 remains open. QP-APR-009 and QP-APR-DEV-GO-001 are unissued. **Registry NOT APPROVED; Development NO-GO.**

Next deliverable: Security Registry Data Model v1.1 — For Approval. Independent Security/DB/BA review of the revised exact candidate precedes any separate registry approval. Approved business metrics, OD policies and role matrix remain unchanged. No implementation or tests executed.

## Registry v1.1 limited design disposition — 2026-11-27

[Document 33 — Limited Design Approval Record](33_SECURITY_REGISTRY_V1_1_LIMITED_DESIGN_APPROVAL_RECORD.md) (QP-DEC-SR-REVIEW-003) controls over earlier pending-selection statements: SEL-01–04 approved. Model A (16 logical objects) selected; SR-D02 direction and SR-D06 framework approved within limited scope; T1–T5 design revisions authorized. Final registry schema/interfaces, SR-D03–05, AUTH-D01–07, R01–04 and SG-01–04 remain outstanding. PRE-04 remains open. QP-APR-009 and Development GO remain unissued. Preserve approved business and RPM rules; no implementation or tests authorized.

## Controlling targeted design disposition — 2026-11-27

[Document 34 — Targeted Security Design Approval Record](34_TARGETED_SECURITY_DESIGN_APPROVAL_RECORD.md) (QP-DEC-SR-REVIEW-004) records Owner approval of SEC-T1, SEC-T2, AUTH-D01 (Option A selection only), SEC-T3 and SEC-T4 against exact reviewed commit 6dbeb00d30e415ffdaf098f06bbe1ac097681a4e. Earlier pending-selection statements are historical. Immutable binding/terminal retirement, JCS + SHA-256, per-principal restricted PostgreSQL logins, single-process gateway/fresh transaction and global analytics quarantine directions are accepted within limited scope. Exact attacker/trust model, credential/server attestation, routine privileges, handoff/writer exclusivity, durable quarantine/recovery, authenticated dual approvals, T5, AUTH-D02–07, R01–04 and SG-01–04 remain open. Timing parameters provisional. Final SR-D03–05 and registry/interface acceptance remain pending. No QP-APR-009 or Development GO; no implementation or tests authorized.

## Security ADR v1.0 submissions — 2026-11-27

[Document 26 — PostgreSQL Authorization ADR v1.0](26_POSTGRESQL_AUTHORIZATION_ADR_CANDIDATE.md) and [Document 35 — Identity, Session & Trusted Approval ADR v1.0](35_IDENTITY_SESSION_TRUSTED_APPROVAL_ADR_V1_0.md) are submitted **FOR APPROVAL**, with concrete remaining AUTH and SR-D03–05 recommendations, risk dispositions and acceptance specifications. Model A and Option A selections remain approved; exact contracts, independent DB/Backend/BA/QA reviews and individual R01–04 acceptance are pending. Issues #2/#3 remain open. No QP-APR-009, Development GO or executed tests. Preserve all approved business policies.

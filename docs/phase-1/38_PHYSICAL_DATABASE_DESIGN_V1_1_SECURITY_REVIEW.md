# Physical Database Design v1.1 — Targeted Security Architect Review

**Review ID:** QP-SEC-PD-REVIEW-001 | **Date:** 2026-12-02 SGT | **Issue:** #5  
**Disposition:** CONDITIONAL DESIGN ACCEPTANCE RECOMMENDED; independent security sign-off on unresolved contracts withheld.  
**Owner disposition:** PENDING. Registry NOT APPROVED; database implementation NO-GO. Limited S1 foundation authorization under Document 36 is unchanged.

## 1. Exact review scope

Reviewed main commit [3886c2214471510d7a2aafc34247cc1fa7fb8651](https://github.com/LCK0629/dify_quertPilot/commit/3886c2214471510d7a2aafc34247cc1fa7fb8651).

| Document | Blob SHA |
|---|---|
| [37 Physical Database Design v1.1](37_PHYSICAL_DATABASE_DESIGN_V1_1_FINAL_REVIEW.md) | 9c80f4973cc45f34aecd1fd67ad0e5f1873c6fad |
| [26 PostgreSQL Authorization ADR](26_POSTGRESQL_AUTHORIZATION_ADR_CANDIDATE.md) | 46619655da72c03149d8cfb8dbff04b5085cba9e |
| [32 Registry v1.1](32_SECURITY_REGISTRY_DATA_MODEL_V1_1.md) | 1d3437208708aba716bbfbf65ebbe1540b557bf4 |
| [34 Targeted approval](34_TARGETED_SECURITY_DESIGN_APPROVAL_RECORD.md) | b17b7c1cf6e3961bcbda00922d3212390d7e7d8f |
| [35 Identity/session/approval ADR](35_IDENTITY_SESSION_TRUSTED_APPROVAL_ADR_V1_0.md) | 330afc813db94f900b9d441ff6d64c03a38cad02 |
| [36 Owner limited start](36_OWNER_DESIGN_APPROVAL_LIMITED_START_2026_11_28.md) | d5eb1d94dc55bd030f1579fa9b0ea1357cb3133c |

Reviewed GitHub technical specifications, not original Word files, actual PostgreSQL grants, implementation or executed tests. Document 36 approves ADR design directions subject to independent verification; do not revert these to unselected options. Preserve M01–09, MR-01–10, OD-01–07, QP-APR-008 RPM, 12 logical business/governance entities, selected 16-object Model A and Option A. No new business scope or registry model selection. The 39 proposed physical tables (2+4+9+8+16) are a consistent count in Document 37; this is not evidence that every column and constraint is already approved or implemented.

## 2. Review disposition by boundary

| Area | Disposition |
|---|---|
| 39-table proposed physical mapping; 16 security objects | Support as conditional design baseline; no wholesale redesign |
| Immutable binding, terminal retirement, explicit store scope, separate current policy/business snapshot | Consistent with approved direction |
| Four typed aggregate functions and no raw data grants | Support conditionally; exact effective privileges and return contract required |
| Proposed fifth connection attestation function | Recommend narrowly scoped exception, subject to Owner approval and conditions PD-SEC-01 |
| Approval, activation, nonce and digest fields | Support field additions in existing objects conditionally; PD-SEC-03/04 |
| Single process, fresh transactions, fail-closed revocation and external quarantine | Support direction; exact boundary PD-SEC-05/06/07 |
| T5 output/coverage/limits | BA/QA concurrence outstanding; PD-SEC-08 |
| Residual risk | Individual R01–04 dispositions outstanding; no blanket acceptance |

## 3. Targeted findings and closure contract

These findings consolidate Document 37 DB-B02–B06, not a new database redesign. P0-D means exact design evidence before database/data-path implementation GO; P1-I means mandatory executable verification after that GO and before release. A conditional physical-design decision can preserve the baseline without closing these conditions.

### PD-SEC-01 — Connection attestation exception (DB-B02; AUTH-D02/03) — P0-D

Recommend accept the fifth non-analytics callable qp_api.attest_connection() with zero arguments and an exact closed two-field output: deployment epoch UUID and actual PostgreSQL system_identifier as a canonical decimal string. No principal, policy, grants, store names, raw catalog or credential data. Derive actual server identifier from protected server metadata, not simply echo a configured expected identifier. Epoch comes from protected deployment state; TLS verify-full, fixed endpoint/database, independently pinned CA and manifest match remain mandatory. System identifier is not a secret or proof of human identity; clone/restore may share it. Bind cluster_id to deployment epoch; require a new epoch and bindings on restore. Restrict invocation to provisioned human gateway logins and necessary separately reviewed control identity, not PUBLIC; dedicated narrow NOLOGIN owner with only necessary metadata capability, no business data privileges; no general pg_control_system grant to callers. Attestation is a connectivity/identity check, not authorization to query. Wrong endpoint, certificate, epoch, actual identifier, session_user/name/OID, LOGIN or selected binding must deny, without a fallback. Document exact helper owner, grants, output and failure before freeze. PD-09 plus DBA-05/09/10/16/17 and T1-02 oracles after GO. No sixth business function and no new table needed.

### PD-SEC-02 — Complete database privilege and interface contract (DB-B02; AUTH-D03/06) — P0-D

Document 37 reconciles BIGINT snapshot_id and the common argument order with Doc 26; support kpi/rank/compare/diagnose and private raw facts. Native session_user identifies the connecting login, whereas current_user changes under SECURITY DEFINER; neither proves web identity without protected gateway mapping. No trusted caller ID/GUC, role switching or unrestricted SQL. Require explicit per-role/per-object matrix including CONNECT, TEMP, schema USAGE/CREATE, table/view SELECT, routine EXECUTE, sequences, owner and default grants, inherited memberships, helper ownership and any view/definer chain. Exclude untrusted writable schemas from search_path, pg_temp last, qualify references, revoke default PUBLIC execution transactionally. Clarify that four business EXECUTEs (plus attestation if approved) describe the application callable surface, not a claim that all PostgreSQL built-ins are disabled. Inventory effective access; no dangerous metadata/file/network/extension paths or direct external client routes. Use static metric-specific aggregate templates and current entitlement checks; no RLS dependency in P0, do not claim read-only transaction alone supplies privilege isolation.

Finalize exact control signatures in Doc 26/37 without opening a new public endpoint: final_check and audit append, author/seal, activate, suspend/retire/release, recovery and publication. Explicit trusted caller role, argument types/nullability, output fields, transaction owner, required privilege and denial reason for each. Gateway-supplied binding ID is a trusted control-path correlation value only, not independent business-routine identity; final_check re-resolves binding, generation, expiry and request/output contract. No arbitrary control-role impersonation. Human logins cannot call any control routine. The read-only fact transaction and separate read-write audit/control transaction must be distinguished. DB/Backend reviewer supplies exact grant/interface annex; no GRANT script executed. After GO DBA-01–10/15–18, PD-10, direct restricted-login tests; zero unauthorized results.

### PD-SEC-03 — Trusted approvals and replay integrity (DB-B03; SR-D03/05) — P0-D

Support existing policy_approvals/policy_activations/grant_audit additions, not additional registry objects. Composite FKs bind exact policy/digest/capacity; they do not establish APPROVE, real signer independence or freshness. Require transaction validation of sealed policy, current parent, active trust manifest, signature, verified evidence bytes, purpose/epoch, time, distinct real human custody, creator/beneficiary exclusions and two APPROVE decisions. A rejected candidate cannot be activated or overwritten. Activation must check both approval expiry at activation and UQ policy_id one-time activation. Clarify trust manifest version and envelope expiry/issued_at representation: signed artifact may carry fields not duplicated in DB, but verifier must read and bind them to stored digest, nonce and reviewer row. Both release/recovery signatures' nonces reserved in one durable operation (or exact protected file-to-DB protocol when DB unavailable); no partial authority. Use grant_audit nonce uniqueness as a single cross-purpose ledger; policy_approvals nonce UQ is supplementary, not a separate authoritative namespace. Retain nonce entries for policy/operator lifetime, exclude from routine 90-day purge; restore/new epoch cannot permit replay. Specify recovery when audit storage unavailable without consuming an unverifiable approval: stay closed until verified ledger and state reconciliation, then consume/reconcile fresh signed recovery authority before OPEN. Independent operators actually available or activation/release blocked; simulated identities are not proof. After GO PD-06/08, SR-17–21/24/27, ID-04–06 and NEW-01–04/10.

### PD-SEC-04 — Canonical policy and immutable references (DB-B03; SEC-T2) — P0-D

Support explicit od/metric/output digests and closed JCS/SHA-256 schema in existing policy_versions. Require one authoritative schema shared by Doc 32/35/37, complete field list and exact representation for nullable fields, integer strings (BIGINT), UUID/nonce, 32-byte digests (canonical lowercase hex), UTC timestamps, array sort keys and explicit exclusions. Distinguish stable role catalog/template references, permission meaning, principal and immutable binding fields, versioned rows and referenced artifact bytes from operational revocation/approval/audit events. Verify digests and runtime evaluator/output versions at seal, activation, startup and execution context. Include full-policy golden bytes and independently computed digest as design oracle, reordered object-key positive, changed binding/permission/template/OD/output/evaluator negative; duplicate keys and invalid Unicode reject before canonicalization. No executable system test required before GO. Check sealed inserts/updates/deletes and composite FK enforcement after GO. No claim hashes defeat privileged host tamper (R04).

### PD-SEC-05 — Revocation and transport handoff (DB-B04; SEC-T3) — P0-D

Support single-process gateway, no pool/streaming/shared cache, fresh READ COMMITTED and bounded queue. Define the enqueue linearization point consistently with Doc 26/35: a committed revocation before authorized enqueue forbids new enqueue. A queued response is not necessarily transmitted. Queue-consumer final state/expiry/latch check and transfer to trusted transport must be serialized with the same authorization writer gate, or explicitly treated as already handed-off under an Owner-approved R02 boundary. A check followed by an unsynchronized send leaves a race. Recommend discard queued items revoked before transport transfer; use bounded atomic in-process ownership transfer, no network I/O awaited under mutex. Distinguish authorized-for-handoff audit from delivery. State whether the queue consumer uses a fresh authorization read or protected generation/session state updated exclusively by writer gate; fail closed on unknown state, deadline, time drift, clock rollback, restart or audit commit uncertainty. Final check must include output contract digest, request/session/epoch/binding/generation/revocation and earliest horizon; recheck actual time after audit commit. Define UTC drift tolerance and monotonic deadlines (250ms/1s/1s provisional), worker/instance lock and every mutation path including logout/reset and emergency/recovery. No alternate direct operator SQL except offline trusted maintenance under quarantine. Fresh DB transactions provide visibility of committed state, not automatic atomicity with HTTP output. After GO staged race tests at before SQL/during SQL/after SQL/audit commit/enqueue/dequeue/transfer; reject all new unauthorized handoffs and never claim recall of bytes already transferred. T3-01/02, DBA-11/12/14/17, RPM-18/19/25/28.

### PD-SEC-06 — Durable quarantine and fail-closed recovery (DB-B04; SEC-T4) — P0-D

Support Doc 35 external durable state, startup CLOSED, no old OPEN auto-recovery. Require exact fault-transition table and responsible account for pending emergency latch, persistence/fsync/rename failure, DB unavailable, uncertain commit, process death, epoch/checkpoint mismatch and key loss. Persist emergency intent before DB mutation when possible; if marker cannot persist, suppress output, disable credential/network route and stop gateway through protected supervisor. DB cannot remain reachable by untrusted clients during fault; gateway and local operator custody are explicit trust assumptions. Resume only after authoritative state/mandatory audit reconciliation, terminal retirements verified, pending emergency resolved, distinct valid recovery signatures and explicit startup/open. Unknown outcome is not successful suspension. Separate normal failed login/validation from global quarantine faults; do not trigger global outage merely for a denied user question. Verify recovery after a restored database uses new epoch, bindings and reviewed policy, no replay of old results. No extra registry object. After GO PD-11, T4-01/02, ID-07/08 and NEW-09/10.

### PD-SEC-07 — Audit ordering, external checkpoint and retention (DB-B03/04; SR-D05) — P0-D

Support grant_audit ordered append and sanitized event fields. Specify one serialized append authority and canonical event bytes/hash chain; sequence assignment and event/audit commit ordering, initial anchor and permitted retention segment boundary. Retain approval/nonce/revocation history for project lifetime; ordinary 90-day request purge must preserve verifiable chain/segment anchors and not delete nonce evidence. Independent external checkpoint cannot be made atomically durable with DB by a normal DB transaction alone: define before/after commit protocol, checkpoint lag, crash reconciliation, missing/mismatch behavior, and which policy/emergency operations require quarantine until verified. Do not acknowledge a security change as fully durable if required external evidence missing; ordinary changes rollback on DB audit failure, response audit failure suppresses answer; emergency failure denies globally. No secret, raw question/SQL or amount fields. After GO test concurrent append, failed checkpoint, restore, purge and audit-reader privilege negatives; R04 remains bounded risk.

### PD-SEC-08 — Output contract, coverage and operational limits (DB-B01/05/06; T5) — P0-D cross-review

Security supports the existing RPM/OD semantics: M04 internal components private, M07 numerator/denominator private, M08 compare + M08 + approved base, M09 M04 + M09 + diagnose, optional bridge omitted without components and explicit bridge denied. Exactly three monetary grants reject; valid all four allowed. No implicit all-store access, no raw rows or SQL, no unsupported profit/inventory. For insufficient_data or denial, define a separate closed envelope; no numeric values, hidden store names/IDs, policy internals or raw DB errors. Internal provenance gateway-only; response/evidence/chart/log use common allowlist; deterministic narrative only. BA confirms historical label and correction behavior, current coverage rules, expected manifest universe and freshness; QA owns independent T5 field oracle and original test crosswalk. Distinguish proposed 366-day/500-row limits from earlier 36-month/1,000-row candidates; approve supported-query impact explicitly, reject excess not truncate. No unapproved privacy threshold or new business formula. Before GO specify same authorized scope and snapshot across aggregates and compare periods. Also define how publication/rejection updates occurring after query affect a current-result handoff or require a stale/as-of label under approved OD policy; BA/DB to settle exact semantics, not silently change historical snapshot claims. PD-03/10/12, RPM-05–12/15/16/22/27, T5-01/02, existing goldens and coverage tests after GO.

## 4. Consolidated closure and responsibilities

| Condition | Deliverable amendment (no new full database design) | Responsible roles | Existing gate |
|---|---|---|---|
| PD-C01 | Exact attestation/control signatures and effective privilege matrix; approve fifth helper exception separately | Security + DB + Backend | DB-B02 / SG-01 / #2/#5 |
| PD-C02 | Reconcile approval/nonce/canonical fields in Doc 32/35/37 and supply full-policy golden oracle and real reviewer custody plan | Security + DB + QA | DB-B03 / SG-02 / #1/#3/#5 |
| PD-C03 | Precise transport gate, clock, failure/recovery and audit checkpoint transitions | Backend + Security + DB | DB-B04 / SG-03 / #3/#5 |
| PD-C04 | BA/QA confirm coverage, output allowlist, limits and all original oracle IDs; document individual R01–04 risk dispositions for Owner | BA + QA + Security + Owner | DB-B01/05/06 / SG-04 / #4/#7/#9 |

BA and QA may review in parallel. No independent collaborator sign-off is claimed merely by recording responsibilities. Existing 124 security IDs and PD-01–12 are specifications, not execution counts or passed tests; preserve distinct fixture/oracle semantics. Do not create extra full-plan documents or reopen approved upstream policies. Integrate short targeted annexes into existing documents; pin amended exact blobs for independent review. Actual integration, privilege, race, backup/restore and negative tests occur only after explicit database/data-path GO and before separate release.

## 5. Owner decision requested

Recommend separate explicit dispositions:
- PD-REV-D01: conditional acceptance of Document 37 physical baseline (39 proposed physical tables, selected 16 security objects, no changed business grain), subject to PD-C01–04.
- PD-REV-D02: narrowly scoped fifth non-analytics attestation interface direction, subject to exact approved implementation contract (PD-SEC-01/02).
- PD-REV-D03: approval/activation/digest/nonce field additions within 16 existing objects, subject to exact canonical and replay review (PD-SEC-03/04/07).
- PD-REV-D04: targeted fault and transport boundary refinements under already approved single-process/quarantine direction (PD-SEC-05/06/07).

These are recommendations, not Owner approval. BA/QA confirmation must precede final physical-design sign-off; conditional acceptance does not close unresolved conditions. Individual R01–04 require explicit risk decisions before GO; Doc 36 is not evidence of mitigation or test execution. SG-01–04, QP-APR-009, full Development GO and Issue #5 closure remain outstanding. Limited S1 foundation permission unchanged. No code, DDL, migrations, database privilege changes, data generation or runtime tests performed.

**Final disposition: CONDITIONAL DESIGN ACCEPTANCE RECOMMENDED. Database implementation NO-GO.**

Technical references consulted: [PostgreSQL 17 session identity](https://www.postgresql.org/docs/17/functions-info.html), [CREATE FUNCTION security](https://www.postgresql.org/docs/17/sql-createfunction.html), [transaction characteristics](https://www.postgresql.org/docs/17/sql-set-transaction.html). Documentation supports technical feasibility, not actual deployment verification.

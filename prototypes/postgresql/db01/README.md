# QueryPilot AI — DB-01 Isolated Local PostgreSQL Prototype

**Status:** SQL source committed, local PostgreSQL runtime testing **NOT YET VERIFIED**.  
**Owner approval:** [QP-DEC-DB-PROTOTYPE-001](../../../docs/phase-1/39_OWNER_LOCAL_POSTGRESQL_PROTOTYPE_GO_2026_12_03.md).  
**Scope:** Database-first **educational prototype** only, with 100% fictional retail data.  
**Safety:** no FastAPI/Dify/LLM connection, no network database, no roles/GRANT/REVOKE, no real customer data, no privileged security routines.

## 1. What was actually implemented / 本次真正提交的内容

- `01_schema.sql`: **11 prototype tables** in an isolated `qp_proto` schema (stores, channels, categories, products, orders, order_lines, refunds, refund_lines, refund adjustments, expected coverage, observed coverage). One `merchandise_events` view and one `monthly_metrics` function.
- `02_seed_fictional.sql`: three **fictional completed** orders across September–October 2026, one cancelled order, two separate partial refunds on one October sale, one October refund against a September sale, one pending refund (excluded), and declared daily fixture coverage.
- `03_assert_local.sql`: PostgreSQL SQL **assertions** for M01–M04, October store-level totals, Sep→Oct category/store delta reconciliation, true-zero vs missing expected feed, PARTIAL/mismatched controls, and cross-order refund FK rejection.

**Scope trace:** Approved [Metric Dictionary (Doc 19)](../../../docs/phase-1/19_BUSINESS_METRIC_DICTIONARY_V1_0_APPROVED.md), [OD-01–07 decisions (Doc 20/21)](../../../docs/phase-1/20_OD_DECISION_RESOLUTION_V1_0.md), [Physical DB v1.1 design (Doc 37)](../../../docs/phase-1/37_PHYSICAL_DATABASE_DESIGN_V1_1_FINAL_REVIEW.md) and [QA scenarios](../../../docs/phase-1/QA_PHYSICAL_DATABASE_V1_1_ACCEPTANCE_REVIEW.md).

**Not a replacement for full v1.1.** The physical design calls for **39 proposed tables (including 16 security objects)** with immutable entity revisions, signed coverage manifests, atomic publisher, policy registry and privileged routine contracts. DB-01 implements **only 11 toy tables**, intentionally uses an isolated schema, and does not claim historical-snapshot integrity, real feed completeness, authorized principals, refund cumulative caps, header discount provenance or actual security.

## 2. Run on Windows local PostgreSQL (no cloud)

**Prerequisites:** PostgreSQL 17 installed locally, `psql` and `createdb` available on PATH (on Windows they may be under `C:\Program Files\PostgreSQL\17\bin`). A personally controlled disposable instance must be configured to listen on **127.0.0.1 only**. No remote DB, cloud credentials, SSH forwarding, or LAN/public listener.

From the **repository root** in PowerShell (first confirm your branch is `feat/db01-local-postgres-prototype`):

```powershell
git fetch origin
git switch feat/db01-local-postgres-prototype
git status
```

Check local server configuration in a local admin session: `SHOW listen_addresses;` should be `localhost` or `127.0.0.1` **and** `SHOW port;` should match the intended local port. Do not start if listener is `*` or a public/LAN address. If you lack local PostgreSQL, stop here and install it locally; do not substitute a public/cloud database.

Create a new **disposable** database. PostgreSQL may prompt for the local password; never put it into source control:

```powershell
createdb -h 127.0.0.1 -p 5432 -U postgres qp_local_prototype
```

Run each SQL file in the specified order. The schema and test file explicitly reject any current database name other than `qp_local_prototype`. **`-X`** ignores per-user `psqlrc`; **`ON_ERROR_STOP=1`** fails on errors:

```powershell
psql -X -h 127.0.0.1 -p 5432 -U postgres -d qp_local_prototype -v ON_ERROR_STOP=1 -1 -f prototypes/postgresql/db01/01_schema.sql
psql -X -h 127.0.0.1 -p 5432 -U postgres -d qp_local_prototype -v ON_ERROR_STOP=1 -1 -f prototypes/postgresql/db01/02_seed_fictional.sql
psql -X -h 127.0.0.1 -p 5432 -U postgres -d qp_local_prototype -v ON_ERROR_STOP=1 -f prototypes/postgresql/db01/03_assert_local.sql
```

**Do not add `-1` to the third command**: it uses intentionally reversible transactions and `ROLLBACK` for negative cases. The seed intentionally refuses to seed twice; to reset, discard/recreate only this **confirmed disposable** database after verifying its name yourself. Never run reset/DDL against another database.

Read the fixture result:

```powershell
psql -X -h 127.0.0.1 -p 5432 -U postgres -d qp_local_prototype -c "SELECT * FROM qp_proto.monthly_metrics('2026-09-01');"
psql -X -h 127.0.0.1 -p 5432 -U postgres -d qp_local_prototype -c "SELECT * FROM qp_proto.monthly_metrics('2026-10-01');"
```

## 3. Expected fictional outputs / 虚构验证数据

| Period/Scope | M01 gross | M02 discounts | M03 confirmed refunds | M04 net |
|---|---:|---:|---:|---:|
| September 2026 / both stores | SGD 150.00 | SGD 0.00 | SGD 0.00 | **SGD 150.00** |
| October 2026 / both stores | SGD 150.00 | SGD 10.00 | SGD 50.00 | **SGD 90.00** |
| October 2026 / Store A | SGD 100.00 | SGD 10.00 | SGD 50.00 | **SGD 40.00** |
| October 2026 / Store B | SGD 50.00 | SGD 0.00 | SGD 0.00 | **SGD 50.00** |

**September→October total M04 change:** **−SGD 60.00 (−40%)**. Category Electronics delta **−110**, Clothing delta **+50**, total **−60**; store A **−110**, store B **+50**, total **−60**.

- An October Store A sale of gross **100** minus discount **10** minus two October partial refunds **12 + 8** contributes **70** to October; an **additional** October refund **30** on a **September** sale reduces Store A's overall October net to **40**.
- September retains the original 150 sale; its October-confirmed refund is recognized **only in October**.
- A month with no events but a completely declared and reconciled toy feed returns **0**. Without the required expected/observed cells, it returns **`insufficient_data`**, not 0.

These are **independent expected test-fixture values**, **NOT measured outputs** until local `03_assert_local.sql` successfully executes.

## 4. Known design gaps / 未实现事项 — not silent assumptions

| Missing | Why it is deferred |
|---|---|
| Full identities/revisions + governance snapshot publication | Doc 37 design is pending final independent DBA/BA/QA/Security signoff; no false historical as-of proof |
| Independent signed source manifests and rejected-record quarantine | Prototype's expected rows are manually declared and actual controls derived from toy events; real source completeness cannot be proved |
| Cross-event refund caps, header discount provenance/allocation and currency source validation | Requires protected atomic publisher and source-level validation, not just row checks |
| M05–M09, protected category/store drilldown and trusted evidence envelope | DB-01 begins with validated M01–M04 and arithmetic contribution assertions only |
| Selected 16-object Security Registry / Option A DB identities | Out of this local prototype scope; **no role/privilege changes** |
| Authentication, permission checks, Dify, FastAPI analytics and React | Requires separate full Development GO and passed security gates |
| 366-day/500-row runtime caps | Proposed, not separately accepted as final product behavior |
| Runtime throughput/latency/security tests | Do not claim results based on toy fixture arithmetic |

The `monthly_metrics(p_month,p_store_id)` function is **not authorized for actual client access**. Its `p_store_id` argument is a *filter*, **never a permission claim**; an untrusted user must not be able to invoke this query path.

## 5. Database / English interview learning from work actually done

**Q: Why use a separate sales event branch and refund event branch?**

> A sale can have multiple refund events. Joining sales directly to refund lines can duplicate the original sales amount. We aggregate independent sales and confirmed refund events, then reconcile the totals.

**Q: What is the difference between a complete zero and missing data?**

> A complete zero means the source coverage and controls confirm that no eligible transactions occurred. Missing data means the expected feed was not verified, so the system must not report zero.

**Q: What is a composite foreign key?**

> A composite foreign key references a combination of columns. We use it to prevent a refund from referencing an order line that belongs to a different order.

**Next action:** run these scripts on an isolated local PostgreSQL 17 instance; save the actual `psql` output and environment details, then let DB/BA/QA review the evidence. A GitHub PR or SQL file alone is not a passing database test.

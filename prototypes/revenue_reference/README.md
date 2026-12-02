# Revenue Decline Investigation — Offline Reference Prototype

**Status:** Reference computation and evaluation only — **NOT the QueryPilot AI analytics backend**.  
**Workstream:** Governed Revenue Decline Investigation (approved M04/M08/M09 and OD-01–07 semantics).  
**Safety:** No PostgreSQL, no SQL, no LLM, no login/session, no real customer data, no API route, no user-facing data exposure, no migrations or credentials. This is an isolated, pure-Python *fixture arithmetic* reference. Its `scope_fingerprint` check proves **consistency**, **not authorization**. Connecting this function to FastAPI, an LLM, or live data is explicitly out of scope until the separately approved full Development GO.

## Why this prototype exists / 为什么做这个
Ordinary dashboards display metrics. QueryPilot AI's flagship workflow must eventually explain **numerical contributions** to revenue change with exact reconciliation and evidence rather than invent causes. This reference calculates **only deterministic results** from *already-prepared* fictional aggregates. It is intentionally not a production analytics query/executor.

## Approved arithmetic reflected
- M04 net merchandise revenue = M01 gross merchandise sales − M02 discounts − M03 signed confirmed refunds, recognized on applicable event dates.
- M08 period delta = current M04 − prior M04; percentage = 100 × delta / prior **only when prior M04 > 0**; otherwise percentage is N/A.
- M09 diagnostic: category-at-sale and store contributions are both exact signed current-minus-prior differences; each independent dimension reconciles to the same total delta. New/discontinued and Unassigned categories remain in the union.
- Missing, incomplete, stale or otherwise non-final evidence is **rejected**, not reported as actual zero.
- Exact `Decimal` monetary arithmetic in SGD cents; no float/implicit rounding; negative refund-only M04 remains negative; percentages are not presentation-rounded in the core.
- Same verified month structure (adjacent completed months), metric version, store-scope fingerprint, pinned snapshot and data-as-of context are required. **This prototype does not verify any identity, authorization, coverage feed, or snapshot signature**; those require the protected database/gateway later.
- Only the numerical M04 change and dimension deltas are returned. Raw M01/M02/M03 amounts are **not** surfaced in the result. Their disclosure and even M09 access must be gated by the approved RPM and trusted DB security in future implementation.
- Does **not** claim external causal factors (promotions, competitors, weather) explain changes.

## Fixture only / 纯演示数值

Both months use fictitious final same-scope aggregate inputs:

| Metric | September 2026 | October 2026 |
|---|---:|---:|
| M01 gross | SGD 110,000 | SGD 100,000 |
| M02 discounts | SGD 6,000 | SGD 6,500 |
| M03 confirmed net refunds | SGD 4,000 | SGD 3,500 |
| M04 net | **SGD 100,000** | **SGD 90,000** |

Total change is **−SGD 10,000 (−10%)**; category changes are Electronics **−8,000**, Clothing **−4,000**, Home **+2,000**, summing **−10,000**. Store changes A **−7,000** and B **−3,000**, independently summing **−10,000**. This is **NOT a real system output, benchmark, interview result, or validated data quality claim**.

## Run isolated tests / 本地运行

From the repository root, Python 3.11+ (no pip dependency for the reference):

```bash
python -m unittest discover -s prototypes/revenue_reference/tests -p "test_*.py" -v
```

All inputs live directly in deterministic unit tests. CI runs the same command. Those tests demonstrate only reference arithmetic and rejection of malformed toy aggregates. They are **not** PostgreSQL, data-quality, integration, principal-auth, penetration, or AI-evaluation tests.

## Development & interview learning from this slice

- **SQL/Data Engineering:** Why do you aggregate completed sales and confirmed refunds independently? Why can joining raw refund lines to sale lines duplicate gross amounts?
- **Python:** Why use `Decimal` and immutable dataclasses? What happens with null or incomplete input?
- **Analytics:** How do you calculate month-over-month revenue changes? Why can a negative component contribution exceed 100% of total decline after offsets?
- **AI:** Why must the model never claim that the decomposition proves a business *cause*?

**Suggested interview answer:**

> We designed a revenue-decline workflow around approved business metrics. Before connecting it to the database, we implemented a standalone Python reference to validate exact arithmetic, category and store reconciliation, and failure handling. The reference is not an authorized query system; database enforcement and AI integration require separate security testing.

See [scope and acceptance plan](../../docs/phase-1/37_REVENUE_DECLINE_VERTICAL_SLICE_SCOPE.md).

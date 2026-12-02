# UML design diagrams — QueryPilot AI v1.1

**Design companion — FOR REVIEW; database implementation NO-GO.** Based on [Document 37](https://github.com/LCK0629/dify_quertPilot/blob/00ace8ff7080ac3a8dd7f7e5874b5bcdc9e2874d/docs/phase-1/37_PHYSICAL_DATABASE_DESIGN_V1_1_FINAL_REVIEW.md), [Document 26](../phase-1/26_POSTGRESQL_AUTHORIZATION_ADR_CANDIDATE.md), [Document 32](../phase-1/32_SECURITY_REGISTRY_DATA_MODEL_V1_1.md) and [Document 35](../phase-1/35_IDENTITY_SESSION_TRUSTED_APPROVAL_ADR_V1_0.md). See [physical ER diagrams](01_PHYSICAL_DATABASE_ERD_V1_1.md).

The first five UML class diagrams are database-oriented structural views, not implemented ORM classes. Attribute types use PostgreSQL type families. Key tags are documentation, not executable constraints. Exact composite FKs, nullability, widths and invariants remain in Document 37. Application classes and methods below are illustrative software design proposals, not a frozen Python API. No implementation or new approval is claimed.

## 1. Retail domain classes

```mermaid
classDiagram
direction TB
class Stores {
    +BIGINT store_id PK
    +VARCHAR store_code UK
    +VARCHAR source_system
    +VARCHAR source_record_key
    +BIGINT first_batch_id FK
}
class SalesChannels {
    +BIGINT channel_id PK
    +VARCHAR channel_code UK
    +VARCHAR source_system
    +VARCHAR source_record_key
    +BIGINT first_batch_id FK
}
class Categories {
    +BIGINT category_id PK
    +VARCHAR category_code UK
    +VARCHAR source_system
    +VARCHAR source_record_key
    +BIGINT first_batch_id FK
}
class Products {
    +BIGINT product_id PK
    +VARCHAR sku UK
    +VARCHAR source_system
    +VARCHAR source_record_key
    +BIGINT first_batch_id FK
}
class Orders {
    +BIGINT order_id PK
    +VARCHAR order_number UK
    +BIGINT store_id FK
    +BIGINT channel_id FK
    +VARCHAR source_system
    +VARCHAR source_record_key
    +BIGINT first_batch_id FK
}
class OrderLines {
    +BIGINT line_id PK
    +BIGINT order_id FK
    +BIGINT product_id FK
    +INTEGER line_number
    +VARCHAR source_system
    +VARCHAR source_record_key
    +BIGINT first_batch_id FK
}
class Refunds {
    +BIGINT refund_id PK
    +VARCHAR refund_number UK
    +BIGINT order_id FK
    +VARCHAR source_system
    +VARCHAR source_record_key
    +BIGINT first_batch_id FK
}
class RefundLines {
    +BIGINT refund_line_id PK
    +BIGINT refund_id FK
    +BIGINT order_id FK
    +BIGINT original_line_id FK
    +VARCHAR source_system
    +VARCHAR source_record_key
    +BIGINT first_batch_id FK
}
class RefundAdjustments {
    +BIGINT adjustment_id PK
    +VARCHAR adjustment_number UK
    +VARCHAR source_system
    +VARCHAR source_record_key
    +BIGINT batch_id FK
    +BIGINT refund_line_id FK
    +TIMESTAMPTZ adjustment_at
    +NUMERIC signed_amount
    +TEXT reason
}
Stores "1" -- "0..*" Orders : originates
SalesChannels "1" -- "0..*" Orders : channel
Orders "1" -- "0..*" OrderLines : contains
Products "1" -- "0..*" OrderLines : sold
Orders "1" -- "0..*" Refunds : original
Refunds "1" -- "0..*" RefundLines : contains
OrderLines "1" -- "0..*" RefundLines : same_order
RefundLines "1" -- "0..*" RefundAdjustments : reverses
DataBatches "1" -- "0..*" RefundAdjustments : publishes
DataBatches "1" -- "0..*" Stores : first_batch
DataBatches "1" -- "0..*" SalesChannels : first_batch
DataBatches "1" -- "0..*" Categories : first_batch
DataBatches "1" -- "0..*" Products : first_batch
DataBatches "1" -- "0..*" Orders : first_batch
DataBatches "1" -- "0..*" OrderLines : first_batch
DataBatches "1" -- "0..*" Refunds : first_batch
DataBatches "1" -- "0..*" RefundLines : first_batch
```

## 2. Immutable revision classes

```mermaid
classDiagram
direction TB
class StoresRev {
    +BIGINT store_id PK,FK
    +INTEGER revision_number PK
    +VARCHAR store_name
    +VARCHAR region
    +DATE opened_on
    +DATE closed_on
    +TEXT status
    +BIGINT batch_id FK
    +TIMESTAMPTZ recorded_at
    +VARCHAR source_revision_key
}
class SalesChannelsRev {
    +BIGINT channel_id PK,FK
    +INTEGER revision_number PK
    +VARCHAR channel_name
    +TEXT status
    +BIGINT batch_id FK
    +TIMESTAMPTZ recorded_at
    +VARCHAR source_revision_key
}
class CategoriesRev {
    +BIGINT category_id PK,FK
    +INTEGER revision_number PK
    +VARCHAR category_name
    +TEXT description
    +TEXT status
    +BIGINT batch_id FK
    +TIMESTAMPTZ recorded_at
    +VARCHAR source_revision_key
}
class ProductsRev {
    +BIGINT product_id PK,FK
    +INTEGER revision_number PK
    +BIGINT category_id FK
    +VARCHAR product_name
    +NUMERIC current_list_price
    +TEXT status
    +TIMESTAMPTZ created_at
    +BIGINT batch_id FK
    +TIMESTAMPTZ recorded_at
    +VARCHAR source_revision_key
}
class OrdersRev {
    +BIGINT order_id PK,FK
    +INTEGER revision_number PK
    +TEXT status
    +TIMESTAMPTZ ordered_at
    +TIMESTAMPTZ completed_at
    +TIMESTAMPTZ cancelled_at
    +VARCHAR currency_code
    +TEXT header_discount_kind
    +NUMERIC header_discount
    +NUMERIC source_net_total
    +BIGINT batch_id FK
    +TIMESTAMPTZ recorded_at
    +VARCHAR source_revision_key
}
class OrderLinesRev {
    +BIGINT line_id PK,FK
    +INTEGER revision_number PK
    +BIGINT category_at_sale_id FK
    +INTEGER quantity
    +NUMERIC unit_list_price
    +NUMERIC line_discount
    +NUMERIC header_discount_allocated
    +BIGINT batch_id FK
    +TIMESTAMPTZ recorded_at
    +VARCHAR source_revision_key
}
class RefundsRev {
    +BIGINT refund_id PK,FK
    +INTEGER revision_number PK
    +TIMESTAMPTZ requested_at
    +TIMESTAMPTZ confirmed_at
    +TEXT status
    +VARCHAR reason_code
    +NUMERIC source_merchandise_total
    +BIGINT batch_id FK
    +TIMESTAMPTZ recorded_at
    +VARCHAR source_revision_key
}
class RefundLinesRev {
    +BIGINT refund_line_id PK,FK
    +INTEGER revision_number PK
    +INTEGER refund_quantity
    +NUMERIC refund_amount
    +TEXT refund_kind
    +BIGINT batch_id FK
    +TIMESTAMPTZ recorded_at
    +VARCHAR source_revision_key
}
Stores "1" -- "0..*" StoresRev : versions
SalesChannels "1" -- "0..*" SalesChannelsRev : versions
Categories "1" -- "0..*" CategoriesRev : versions
Products "1" -- "0..*" ProductsRev : versions
Orders "1" -- "0..*" OrdersRev : versions
OrderLines "1" -- "0..*" OrderLinesRev : versions
Refunds "1" -- "0..*" RefundsRev : versions
RefundLines "1" -- "0..*" RefundLinesRev : versions
Categories "1" -- "0..*" ProductsRev : current_category
Categories "1" -- "0..*" OrderLinesRev : category_at_sale
DataBatches "1" -- "0..*" StoresRev : revision_batch
DataBatches "1" -- "0..*" SalesChannelsRev : revision_batch
DataBatches "1" -- "0..*" CategoriesRev : revision_batch
DataBatches "1" -- "0..*" ProductsRev : revision_batch
DataBatches "1" -- "0..*" OrdersRev : revision_batch
DataBatches "1" -- "0..*" OrderLinesRev : revision_batch
DataBatches "1" -- "0..*" RefundsRev : revision_batch
DataBatches "1" -- "0..*" RefundLinesRev : revision_batch
```

## 3. Ingestion and governance classes

```mermaid
classDiagram
direction TB
class StagingRecords {
    +BIGINT staging_id PK
    +BIGINT batch_id FK
    +VARCHAR source_system
    +TEXT object_code
    +VARCHAR source_record_key
    +VARCHAR source_revision_key
    +JSONB payload
    +BYTEA payload_digest
    +TIMESTAMPTZ received_at
}
class RejectedRecords {
    +BIGINT rejection_id PK
    +BIGINT staging_id FK
    +TEXT reason_code
    +TIMESTAMPTZ rejected_at
    +BIGINT affected_store_id FK
    +BIGINT affected_channel_id FK
    +DATE affected_start
    +DATE affected_end
    +BIGINT resolved_batch_id FK
}
class DataBatches {
    +BIGINT batch_id PK
    +VARCHAR batch_code UK
    +VARCHAR source_name
    +VARCHAR source_version
    +TIMESTAMPTZ ingested_at
    +TIMESTAMPTZ published_at
    +BIGINT publish_sequence UK
    +TEXT status
    +BYTEA source_checksum
    +BYTEA control_manifest_digest
}
class DataSnapshots {
    +BIGINT snapshot_id PK
    +BIGINT max_publish_sequence FK,UK
    +TIMESTAMPTZ snapshot_at
    +VARCHAR metric_version
    +VARCHAR data_model_version
    +BIGINT supersedes_snapshot_id FK
    +TEXT restatement_reason
    +BYTEA snapshot_digest
}
class ExpectedCoverage {
    +BIGINT snapshot_id PK,FK
    +BIGINT store_id PK,FK
    +BIGINT channel_id PK,FK
    +DATE business_date PK
    +TEXT feed_type PK
    +BOOLEAN applicable
    +BYTEA applicability_ref
}
class DataCoverage {
    +BIGINT snapshot_id PK,FK
    +BIGINT store_id PK,FK
    +BIGINT channel_id PK,FK
    +DATE business_date PK,FK
    +TEXT feed_type PK,FK
    +TEXT coverage_status
    +TEXT finality_status
    +TIMESTAMPTZ source_watermark
    +TEXT reason
    +BYTEA source_control_digest
    +BYTEA observed_control_digest
}
DataBatches "1" -- "0..*" StagingRecords : receives
StagingRecords "1" -- "0..*" RejectedRecords : rejected
Stores "0..1" -- "0..*" RejectedRecords : affected
SalesChannels "0..1" -- "0..*" RejectedRecords : affected
DataBatches "0..1" -- "0..*" RejectedRecords : resolves
DataBatches "1" -- "0..1" DataSnapshots : cutoff
DataSnapshots "0..1" -- "0..*" DataSnapshots : supersedes
DataSnapshots "1" -- "0..*" ExpectedCoverage : declares
Stores "1" -- "0..*" ExpectedCoverage : store
SalesChannels "1" -- "0..*" ExpectedCoverage : channel
ExpectedCoverage "1" -- "0..1" DataCoverage : observed
```

## 4. Security identity and RBAC classes

```mermaid
classDiagram
direction TB
class Principals {
    +UUID principal_id PK
    +TEXT issuer
    +TEXT subject
    +TEXT kind
    +TIMESTAMPTZ created_at
}
class DbLoginBindings {
    +UUID binding_id PK
    +UUID principal_id FK
    +UUID cluster_id
    +TEXT db_role_name
    +BIGINT db_role_oid
    +BIGINT credential_generation
    +TIMESTAMPTZ valid_from
    +TIMESTAMPTZ valid_until
    +BYTEA provisioning_ref
}
class Roles {
    +BIGINT role_id PK
    +TEXT role_code UK
    +TEXT template_family
    +TIMESTAMPTZ created_at
}
class Permissions {
    +BIGINT permission_id PK
    +TEXT permission_code UK
    +TEXT kind
    +TEXT metric_id
    +BYTEA meaning_digest
}
class PrincipalStates {
    +UUID policy_id PK,FK
    +UUID principal_id PK,FK
    +UUID binding_id FK
    +TEXT status
    +TEXT alias
}
class RoleStates {
    +UUID policy_id PK,FK
    +BIGINT role_id PK,FK
    +TEXT status
    +BYTEA template_digest
}
class PrincipalRoleAssignments {
    +BIGINT assignment_id PK
    +UUID policy_id FK
    +UUID principal_id FK
    +BIGINT role_id FK
    +TIMESTAMPTZ valid_from
    +TIMESTAMPTZ valid_until
    +BYTEA change_ref
}
class RolePermissionGrants {
    +UUID policy_id PK,FK
    +BIGINT role_id PK,FK
    +BIGINT permission_id PK,FK
    +TEXT effect
}
class PrincipalStoreScopes {
    +BIGINT scope_id PK
    +UUID policy_id FK
    +UUID principal_id FK
    +BIGINT store_id FK
    +TIMESTAMPTZ valid_from
    +TIMESTAMPTZ valid_until
    +BYTEA change_ref
}
class RoleM08BaseGrants {
    +UUID policy_id PK,FK
    +BIGINT role_id PK,FK
    +BIGINT base_permission_id PK,FK
    +TEXT effect
}
Principals "1" -- "0..*" DbLoginBindings : owns
Principals "1" -- "0..*" PrincipalStates : versions
DbLoginBindings "0..1" -- "0..*" PrincipalStates : selected_binding
PolicyVersions "1" -- "0..*" PrincipalStates : contains
PolicyVersions "1" -- "0..*" RoleStates : contains
Roles "1" -- "0..*" RoleStates : versions
PrincipalStates "1" -- "0..*" PrincipalRoleAssignments : assigned
RoleStates "1" -- "0..*" PrincipalRoleAssignments : role
RoleStates "1" -- "0..*" RolePermissionGrants : grants
Permissions "1" -- "0..*" RolePermissionGrants : defines
RoleStates "1" -- "0..*" RoleM08BaseGrants : grants
Permissions "1" -- "0..*" RoleM08BaseGrants : base
PrincipalStates "1" -- "0..*" PrincipalStoreScopes : scopes
Stores "1" -- "0..*" PrincipalStoreScopes : restricts
```

## 5. Policy lifecycle and audit classes

```mermaid
classDiagram
direction TB
class PolicyVersions {
    +UUID policy_id PK
    +BIGINT version_no UK
    +UUID parent_policy_id FK
    +UUID creator_principal_id FK
    +TIMESTAMPTZ created_at
    +TIMESTAMPTZ sealed_at
    +TEXT canonical_version
    +BYTEA content_digest
    +BYTEA semantic_contract_digest
    +BYTEA rpm_digest
    +BYTEA evaluator_digest
    +BYTEA trust_manifest_digest
    +BYTEA od_digest
    +BYTEA metric_digest
    +BYTEA output_digest
}
class PolicyApprovals {
    +BIGINT approval_id PK
    +UUID policy_id FK
    +UUID reviewer_principal_id FK
    +TEXT capacity
    +TEXT decision
    +BYTEA reviewed_digest
    +BYTEA trust_manifest_digest
    +BYTEA operator_evidence_ref
    +TIMESTAMPTZ decided_at
    +UUID nonce
    +TIMESTAMPTZ expires_at
}
class PolicyActivations {
    +BIGINT activation_id PK
    +UUID policy_id FK,UK
    +UUID prior_policy_id FK
    +BIGINT sequence UK
    +UUID actor_principal_id FK
    +BIGINT owner_approval_id FK
    +BIGINT security_approval_id FK
    +TEXT owner_capacity
    +TEXT security_capacity
    +TIMESTAMPTZ activated_at
    +BYTEA digest
}
class ActivePolicy {
    +INTEGER singleton_key PK
    +UUID policy_id FK
    +BIGINT activation_id FK
    +BIGINT generation FK
}
class RevocationEvents {
    +BIGINT event_id PK
    +BIGINT sequence UK
    +UUID principal_id FK
    +UUID actor_principal_id FK
    +TEXT type
    +UUID binding_id FK
    +TIMESTAMPTZ occurred_at
    +TEXT reason_code
    +BYTEA authorization_ref
    +UUID release_policy_id FK
    +BIGINT supersedes_event_id FK
}
class GrantAudit {
    +BIGINT audit_id PK
    +BIGINT audit_sequence UK
    +UUID actor_principal_id FK
    +UUID policy_id FK
    +BIGINT generation FK
    +UUID request_id
    +TEXT action_code
    +TEXT target_ref
    +TEXT outcome
    +TEXT reason_code
    +TIMESTAMPTZ occurred_at
    +BYTEA before_digest
    +BYTEA after_digest
    +BYTEA previous_digest
    +BYTEA event_digest
    +BYTEA trust_manifest_digest
    +UUID consumed_nonce
}
Principals "1" -- "0..*" PolicyVersions : creates
PolicyVersions "0..1" -- "0..*" PolicyVersions : parent
PolicyVersions "1" -- "0..*" PolicyApprovals : reviewed
Principals "1" -- "0..*" PolicyApprovals : reviewer
PolicyVersions "1" -- "0..1" PolicyActivations : activates
PolicyVersions "0..1" -- "0..*" PolicyActivations : prior
Principals "1" -- "0..*" PolicyActivations : actor
PolicyApprovals "1" -- "0..1" PolicyActivations : owner_approval
PolicyApprovals "1" -- "0..1" PolicyActivations : security_approval
PolicyActivations "1" -- "0..1" ActivePolicy : selects
Principals "1" -- "0..*" RevocationEvents : subject
Principals "1" -- "0..*" RevocationEvents : actor
DbLoginBindings "0..1" -- "0..1" RevocationEvents : retirement
PolicyVersions "0..1" -- "0..*" RevocationEvents : release_policy
RevocationEvents "0..1" -- "0..*" RevocationEvents : supersedes
Principals "0..1" -- "0..*" GrantAudit : actor
PolicyVersions "0..1" -- "0..*" GrantAudit : policy
PolicyActivations "0..1" -- "0..*" GrantAudit : generation
```

## 6. System class diagram — proposed application structure

```mermaid
classDiagram
direction TB
class AuthenticationService {
    +authenticate()
    +validateSession()
    +logout()
}
class SessionStore {
    +createSession()
    +invalidateSession()
}
class AnalysisController {
    +submitQuestion()
    +getEvidence()
}
class IntentAdapter {
    <<interface>>
    +extractIntent()
}
class DifyAdapter {
    +extractIntent()
}
class DirectLLMAdapter {
    +extractIntent()
}
class AuthorizationService {
    +checkChatPermission()
    +authorizeMetric()
    +validateStoreScope()
    +revalidatePermission()
}
class SecurityRegistry {
    +getActivePolicy()
    +resolvePrincipal()
    +resolveEffectiveGrants()
    +checkRevocation()
}
class MetricCatalog {
    +getMetricDefinition()
    +validateDimensions()
    +validateDependencies()
}
class QueryPlanner {
    +validateIntent()
    +buildQueryPlan()
}
class SQLCompiler {
    +compileTemplate()
    +bindParameters()
}
class DatabaseGateway {
    +resolveDBBinding()
    +executeReadOnly()
    +verifyConnection()
}
class MetricRepository {
    +getKPI()
    +getRanking()
    +comparePeriods()
    +diagnoseRevenue()
}
class CoverageValidator {
    +validateSnapshot()
    +checkCompleteness()
    +checkFreshness()
}
class ReconciliationService {
    +verifyRevenue()
    +verifyRefunds()
    +verifyContributions()
}
class EvidenceBuilder {
    +buildEvidence()
    +filterAuthorizedFields()
}
class ResponseBuilder {
    +buildResponse()
    +buildChartData()
    +buildExplanation()
}
class AuditService {
    +recordAuthorization()
    +recordDenial()
    +recordHandoff()
}
class AuthorizationGate {
    +recheckCurrentState()
    +authorizeHandoff()
    +enqueueBoundedResponse()
}
AnalysisController --> AuthenticationService
AuthenticationService --> SessionStore
AnalysisController --> IntentAdapter
AnalysisController --> AuthorizationService
AnalysisController --> QueryPlanner
AnalysisController --> SQLCompiler
AnalysisController --> DatabaseGateway
AnalysisController --> ResponseBuilder
AnalysisController --> AuditService
AnalysisController --> AuthorizationGate
IntentAdapter <|.. DifyAdapter
IntentAdapter <|.. DirectLLMAdapter
AuthorizationService --> SecurityRegistry
AuthorizationService --> MetricCatalog
QueryPlanner --> MetricCatalog
SQLCompiler --> MetricCatalog
DatabaseGateway --> MetricRepository
DatabaseGateway --> SecurityRegistry
ResponseBuilder --> CoverageValidator
ResponseBuilder --> ReconciliationService
ResponseBuilder --> EvidenceBuilder
EvidenceBuilder --> AuthorizationService
AuthorizationGate --> AuthorizationService
AuthorizationGate --> AuditService
```

Intent adapters are alternatives; selection remains governed by Issue #6. The compiler prepares a fixed, typed call to the approved database routine, never unrestricted model-generated SQL. Private coverage and reconciliation checks occur inside the database boundary; application services validate the permitted aggregate envelope without privileged raw fact access. The repository calls qp_api only. The local session store is in memory, not an additional PostgreSQL table. The gate is a proposed single-process control boundary under Documents 26/35/37, subject to remaining security review.

## 7. Sequence diagram — authorized and denied revenue query

```mermaid
sequenceDiagram
    actor U as User
    participant R as React
    participant F as FastAPI
    participant A as AuthorizationService
    participant I as IntentAdapter
    participant P as PostgreSQL qp_api
    participant G as AuthorizationGate
    participant C as Gateway control and audit
    U->>R: What is our revenue last month?
    R->>F: Question and session
    F->>A: Validate session and chat.use
    alt No chat permission
        A-->>F: Deny
        F-->>R: Safe 401 or 403
    else Chat authorized
        F->>I: Minimized question and generic catalog
        I-->>F: Untrusted typed intent candidate
        F->>A: Validate metric, operation, scope and dependencies
        alt Invalid or unauthorized
            A-->>F: Deny or clarify
            F-->>R: Safe response without business SQL
        else Authorized plan
            F->>P: Dedicated read-only transaction and fixed kpi call
            P->>P: Resolve session_user and current policy
            P->>P: Validate scope, snapshot, coverage and M04
            P-->>F: Authorized bounded aggregate or safe failure
            F->>F: Buffer permitted deterministic response
            F->>G: Acquire final authorization gate
            G->>C: Fresh current-state and expiry check
            alt Current authority valid
                G->>C: Commit mandatory authorization audit
                C-->>G: Durable commit
                G->>G: Recheck expiry and deny latch
                alt Gate, expiry and enqueue checks pass
                    G->>G: Enqueue complete bounded response
                    G-->>F: Handoff authorized
                    F-->>R: Permitted result after transport checks
                    R-->>U: Render result
                else Timeout or stale state
                    G-->>F: Suppress buffered result
                    F-->>R: Safe failure
                end
            else Revoked, expired or audit unavailable
                G-->>F: Suppress buffered result
                F-->>R: Safe denial
            end
        end
    end
```

No model-generated SQL, raw event rows, streaming response or shared answer cache. A missing or stale required feed cannot become a numeric zero. Audit commit is not proof of delivery. Actual gate/control signatures, direct DB boundary and recovery behavior remain subject to DB-B02–04 review.

## 8. UML relationship notation

```mermaid
classDiagram
class Whole
class Part
class Aggregate
class Member
class Parent
class Child
class Contract {
    <<interface>>
}
class Implementation
class Caller
class Service
class Order
class OrderLine
Order "1" -- "0..*" OrderLine : association
Whole *-- Part : composition
Aggregate o-- Member : aggregation
Parent <|-- Child : inheritance
Contract <|.. Implementation : realization
Caller ..> Service : dependency
```

Notation examples only. Physical FK relationships are shown as associations rather than composition because historical retention prohibits assuming cascade deletion. Multiplicity expresses structural cardinality, not all business conditions: completed orders and confirmed refunds require eligible lines even where structural multiplicity permits zero.

**Status:** supplementary diagrams only; no changes to approved metrics, OD decisions, RPM, 16-object Model A or PostgreSQL Option A. Document 37 remains the exact physical design review candidate. No DDL, migrations, credentials, data generation, code or test execution authorized by this publication.

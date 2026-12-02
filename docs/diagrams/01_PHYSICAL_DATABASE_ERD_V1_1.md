# Physical database ER diagrams — v1.1

**Design companion, FOR REVIEW; database implementation NO-GO.** Source: [Document 37](https://github.com/LCK0629/dify_quertPilot/blob/00ace8ff7080ac3a8dd7f7e5874b5bcdc9e2874d/docs/phase-1/37_PHYSICAL_DATABASE_DESIGN_V1_1_FINAL_REVIEW.md). Related [Issue #5](https://github.com/LCK0629/dify_quertPilot/issues/5). [UML diagrams](02_UML_DESIGN_V1_1.md).

All 39 proposed storage tables appear in the detailed diagrams. Diagrams use PostgreSQL type families for readability; exact widths, nullability, composite keys, checks and review blockers are governed by Document 37. No schema, SQL migration or implementation approval is implied. PK = primary key, FK = foreign key, UK = unique key. Some referenced tables appear as context nodes across diagram boundaries.

## 1. Overall ERD (selected cross-domain relationships)

```mermaid
erDiagram
    STORES ||--o{ ORDERS : originates
    SALES_CHANNELS ||--o{ ORDERS : channel
    PRODUCTS ||--o{ ORDER_LINES : sold
    ORDERS ||--o{ ORDER_LINES : contains
    ORDERS ||--o{ REFUNDS : original
    REFUNDS ||--o{ REFUND_LINES : contains
    ORDER_LINES ||--o{ REFUND_LINES : references
    REFUND_LINES ||--o{ REFUND_ADJUSTMENTS : reverses
    DATA_BATCHES ||--o| DATA_SNAPSHOTS : cutoff
    DATA_SNAPSHOTS ||--o{ EXPECTED_COVERAGE : declares
    EXPECTED_COVERAGE ||--o| DATA_COVERAGE : validates
    PRINCIPALS ||--o{ DB_LOGIN_BINDINGS : binds
    PRINCIPALS ||--o{ PRINCIPAL_STATES : versions
    PRINCIPAL_STATES ||--o{ PRINCIPAL_STORE_SCOPES : grants
    STORES ||--o{ PRINCIPAL_STORE_SCOPES : restricts
    PRINCIPAL_STATES ||--o{ PRINCIPAL_ROLE_ASSIGNMENTS : assigned
    ROLE_STATES ||--o{ PRINCIPAL_ROLE_ASSIGNMENTS : maps
    ROLES ||--o{ ROLE_STATES : versions
    ROLE_STATES ||--o{ ROLE_PERMISSION_GRANTS : grants
    PERMISSIONS ||--o{ ROLE_PERMISSION_GRANTS : defines
    ROLE_STATES ||--o{ ROLE_M08_BASE_GRANTS : bases
    POLICY_VERSIONS ||--o{ PRINCIPAL_STATES : governs
    POLICY_VERSIONS ||--o{ ROLE_STATES : governs
    POLICY_VERSIONS ||--o{ POLICY_APPROVALS : reviewed
    POLICY_VERSIONS ||--o| POLICY_ACTIVATIONS : activates
    POLICY_ACTIVATIONS ||--o| ACTIVE_POLICY : selects
    PRINCIPALS ||--o{ REVOCATION_EVENTS : subject
    PRINCIPALS o|--o{ GRANT_AUDIT : actor
```

## 2. Retail identities

```mermaid
erDiagram
    STORES ||--o{ ORDERS : originates
    SALES_CHANNELS ||--o{ ORDERS : channel
    ORDERS ||--o{ ORDER_LINES : contains
    PRODUCTS ||--o{ ORDER_LINES : sold
    ORDERS ||--o{ REFUNDS : original
    REFUNDS ||--o{ REFUND_LINES : contains
    ORDER_LINES ||--o{ REFUND_LINES : same_order
    REFUND_LINES ||--o{ REFUND_ADJUSTMENTS : reverses
    DATA_BATCHES ||--o{ REFUND_ADJUSTMENTS : publishes
    DATA_BATCHES ||--o{ STORES : first_batch
    DATA_BATCHES ||--o{ SALES_CHANNELS : first_batch
    DATA_BATCHES ||--o{ CATEGORIES : first_batch
    DATA_BATCHES ||--o{ PRODUCTS : first_batch
    DATA_BATCHES ||--o{ ORDERS : first_batch
    DATA_BATCHES ||--o{ ORDER_LINES : first_batch
    DATA_BATCHES ||--o{ REFUNDS : first_batch
    DATA_BATCHES ||--o{ REFUND_LINES : first_batch

    STORES {
        bigint store_id PK
        varchar store_code UK
        varchar source_system
        varchar source_record_key
        bigint first_batch_id FK
    }

    SALES_CHANNELS {
        bigint channel_id PK
        varchar channel_code UK
        varchar source_system
        varchar source_record_key
        bigint first_batch_id FK
    }

    CATEGORIES {
        bigint category_id PK
        varchar category_code UK
        varchar source_system
        varchar source_record_key
        bigint first_batch_id FK
    }

    PRODUCTS {
        bigint product_id PK
        varchar sku UK
        varchar source_system
        varchar source_record_key
        bigint first_batch_id FK
    }

    ORDERS {
        bigint order_id PK
        varchar order_number UK
        bigint store_id FK
        bigint channel_id FK
        varchar source_system
        varchar source_record_key
        bigint first_batch_id FK
    }

    ORDER_LINES {
        bigint line_id PK
        bigint order_id FK
        bigint product_id FK
        integer line_number
        varchar source_system
        varchar source_record_key
        bigint first_batch_id FK
    }

    REFUNDS {
        bigint refund_id PK
        varchar refund_number UK
        bigint order_id FK
        varchar source_system
        varchar source_record_key
        bigint first_batch_id FK
    }

    REFUND_LINES {
        bigint refund_line_id PK
        bigint refund_id FK
        bigint order_id FK
        bigint original_line_id FK
        varchar source_system
        varchar source_record_key
        bigint first_batch_id FK
    }

    REFUND_ADJUSTMENTS {
        bigint adjustment_id PK
        varchar adjustment_number UK
        varchar source_system
        varchar source_record_key
        bigint batch_id FK
        bigint refund_line_id FK
        timestamptz adjustment_at
        numeric signed_amount
        text reason
    }

```

## 3. Immutable revisions

```mermaid
erDiagram
    STORES ||--o{ STORES_REV : versions
    SALES_CHANNELS ||--o{ SALES_CHANNELS_REV : versions
    CATEGORIES ||--o{ CATEGORIES_REV : versions
    PRODUCTS ||--o{ PRODUCTS_REV : versions
    ORDERS ||--o{ ORDERS_REV : versions
    ORDER_LINES ||--o{ ORDER_LINES_REV : versions
    REFUNDS ||--o{ REFUNDS_REV : versions
    REFUND_LINES ||--o{ REFUND_LINES_REV : versions
    CATEGORIES ||--o{ PRODUCTS_REV : current_category
    CATEGORIES ||--o{ ORDER_LINES_REV : category_at_sale
    DATA_BATCHES ||--o{ STORES_REV : revision_batch
    DATA_BATCHES ||--o{ SALES_CHANNELS_REV : revision_batch
    DATA_BATCHES ||--o{ CATEGORIES_REV : revision_batch
    DATA_BATCHES ||--o{ PRODUCTS_REV : revision_batch
    DATA_BATCHES ||--o{ ORDERS_REV : revision_batch
    DATA_BATCHES ||--o{ ORDER_LINES_REV : revision_batch
    DATA_BATCHES ||--o{ REFUNDS_REV : revision_batch
    DATA_BATCHES ||--o{ REFUND_LINES_REV : revision_batch

    STORES_REV {
        bigint store_id PK,FK
        integer revision_number PK
        varchar store_name
        varchar region
        date opened_on
        date closed_on
        text status
        bigint batch_id FK
        timestamptz recorded_at
        varchar source_revision_key
    }

    SALES_CHANNELS_REV {
        bigint channel_id PK,FK
        integer revision_number PK
        varchar channel_name
        text status
        bigint batch_id FK
        timestamptz recorded_at
        varchar source_revision_key
    }

    CATEGORIES_REV {
        bigint category_id PK,FK
        integer revision_number PK
        varchar category_name
        text description
        text status
        bigint batch_id FK
        timestamptz recorded_at
        varchar source_revision_key
    }

    PRODUCTS_REV {
        bigint product_id PK,FK
        integer revision_number PK
        bigint category_id FK
        varchar product_name
        numeric current_list_price
        text status
        timestamptz created_at
        bigint batch_id FK
        timestamptz recorded_at
        varchar source_revision_key
    }

    ORDERS_REV {
        bigint order_id PK,FK
        integer revision_number PK
        text status
        timestamptz ordered_at
        timestamptz completed_at
        timestamptz cancelled_at
        varchar currency_code
        text header_discount_kind
        numeric header_discount
        numeric source_net_total
        bigint batch_id FK
        timestamptz recorded_at
        varchar source_revision_key
    }

    ORDER_LINES_REV {
        bigint line_id PK,FK
        integer revision_number PK
        bigint category_at_sale_id FK
        integer quantity
        numeric unit_list_price
        numeric line_discount
        numeric header_discount_allocated
        bigint batch_id FK
        timestamptz recorded_at
        varchar source_revision_key
    }

    REFUNDS_REV {
        bigint refund_id PK,FK
        integer revision_number PK
        timestamptz requested_at
        timestamptz confirmed_at
        text status
        varchar reason_code
        numeric source_merchandise_total
        bigint batch_id FK
        timestamptz recorded_at
        varchar source_revision_key
    }

    REFUND_LINES_REV {
        bigint refund_line_id PK,FK
        integer revision_number PK
        integer refund_quantity
        numeric refund_amount
        text refund_kind
        bigint batch_id FK
        timestamptz recorded_at
        varchar source_revision_key
    }

```

## 4. Ingestion and governance

```mermaid
erDiagram
    DATA_BATCHES ||--o{ STAGING_RECORDS : receives
    STAGING_RECORDS ||--o{ REJECTED_RECORDS : rejected
    STORES o|--o{ REJECTED_RECORDS : affected
    SALES_CHANNELS o|--o{ REJECTED_RECORDS : affected
    DATA_BATCHES o|--o{ REJECTED_RECORDS : resolves
    DATA_BATCHES ||--o| DATA_SNAPSHOTS : cutoff
    DATA_SNAPSHOTS o|--o{ DATA_SNAPSHOTS : supersedes
    DATA_SNAPSHOTS ||--o{ EXPECTED_COVERAGE : declares
    STORES ||--o{ EXPECTED_COVERAGE : store
    SALES_CHANNELS ||--o{ EXPECTED_COVERAGE : channel
    EXPECTED_COVERAGE ||--o| DATA_COVERAGE : observed

    STAGING_RECORDS {
        bigint staging_id PK
        bigint batch_id FK
        varchar source_system
        text object_code
        varchar source_record_key
        varchar source_revision_key
        jsonb payload
        bytea payload_digest
        timestamptz received_at
    }

    REJECTED_RECORDS {
        bigint rejection_id PK
        bigint staging_id FK
        text reason_code
        timestamptz rejected_at
        bigint affected_store_id FK
        bigint affected_channel_id FK
        date affected_start
        date affected_end
        bigint resolved_batch_id FK
    }

    DATA_BATCHES {
        bigint batch_id PK
        varchar batch_code UK
        varchar source_name
        varchar source_version
        timestamptz ingested_at
        timestamptz published_at
        bigint publish_sequence UK
        text status
        bytea source_checksum
        bytea control_manifest_digest
    }

    DATA_SNAPSHOTS {
        bigint snapshot_id PK
        bigint max_publish_sequence FK,UK
        timestamptz snapshot_at
        varchar metric_version
        varchar data_model_version
        bigint supersedes_snapshot_id FK
        text restatement_reason
        bytea snapshot_digest
    }

    EXPECTED_COVERAGE {
        bigint snapshot_id PK,FK
        bigint store_id PK,FK
        bigint channel_id PK,FK
        date business_date PK
        text feed_type PK
        boolean applicable
        bytea applicability_ref
    }

    DATA_COVERAGE {
        bigint snapshot_id PK,FK
        bigint store_id PK,FK
        bigint channel_id PK,FK
        date business_date PK,FK
        text feed_type PK,FK
        text coverage_status
        text finality_status
        timestamptz source_watermark
        text reason
        bytea source_control_digest
        bytea observed_control_digest
    }

```

## 5. Security identity and RBAC

```mermaid
erDiagram
    PRINCIPALS ||--o{ DB_LOGIN_BINDINGS : owns
    PRINCIPALS ||--o{ PRINCIPAL_STATES : versions
    DB_LOGIN_BINDINGS o|--o{ PRINCIPAL_STATES : selected_binding
    POLICY_VERSIONS ||--o{ PRINCIPAL_STATES : contains
    POLICY_VERSIONS ||--o{ ROLE_STATES : contains
    ROLES ||--o{ ROLE_STATES : versions
    PRINCIPAL_STATES ||--o{ PRINCIPAL_ROLE_ASSIGNMENTS : assigned
    ROLE_STATES ||--o{ PRINCIPAL_ROLE_ASSIGNMENTS : role
    ROLE_STATES ||--o{ ROLE_PERMISSION_GRANTS : grants
    PERMISSIONS ||--o{ ROLE_PERMISSION_GRANTS : defines
    ROLE_STATES ||--o{ ROLE_M08_BASE_GRANTS : grants
    PERMISSIONS ||--o{ ROLE_M08_BASE_GRANTS : base
    PRINCIPAL_STATES ||--o{ PRINCIPAL_STORE_SCOPES : scopes
    STORES ||--o{ PRINCIPAL_STORE_SCOPES : restricts

    PRINCIPALS {
        uuid principal_id PK
        text issuer
        text subject
        text kind
        timestamptz created_at
    }

    DB_LOGIN_BINDINGS {
        uuid binding_id PK
        uuid principal_id FK
        uuid cluster_id
        text db_role_name
        bigint db_role_oid
        bigint credential_generation
        timestamptz valid_from
        timestamptz valid_until
        bytea provisioning_ref
    }

    ROLES {
        bigint role_id PK
        text role_code UK
        text template_family
        timestamptz created_at
    }

    PERMISSIONS {
        bigint permission_id PK
        text permission_code UK
        text kind
        text metric_id
        bytea meaning_digest
    }

    PRINCIPAL_STATES {
        uuid policy_id PK,FK
        uuid principal_id PK,FK
        uuid binding_id FK
        text status
        text alias
    }

    ROLE_STATES {
        uuid policy_id PK,FK
        bigint role_id PK,FK
        text status
        bytea template_digest
    }

    PRINCIPAL_ROLE_ASSIGNMENTS {
        bigint assignment_id PK
        uuid policy_id FK
        uuid principal_id FK
        bigint role_id FK
        timestamptz valid_from
        timestamptz valid_until
        bytea change_ref
    }

    ROLE_PERMISSION_GRANTS {
        uuid policy_id PK,FK
        bigint role_id PK,FK
        bigint permission_id PK,FK
        text effect
    }

    PRINCIPAL_STORE_SCOPES {
        bigint scope_id PK
        uuid policy_id FK
        uuid principal_id FK
        bigint store_id FK
        timestamptz valid_from
        timestamptz valid_until
        bytea change_ref
    }

    ROLE_M08_BASE_GRANTS {
        uuid policy_id PK,FK
        bigint role_id PK,FK
        bigint base_permission_id PK,FK
        text effect
    }

```

## 6. Security policy lifecycle and audit

```mermaid
erDiagram
    PRINCIPALS ||--o{ POLICY_VERSIONS : creates
    POLICY_VERSIONS o|--o{ POLICY_VERSIONS : parent
    POLICY_VERSIONS ||--o{ POLICY_APPROVALS : reviewed
    PRINCIPALS ||--o{ POLICY_APPROVALS : reviewer
    POLICY_VERSIONS ||--o| POLICY_ACTIVATIONS : activates
    POLICY_VERSIONS o|--o{ POLICY_ACTIVATIONS : prior
    PRINCIPALS ||--o{ POLICY_ACTIVATIONS : actor
    POLICY_APPROVALS ||--o| POLICY_ACTIVATIONS : owner_approval
    POLICY_APPROVALS ||--o| POLICY_ACTIVATIONS : security_approval
    POLICY_ACTIVATIONS ||--o| ACTIVE_POLICY : selects
    PRINCIPALS ||--o{ REVOCATION_EVENTS : subject
    PRINCIPALS ||--o{ REVOCATION_EVENTS : actor
    DB_LOGIN_BINDINGS o|--o| REVOCATION_EVENTS : retirement
    POLICY_VERSIONS o|--o{ REVOCATION_EVENTS : release_policy
    REVOCATION_EVENTS o|--o{ REVOCATION_EVENTS : supersedes
    PRINCIPALS o|--o{ GRANT_AUDIT : actor
    POLICY_VERSIONS o|--o{ GRANT_AUDIT : policy
    POLICY_ACTIVATIONS o|--o{ GRANT_AUDIT : generation

    POLICY_VERSIONS {
        uuid policy_id PK
        bigint version_no UK
        uuid parent_policy_id FK
        uuid creator_principal_id FK
        timestamptz created_at
        timestamptz sealed_at
        text canonical_version
        bytea content_digest
        bytea semantic_contract_digest
        bytea rpm_digest
        bytea evaluator_digest
        bytea trust_manifest_digest
        bytea od_digest
        bytea metric_digest
        bytea output_digest
    }

    POLICY_APPROVALS {
        bigint approval_id PK
        uuid policy_id FK
        uuid reviewer_principal_id FK
        text capacity
        text decision
        bytea reviewed_digest
        bytea trust_manifest_digest
        bytea operator_evidence_ref
        timestamptz decided_at
        uuid nonce
        timestamptz expires_at
    }

    POLICY_ACTIVATIONS {
        bigint activation_id PK
        uuid policy_id FK,UK
        uuid prior_policy_id FK
        bigint sequence UK
        uuid actor_principal_id FK
        bigint owner_approval_id FK
        bigint security_approval_id FK
        text owner_capacity
        text security_capacity
        timestamptz activated_at
        bytea digest
    }

    ACTIVE_POLICY {
        integer singleton_key PK
        uuid policy_id FK
        bigint activation_id FK
        bigint generation FK
    }

    REVOCATION_EVENTS {
        bigint event_id PK
        bigint sequence UK
        uuid principal_id FK
        uuid actor_principal_id FK
        text type
        uuid binding_id FK
        timestamptz occurred_at
        text reason_code
        bytea authorization_ref
        uuid release_policy_id FK
        bigint supersedes_event_id FK
    }

    GRANT_AUDIT {
        bigint audit_id PK
        bigint audit_sequence UK
        uuid actor_principal_id FK
        uuid policy_id FK
        bigint generation FK
        uuid request_id
        text action_code
        text target_ref
        text outcome
        text reason_code
        timestamptz occurred_at
        bytea before_digest
        bytea after_digest
        bytea previous_digest
        bytea event_digest
        bytea trust_manifest_digest
        uuid consumed_nonce
    }

```

## 7. Constraints not expressible by simple ERD lines

- Refund lines use both composite FKs (order_id, refund_id) and (order_id, original_line_id); both must reference the same order. Product current category and category-at-sale belong to revision tables, not the stable identity.
- Revision primary keys are (parent_id, revision_number); each parent/batch and parent/source revision key is unique. Select versions at the pinned published cutoff before status filtering.
- Coverage uses the five-column composite key (snapshot, store, channel, date, feed). Expected scope is independent of actual transactions; missing coverage does not equal zero.
- Security composite FKs bind policy_id to principal/role states; binding references match the principal; approval references bind the exact policy, digest and reviewer capacity; active pointer matches activation and generation. See Document 37 for complete key tuples and temporal checks.
- Completed orders and confirmed refunds must have eligible lines; terminal binding retirement cannot be undone by principal RELEASE. These and financial prefix caps require protected transaction validation in addition to keys.

Table totals: retail identities/events 9 + revisions 8 + ingestion 2 + governance 4 + security 16 = 39 proposed tables. Analytics and qp_api are interfaces, not storage tables. No new design decision approved by this companion.

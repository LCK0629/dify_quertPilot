-- QueryPilot AI — DB-01 local-only, disposable PostgreSQL prototype.
-- Authorized by QP-DEC-DB-PROTOTYPE-001. NO production/trusted analytics.
-- IMPORTANT: run with psql -X -v ON_ERROR_STOP=1 -1 -d qp_local_prototype.
-- No CREATE ROLE, GRANT, REVOKE, Dify, API or cross-database access.
--
-- This intentionally implements a LIMITED projection of Document 37's retail
-- entity grains, not the full immutable revision/publisher/16-registry design.
-- Never deploy or run against the approved/future QueryPilot production DB.

DO $$
BEGIN
  IF current_database() <> 'qp_local_prototype' THEN
    RAISE EXCEPTION 'DB-01 is restricted to database qp_local_prototype';
  END IF;
END;
$$;

CREATE SCHEMA IF NOT EXISTS qp_proto;

CREATE TABLE IF NOT EXISTS qp_proto.stores (
  store_id bigint PRIMARY KEY,
  store_code varchar(30) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS qp_proto.sales_channels (
  channel_id bigint PRIMARY KEY,
  channel_code varchar(30) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS qp_proto.categories (
  category_id bigint PRIMARY KEY,
  category_code varchar(30) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS qp_proto.products (
  product_id bigint PRIMARY KEY,
  sku varchar(50) NOT NULL UNIQUE,
  category_id bigint NOT NULL REFERENCES qp_proto.categories(category_id)
);

CREATE TABLE IF NOT EXISTS qp_proto.orders (
  order_id bigint PRIMARY KEY,
  order_number varchar(50) NOT NULL UNIQUE,
  store_id bigint NOT NULL REFERENCES qp_proto.stores(store_id),
  channel_id bigint NOT NULL REFERENCES qp_proto.sales_channels(channel_id),
  status text NOT NULL CHECK (status IN ('PENDING','COMPLETED','CANCELLED')),
  completed_at timestamptz,
  CHECK ((status='COMPLETED') = (completed_at IS NOT NULL)),
  UNIQUE(order_id,store_id)
);

CREATE TABLE IF NOT EXISTS qp_proto.order_lines (
  line_id bigint PRIMARY KEY,
  order_id bigint NOT NULL REFERENCES qp_proto.orders(order_id),
  line_number integer NOT NULL CHECK(line_number > 0),
  product_id bigint NOT NULL REFERENCES qp_proto.products(product_id),
  category_at_sale_id bigint NOT NULL REFERENCES qp_proto.categories(category_id),
  quantity integer NOT NULL CHECK (quantity > 0),
  unit_list_price numeric(18,2) NOT NULL CHECK (unit_list_price >= 0),
  line_discount numeric(18,2) NOT NULL CHECK (line_discount >= 0),
  header_discount_allocated numeric(18,2) NOT NULL CHECK (header_discount_allocated >= 0),
  CHECK (line_discount + header_discount_allocated <= quantity * unit_list_price),
  UNIQUE (order_id,line_id),
  UNIQUE (order_id,line_number)
);

CREATE TABLE IF NOT EXISTS qp_proto.refunds (
  refund_id bigint PRIMARY KEY,
  refund_number varchar(50) NOT NULL UNIQUE,
  order_id bigint NOT NULL REFERENCES qp_proto.orders(order_id),
  status text NOT NULL CHECK (status IN ('PENDING','CONFIRMED','REJECTED','CANCELLED')),
  confirmed_at timestamptz,
  CHECK ((status='CONFIRMED') = (confirmed_at IS NOT NULL)),
  UNIQUE (refund_id,order_id)
);

CREATE TABLE IF NOT EXISTS qp_proto.refund_lines (
  refund_line_id bigint PRIMARY KEY,
  refund_id bigint NOT NULL,
  order_id bigint NOT NULL,
  original_line_id bigint NOT NULL,
  refund_quantity integer NOT NULL CHECK (refund_quantity >= 0),
  refund_amount numeric(18,2) NOT NULL CHECK (refund_amount > 0),
  refund_kind text NOT NULL CHECK (refund_kind IN ('QUANTITY_RETURN','VALUE_ONLY')),
  CHECK ((refund_kind='VALUE_ONLY' AND refund_quantity=0)
         OR (refund_kind='QUANTITY_RETURN' AND refund_quantity>0)),
  FOREIGN KEY (refund_id,order_id)
    REFERENCES qp_proto.refunds(refund_id,order_id),
  FOREIGN KEY (order_id,original_line_id)
    REFERENCES qp_proto.order_lines(order_id,line_id),
  UNIQUE (refund_id,original_line_id)
);

CREATE TABLE IF NOT EXISTS qp_proto.refund_adjustments (
  adjustment_id bigint PRIMARY KEY,
  adjustment_number varchar(50) NOT NULL UNIQUE,
  refund_line_id bigint NOT NULL REFERENCES qp_proto.refund_lines(refund_line_id),
  adjustment_at timestamptz NOT NULL,
  signed_amount numeric(18,2) NOT NULL CHECK (signed_amount < 0)
);

-- Independent expected cells in real design are sourced from a signed manifest.
-- This toy fixture declares expectations explicitly; it cannot attest that a
-- real source feed is complete. It is therefore NOT a production finality proof.
CREATE TABLE IF NOT EXISTS qp_proto.expected_coverage (
  business_date date NOT NULL,
  store_id bigint NOT NULL REFERENCES qp_proto.stores(store_id),
  channel_id bigint NOT NULL REFERENCES qp_proto.sales_channels(channel_id),
  feed_type text NOT NULL CHECK (feed_type IN ('SALES','REFUNDS','ADJUSTMENTS')),
  expected_count bigint NOT NULL CHECK (expected_count>=0),
  expected_effect numeric(18,2) NOT NULL,
  PRIMARY KEY (business_date,store_id,channel_id,feed_type)
);

CREATE TABLE IF NOT EXISTS qp_proto.observed_coverage (
  business_date date NOT NULL,
  store_id bigint NOT NULL,
  channel_id bigint NOT NULL,
  feed_type text NOT NULL,
  observed_count bigint NOT NULL CHECK (observed_count>=0),
  observed_effect numeric(18,2) NOT NULL,
  coverage_state text NOT NULL CHECK (coverage_state IN ('FINAL','PARTIAL','MISSING')),
  source_watermark timestamptz NOT NULL,
  PRIMARY KEY (business_date,store_id,channel_id,feed_type),
  FOREIGN KEY(business_date,store_id,channel_id,feed_type)
    REFERENCES qp_proto.expected_coverage
    (business_date,store_id,channel_id,feed_type)
);

-- Critical fanout avoidance: three independent event branches, UNION ALL.
-- Refunds are recognized on confirmation date, sales on completion date.
CREATE OR REPLACE VIEW qp_proto.merchandise_events AS
SELECT
  'SALES'::text AS feed_type, o.store_id, o.channel_id,
  l.category_at_sale_id AS category_id, o.completed_at AS event_at,
  (l.quantity * l.unit_list_price)::numeric AS m01,
  (l.line_discount + l.header_discount_allocated)::numeric AS m02,
  0::numeric AS m03,
  (l.quantity * l.unit_list_price
     - l.line_discount - l.header_discount_allocated)::numeric AS effect
FROM qp_proto.orders o
JOIN qp_proto.order_lines l ON l.order_id = o.order_id
WHERE o.status = 'COMPLETED'
UNION ALL
SELECT
  'REFUNDS', o.store_id, o.channel_id, l.category_at_sale_id, r.confirmed_at,
  0::numeric, 0::numeric, rl.refund_amount::numeric,
  (-rl.refund_amount)::numeric
FROM qp_proto.refunds r
JOIN qp_proto.refund_lines rl ON rl.refund_id=r.refund_id AND rl.order_id=r.order_id
JOIN qp_proto.order_lines l ON l.line_id=rl.original_line_id AND l.order_id=rl.order_id
JOIN qp_proto.orders o ON o.order_id=r.order_id
WHERE r.status='CONFIRMED' AND o.status='COMPLETED'
UNION ALL
SELECT
  'ADJUSTMENTS', o.store_id, o.channel_id, l.category_at_sale_id, a.adjustment_at,
  0::numeric, 0::numeric, a.signed_amount::numeric,
  (-a.signed_amount)::numeric
FROM qp_proto.refund_adjustments a
JOIN qp_proto.refund_lines rl ON rl.refund_line_id=a.refund_line_id
JOIN qp_proto.refunds r ON r.refund_id=rl.refund_id
JOIN qp_proto.order_lines l ON l.line_id=rl.original_line_id AND l.order_id=rl.order_id
JOIN qp_proto.orders o ON o.order_id=r.order_id
WHERE r.status='CONFIRMED' AND o.status='COMPLETED';

-- Prototype's only guarded month query. It is deliberately SECURITY INVOKER
-- (no SECURITY DEFINER, no GRANTs). p_store_id is a FILTER, NOT authorization.
-- NEVER connect this function to FastAPI/LLM or a real user identity.
CREATE OR REPLACE FUNCTION qp_proto.monthly_metrics(
  p_month date, p_store_id bigint DEFAULT NULL
)
RETURNS TABLE (
  report_status text,
  m01_gross numeric,
  m02_discounts numeric,
  m03_refunds numeric,
  m04_net numeric
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, qp_proto
AS $$
DECLARE
  next_month date;
  start_ts timestamptz;
  end_ts timestamptz;
  all_cells bigint;
  good_cells bigint;
  gross_total numeric;
  discount_total numeric;
  refund_total numeric;
BEGIN
  IF p_month IS NULL OR p_month <> date_trunc('month', p_month)::date THEN
    RAISE EXCEPTION 'p_month must be the first calendar day of a month';
  END IF;
  IF p_store_id IS NOT NULL
     AND NOT EXISTS(SELECT 1 FROM qp_proto.stores WHERE store_id=p_store_id) THEN
    RAISE EXCEPTION 'Unknown prototype store ID';
  END IF;
  next_month := (p_month + interval '1 month')::date;
  start_ts := p_month::timestamp AT TIME ZONE 'Asia/Singapore';
  end_ts := next_month::timestamp AT TIME ZONE 'Asia/Singapore';

  -- Cross-join expected date/store/channel/feed universe, not observed rows.
  -- An absent entire manifest, a missing row, PARTIAL status or mismatched
  -- control amounts is NOT treated as a true-zero month.
  SELECT count(*),
         count(*) FILTER (
           WHERE e.business_date IS NOT NULL
             AND o.business_date IS NOT NULL
             AND o.coverage_state='FINAL'
             AND o.observed_count=e.expected_count
             AND o.observed_effect=e.expected_effect
             AND actuals.actual_count=o.observed_count
             AND actuals.actual_effect=o.observed_effect
         )
  INTO all_cells, good_cells
  FROM generate_series(p_month::timestamp,
                       (next_month-1)::timestamp,
                       interval '1 day') d(day)
  CROSS JOIN qp_proto.stores s
  CROSS JOIN qp_proto.sales_channels ch
  CROSS JOIN (VALUES ('SALES'),('REFUNDS'),('ADJUSTMENTS')) ft(feed_type)
  LEFT JOIN qp_proto.expected_coverage e
    ON e.business_date=d.day::date AND e.store_id=s.store_id
       AND e.channel_id=ch.channel_id AND e.feed_type=ft.feed_type
  LEFT JOIN qp_proto.observed_coverage o
    ON o.business_date=e.business_date AND o.store_id=e.store_id
       AND o.channel_id=e.channel_id AND o.feed_type=e.feed_type
  LEFT JOIN LATERAL (
    -- Prototype-only source reconciliation; expensive for real scale.
    SELECT count(*) AS actual_count,
           coalesce(sum(ev.effect),0) AS actual_effect
    FROM qp_proto.merchandise_events ev
    WHERE ev.store_id=s.store_id AND ev.channel_id=ch.channel_id
      AND ev.feed_type=ft.feed_type
      AND (ev.event_at AT TIME ZONE 'Asia/Singapore')::date=d.day::date
  ) actuals ON true
  WHERE p_store_id IS NULL OR s.store_id=p_store_id;

  IF all_cells=0 OR all_cells <> good_cells THEN
    RETURN QUERY SELECT 'insufficient_data'::text,
                        NULL::numeric,NULL::numeric,NULL::numeric,NULL::numeric;
    RETURN;
  END IF;

  SELECT coalesce(sum(ev.m01),0),coalesce(sum(ev.m02),0),
         coalesce(sum(ev.m03),0)
  INTO gross_total, discount_total, refund_total
  FROM qp_proto.merchandise_events ev
  WHERE ev.event_at >= start_ts AND ev.event_at < end_ts
    AND (p_store_id IS NULL OR ev.store_id=p_store_id);

  RETURN QUERY SELECT 'ok'::text,
                      gross_total,discount_total,refund_total,
                      gross_total-discount_total-refund_total;
END;
$$;

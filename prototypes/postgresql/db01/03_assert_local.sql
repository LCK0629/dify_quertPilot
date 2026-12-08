-- DB-01 isolated PostgreSQL SQL assertions; local fixture only.
-- Run AFTER 01_schema.sql + 02_seed_fictional.sql.
-- psql -X -v ON_ERROR_STOP=1 -d qp_local_prototype -f 03_assert_local.sql
-- Do NOT use psql -1: the negative cases intentionally ROLLBACK.
DO $$
BEGIN
  IF current_database() <> 'qp_local_prototype' THEN
    RAISE EXCEPTION 'Refusing DB-01 tests outside qp_local_prototype';
  END IF;
END;
$$;

\echo 'DB-01: exact M01-M04, September and October (SGT)'
DO $$
DECLARE
  r record;
BEGIN
  SELECT * INTO r FROM qp_proto.monthly_metrics('2026-09-01');
  IF r.report_status IS DISTINCT FROM 'ok'
    OR r.m01_gross IS DISTINCT FROM 150.00
    OR r.m02_discounts IS DISTINCT FROM 0.00
    OR r.m03_refunds IS DISTINCT FROM 0.00
    OR r.m04_net IS DISTINCT FROM 150.00
  THEN RAISE EXCEPTION 'September M01-M04 mismatch: %',row_to_json(r); END IF;

  SELECT * INTO r FROM qp_proto.monthly_metrics('2026-10-01');
  IF r.report_status IS DISTINCT FROM 'ok'
    OR r.m01_gross IS DISTINCT FROM 150.00
    OR r.m02_discounts IS DISTINCT FROM 10.00
    OR r.m03_refunds IS DISTINCT FROM 50.00
    OR r.m04_net IS DISTINCT FROM 90.00
  THEN RAISE EXCEPTION 'October M01-M04 mismatch: %',row_to_json(r); END IF;

  -- Store A: October sale 100-10, two same-line refunds (12+8),
  -- plus October-confirmed refund 30 on September sale. Net 40.
  SELECT * INTO r FROM qp_proto.monthly_metrics('2026-10-01',1);
  IF r.report_status IS DISTINCT FROM 'ok'
    OR r.m01_gross IS DISTINCT FROM 100.00
    OR r.m02_discounts IS DISTINCT FROM 10.00
    OR r.m03_refunds IS DISTINCT FROM 50.00
    OR r.m04_net IS DISTINCT FROM 40.00
  THEN RAISE EXCEPTION 'Store A refund fanout / timing mismatch: %',row_to_json(r); END IF;

  SELECT * INTO r FROM qp_proto.monthly_metrics('2026-10-01',2);
  IF r.report_status IS DISTINCT FROM 'ok'
    OR r.m04_net IS DISTINCT FROM 50.00
  THEN RAISE EXCEPTION 'Store B net mismatch: %',row_to_json(r); END IF;
END;
$$;

\echo 'DB-01: category/store deltas reconcile independently (fixture only)'
DO $$
DECLARE
  category_change numeric;
  store_change numeric;
  total_delta numeric;
  electronics_delta numeric;
  clothing_delta numeric;
BEGIN
  -- Events already net to M04 at each event time: sale-completion
  -- and refund-confirmation dates. No raw sale/refund fanout.
  WITH period AS (
    SELECT CASE WHEN event_at >= '2026-09-01 00:00:00+08'::timestamptz
                  AND event_at < '2026-10-01 00:00:00+08'::timestamptz
                THEN 'prior'
                WHEN event_at >= '2026-10-01 00:00:00+08'::timestamptz
                  AND event_at < '2026-11-01 00:00:00+08'::timestamptz
                THEN 'current' END AS period,
           category_id,store_id,effect
    FROM qp_proto.merchandise_events
  ),
  by_category AS (
    SELECT category_id,
      coalesce(sum(effect) FILTER(WHERE period='current'),0)
      -coalesce(sum(effect) FILTER(WHERE period='prior'),0) AS delta
    FROM period WHERE period IS NOT NULL GROUP BY category_id
  ),
  by_store AS (
    SELECT store_id,
      coalesce(sum(effect) FILTER(WHERE period='current'),0)
      -coalesce(sum(effect) FILTER(WHERE period='prior'),0) AS delta
    FROM period WHERE period IS NOT NULL GROUP BY store_id
  )
  SELECT (SELECT sum(delta) FROM by_category),
         (SELECT sum(delta) FROM by_store),
         (SELECT delta FROM by_category WHERE category_id=1),
         (SELECT delta FROM by_category WHERE category_id=2)
    INTO category_change,store_change,electronics_delta,clothing_delta;

  SELECT c.m04_net-p.m04_net INTO total_delta
  FROM qp_proto.monthly_metrics('2026-10-01') c
  CROSS JOIN qp_proto.monthly_metrics('2026-09-01') p;
  IF category_change IS DISTINCT FROM -60.00
    OR store_change IS DISTINCT FROM -60.00
    OR total_delta IS DISTINCT FROM -60.00
    OR electronics_delta IS DISTINCT FROM -110.00
    OR clothing_delta IS DISTINCT FROM 50.00
  THEN RAISE EXCEPTION 'Contributions do not reconcile: %, %, %, %, %',
    category_change,store_change,total_delta,electronics_delta,clothing_delta; END IF;
END;
$$;

\echo 'DB-01: missing required observed cell refuses numerical answer'
BEGIN;
DELETE FROM qp_proto.observed_coverage
 WHERE business_date='2026-10-15'
   AND store_id=1 AND channel_id=1 AND feed_type='REFUNDS';
DO $$
DECLARE r record;
BEGIN
  SELECT * INTO r FROM qp_proto.monthly_metrics('2026-10-01');
  IF r.report_status IS DISTINCT FROM 'insufficient_data'
     OR r.m04_net IS NOT NULL
  THEN RAISE EXCEPTION 'Missing refund feed was incorrectly treated as zero'; END IF;
END;
$$;
ROLLBACK;

\echo 'DB-01: missing entire expected cell refuses numerical answer'
BEGIN;
DELETE FROM qp_proto.observed_coverage
 WHERE business_date='2026-10-02'
   AND store_id=1 AND channel_id=1 AND feed_type='SALES';
DELETE FROM qp_proto.expected_coverage
 WHERE business_date='2026-10-02'
   AND store_id=1 AND channel_id=1 AND feed_type='SALES';
DO $$
DECLARE r record;
BEGIN
  SELECT * INTO r FROM qp_proto.monthly_metrics('2026-10-01');
  IF r.report_status IS DISTINCT FROM 'insufficient_data'
     OR r.m01_gross IS NOT NULL OR r.m04_net IS NOT NULL
  THEN RAISE EXCEPTION 'Missing expected universe incorrectly treated as complete'; END IF;
END;
$$;
ROLLBACK;

\echo 'DB-01: PARTIAL feed refuses numerical answer'
BEGIN;
UPDATE qp_proto.observed_coverage SET coverage_state='PARTIAL'
 WHERE business_date='2026-10-11'
   AND store_id=1 AND channel_id=1 AND feed_type='REFUNDS';
DO $$
DECLARE r record;
BEGIN
  SELECT * INTO r FROM qp_proto.monthly_metrics('2026-10-01');
  IF r.report_status IS DISTINCT FROM 'insufficient_data' OR r.m04_net IS NOT NULL
  THEN RAISE EXCEPTION 'PARTIAL refund feed incorrectly returned revenue'; END IF;
END;
$$;
ROLLBACK;

\echo 'DB-01: altered facts without refreshed controls refuse numerical answer'
BEGIN;
UPDATE qp_proto.refund_lines SET refund_amount=13.00 WHERE refund_line_id=4001;
DO $$
DECLARE r record;
BEGIN
  SELECT * INTO r FROM qp_proto.monthly_metrics('2026-10-01');
  IF r.report_status IS DISTINCT FROM 'insufficient_data' OR r.m04_net IS NOT NULL
  THEN RAISE EXCEPTION 'Observed controls failed to detect changed refund fact'; END IF;
END;
$$;
ROLLBACK;

\echo 'DB-01: same-order composite refund foreign key'
DO $$
BEGIN
  BEGIN
    -- Refund 3001 belongs to order 1002; original line 2003 to order 1003.
    INSERT INTO qp_proto.refund_lines
      (refund_line_id,refund_id,order_id,original_line_id,
       refund_quantity,refund_amount,refund_kind)
    VALUES (4999,3001,1002,2003,0,1.00,'VALUE_ONLY');
    RAISE EXCEPTION 'Cross-order refund was not rejected';
  EXCEPTION WHEN foreign_key_violation THEN
    NULL; -- expected rejection
  END;
END;
$$;

\echo 'DB-01: complete independent zero month vs absent coverage'
DO $$
DECLARE r record;
BEGIN
  SELECT * INTO r FROM qp_proto.monthly_metrics('2026-11-01');
  IF r.report_status IS DISTINCT FROM 'insufficient_data' OR r.m04_net IS NOT NULL
  THEN RAISE EXCEPTION 'Unmanifested November must not be zero'; END IF;
END;
$$;

BEGIN;
-- Explicitly declared full-zero November fixture, reverted after assertion.
INSERT INTO qp_proto.expected_coverage
 (business_date,store_id,channel_id,feed_type,expected_count,expected_effect)
SELECT d.day::date,s.store_id,ch.channel_id,ft.feed_type,0,0
FROM generate_series('2026-11-01'::timestamp,
                     '2026-11-30'::timestamp,interval '1 day') d(day)
CROSS JOIN qp_proto.stores s
CROSS JOIN qp_proto.sales_channels ch
CROSS JOIN (VALUES ('SALES'),('REFUNDS'),('ADJUSTMENTS')) ft(feed_type);
INSERT INTO qp_proto.observed_coverage
 (business_date,store_id,channel_id,feed_type,
  observed_count,observed_effect,coverage_state,source_watermark)
SELECT business_date,store_id,channel_id,feed_type,
       0,0,'FINAL','2026-12-02 12:00:00+08'::timestamptz
FROM qp_proto.expected_coverage WHERE business_date>='2026-11-01';
DO $$
DECLARE r record;
BEGIN
  SELECT * INTO r FROM qp_proto.monthly_metrics('2026-11-01');
  IF r.report_status IS DISTINCT FROM 'ok'
    OR r.m01_gross IS DISTINCT FROM 0 OR r.m03_refunds IS DISTINCT FROM 0
    OR r.m04_net IS DISTINCT FROM 0
  THEN RAISE EXCEPTION 'Complete genuine-zero month is incorrect: %',row_to_json(r); END IF;
END;
$$;
ROLLBACK;

\echo 'DB-01: all local prototype assertions passed if no errors above'

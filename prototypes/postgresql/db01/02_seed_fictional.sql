-- DB-01 deterministic FICTIONAL sample only. Never production/customer data.
-- Guard before any INSERT; run via psql -X -v ON_ERROR_STOP=1 -1.
DO $$
BEGIN
  IF current_database() <> 'qp_local_prototype' THEN
    RAISE EXCEPTION 'Refusing seed outside qp_local_prototype';
  END IF;
  IF EXISTS (SELECT 1 FROM qp_proto.orders) THEN
    RAISE EXCEPTION 'Prototype already seeded; recreate disposable DB to reset';
  END IF;
END;
$$;

INSERT INTO qp_proto.stores(store_id,store_code)
VALUES (1,'STORE_A'),(2,'STORE_B');
INSERT INTO qp_proto.sales_channels(channel_id,channel_code)
VALUES (1,'WEB');
INSERT INTO qp_proto.categories(category_id,category_code)
VALUES (1,'ELECTRONICS'),(2,'CLOTHING'),(3,'HOME'),(4,'UNASSIGNED');
INSERT INTO qp_proto.products(product_id,sku,category_id)
VALUES (1,'SYN-LAPTOP',1),(2,'SYN-TEE',2);

-- Only orders with COMPLETED status are recognized in M01/M02.
INSERT INTO qp_proto.orders
 (order_id,order_number,store_id,channel_id,status,completed_at)
VALUES
 (1001,'FIC-ORDER-SEP',1,1,'COMPLETED','2026-09-15 10:00:00+08'),
 (1002,'FIC-ORDER-OCT-A',1,1,'COMPLETED','2026-10-10 10:00:00+08'),
 (1003,'FIC-ORDER-OCT-B',2,1,'COMPLETED','2026-10-12 10:00:00+08'),
 (1004,'FIC-ORDER-CANCELLED',2,1,'CANCELLED',NULL);

INSERT INTO qp_proto.order_lines
 (line_id,order_id,line_number,product_id,category_at_sale_id,
  quantity,unit_list_price,line_discount,header_discount_allocated)
VALUES
 (2001,1001,1,1,1,1,150.00,0.00,0.00),
 (2002,1002,1,1,1,1,100.00,10.00,0.00),
 (2003,1003,1,2,2,1,50.00,0.00,0.00),
 (2004,1004,1,2,2,1,9999.00,0.00,0.00);

-- Two separate October partial refund confirmations against the same
-- October sale line (2002): 12 + 8. A third October confirmation references
-- a September sale (line 2001): 30; not retroactive to September.
INSERT INTO qp_proto.refunds
 (refund_id,refund_number,order_id,status,confirmed_at)
VALUES
 (3001,'FIC-REF-12',1002,'CONFIRMED','2026-10-11 10:00:00+08'),
 (3002,'FIC-REF-8',1002,'CONFIRMED','2026-10-15 10:00:00+08'),
 (3003,'FIC-REF-30',1001,'CONFIRMED','2026-10-20 10:00:00+08'),
 (3004,'FIC-REF-PENDING',1003,'PENDING',NULL);

INSERT INTO qp_proto.refund_lines
 (refund_line_id,refund_id,order_id,original_line_id,
  refund_quantity,refund_amount,refund_kind)
VALUES
 (4001,3001,1002,2002,0,12.00,'VALUE_ONLY'),
 (4002,3002,1002,2002,0,8.00,'VALUE_ONLY'),
 (4003,3003,1001,2001,0,30.00,'VALUE_ONLY'),
 (4004,3004,1003,2003,0,99.00,'VALUE_ONLY');

-- Independently DECLARED expected zero/nonzero fixture controls. They are
-- illustrative only, not a signed external source manifest.
-- Entire Sep/Oct × both stores × WEB × all three feed types must be declared.
INSERT INTO qp_proto.expected_coverage
 (business_date,store_id,channel_id,feed_type,expected_count,expected_effect)
SELECT d.day::date,s.store_id,ch.channel_id,ft.feed_type,0,0
FROM generate_series('2026-09-01'::timestamp,
                     '2026-10-31'::timestamp,
                     interval '1 day') d(day)
CROSS JOIN qp_proto.stores s
CROSS JOIN qp_proto.sales_channels ch
CROSS JOIN (VALUES ('SALES'),('REFUNDS'),('ADJUSTMENTS')) ft(feed_type);

-- Values are authored from this explicit synthetic fixture, NOT generated
-- from events, to give the observed rows a separate comparison contract.
UPDATE qp_proto.expected_coverage e
SET expected_count=ctrl.cnt,expected_effect=ctrl.effect
FROM (VALUES
 ('2026-09-15'::date,1::bigint,'SALES'::text,1::bigint,150.00::numeric),
 ('2026-10-10'::date,1::bigint,'SALES'::text,1::bigint,90.00::numeric),
 ('2026-10-12'::date,2::bigint,'SALES'::text,1::bigint,50.00::numeric),
 ('2026-10-11'::date,1::bigint,'REFUNDS'::text,1::bigint,-12.00::numeric),
 ('2026-10-15'::date,1::bigint,'REFUNDS'::text,1::bigint,-8.00::numeric),
 ('2026-10-20'::date,1::bigint,'REFUNDS'::text,1::bigint,-30.00::numeric)
) ctrl(day,store_id,feed_type,cnt,effect)
WHERE e.business_date=ctrl.day AND e.store_id=ctrl.store_id
  AND e.channel_id=1 AND e.feed_type=ctrl.feed_type;

-- Observed controls are computed from the synthetic source events in this
-- toy prototype. Production must instead verify independent signed controls.
WITH observed AS (
  SELECT (ev.event_at AT TIME ZONE 'Asia/Singapore')::date AS business_date,
         ev.store_id,ev.channel_id,ev.feed_type,
         count(*) AS event_count,sum(ev.effect) AS event_effect
  FROM qp_proto.merchandise_events ev
  WHERE ev.event_at >= '2026-09-01 00:00:00+08'::timestamptz
    AND ev.event_at <  '2026-11-01 00:00:00+08'::timestamptz
  GROUP BY 1,2,3,4
)
INSERT INTO qp_proto.observed_coverage
 (business_date,store_id,channel_id,feed_type,
  observed_count,observed_effect,coverage_state,source_watermark)
SELECT e.business_date,e.store_id,e.channel_id,e.feed_type,
       coalesce(o.event_count,0),coalesce(o.event_effect,0),
       'FINAL','2026-11-03 10:00:00+08'::timestamptz
FROM qp_proto.expected_coverage e
LEFT JOIN observed o
 ON o.business_date=e.business_date AND o.store_id=e.store_id
  AND o.channel_id=e.channel_id AND o.feed_type=e.feed_type;

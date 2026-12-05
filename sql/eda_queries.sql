-- Place Laurier Sprint 1 | PostgreSQL exploratory analysis
-- AI-assisted SQL development. Executed successfully against Neon: temporary view and all seven queries.
-- Assumes typed timestamp/date columns and unique product/customer keys.
-- Temporary view: run in the same session as the queries below.
CREATE OR REPLACE TEMP VIEW sprint1_order_fact AS
WITH o AS (
    SELECT DISTINCT * FROM laurier_raw.orders
), i AS (
    SELECT DISTINCT * FROM laurier_raw.order_items
), clean_items AS (
    SELECT i.order_id,
           (CASE WHEN i.unit_price = 99999 THEN p.list_price ELSE i.unit_price END) * i.quantity AS item_value,
           ABS(i.freight_value) AS freight_value
    FROM i
    LEFT JOIN laurier_raw.products p ON p.product_id = i.product_id
    WHERE i.quantity > 0 AND EXISTS (SELECT 1 FROM o WHERE o.order_id = i.order_id)
), totals AS (
    SELECT order_id, COALESCE(SUM(item_value),0) AS item_value,
           COALESCE(SUM(freight_value),0) AS freight_value,
           COALESCE(SUM(item_value + freight_value),0) AS value
    FROM clean_items GROUP BY order_id
), reviews AS (
    SELECT r.order_id, AVG(r.review_score::numeric) AS score
    FROM laurier_raw.reviews r
    WHERE NOT EXISTS (SELECT 1 FROM o WHERE o.order_id=r.order_id AND o.order_status='canceled')
    GROUP BY r.order_id
), payments AS (
    SELECT DISTINCT ON (order_id) order_id, payment_type
    FROM laurier_raw.payments
    ORDER BY order_id, payment_value DESC NULLS LAST, payment_type
), cleaned_orders AS (
    SELECT o.*, CASE WHEN delivered_ts < shipped_ts THEN NULL ELSE delivered_ts END AS clean_delivery
    FROM o
)
SELECT o.order_id, o.customer_id, o.order_status, o.order_purchase_ts,
       c.region, t.item_value, t.freight_value, t.value, r.score, p.payment_type,
       EXTRACT(EPOCH FROM (o.clean_delivery-o.order_purchase_ts))/86400.0 AS days,
       EXTRACT(EPOCH FROM (o.order_approved_ts-o.order_purchase_ts))/3600.0 AS approval_hours,
       o.estimated_delivery_date,
       o.clean_delivery::date <= o.estimated_delivery_date::date AS ontime
FROM cleaned_orders o
LEFT JOIN totals t USING (order_id)
LEFT JOIN laurier_raw.customers c USING (customer_id)
LEFT JOIN reviews r USING (order_id)
LEFT JOIN payments p USING (order_id);

-- 1. Grain and headline reconciliation against Python.
SELECT COUNT(*) AS rows, COUNT(DISTINCT order_id) AS unique_orders,
       COUNT(*) FILTER (WHERE value IS NULL) AS orders_without_value,
       SUM(value) FILTER (WHERE order_status IS DISTINCT FROM 'canceled') AS gmv_cad,
       AVG(value) FILTER (WHERE order_status IS DISTINCT FROM 'canceled') AS aov_cad
FROM sprint1_order_fact;

-- 2. Exact duplicate source rows.
SELECT 'orders' AS source, COUNT(*)-(SELECT COUNT(*) FROM (SELECT DISTINCT * FROM laurier_raw.orders) d) AS duplicates
FROM laurier_raw.orders
UNION ALL
SELECT 'order_items', COUNT(*)-(SELECT COUNT(*) FROM (SELECT DISTINCT * FROM laurier_raw.order_items) d)
FROM laurier_raw.order_items;

-- 3. Monthly GMV and same-month year-over-year growth (Q1).
WITH monthly AS (
    SELECT date_trunc('month',order_purchase_ts)::date AS month,
           SUM(value) AS gmv_cad, COUNT(value) AS valued_orders
    FROM sprint1_order_fact
    WHERE order_status IS DISTINCT FROM 'canceled'
    GROUP BY 1
)
SELECT m.*, 100.0*(m.gmv_cad/NULLIF(p.gmv_cad,0)-1) AS yoy_gmv_pct
FROM monthly m LEFT JOIN monthly p ON p.month=m.month-INTERVAL '1 year'
ORDER BY m.month;

-- 4. Delivery performance by region (Q12/Q13).
SELECT region, COUNT(*) AS delivered_orders, AVG(days) AS mean_days,
       100.0*AVG(ontime::int) AS ontime_pct,
       percentile_cont(0.9) WITHIN GROUP (ORDER BY days) AS p90_days
FROM sprint1_order_fact
WHERE order_status='delivered' AND days>=0 AND estimated_delivery_date IS NOT NULL
GROUP BY region ORDER BY ontime_pct DESC;

-- 5. Satisfaction by delivery outcome (Q19).
SELECT ontime, COUNT(score) AS reviewed_orders, AVG(score) AS mean_score,
       100.0*AVG((score<=2)::int) AS low_score_pct
FROM sprint1_order_fact
WHERE order_status='delivered' AND days>=0 AND estimated_delivery_date IS NOT NULL AND score IS NOT NULL
GROUP BY ontime;

-- 6. Cancellation exposure and approval delay (Q16).
SELECT order_status='canceled' AS canceled, COUNT(*) AS orders,
       AVG(approval_hours) AS mean_approval_hours, SUM(value) AS basket_value_cad
FROM sprint1_order_fact GROUP BY 1;

-- 7. Payment mix and average basket value (Q17/Q18).
SELECT payment_type, COUNT(*) AS orders, AVG(value) AS aov_cad
FROM sprint1_order_fact
WHERE order_status IS DISTINCT FROM 'canceled'
GROUP BY payment_type ORDER BY orders DESC;

-- Validation notes: check key uniqueness before relying on the fact view.
-- Payment ties are resolved by payment_type in SQL; Python may resolve ties differently.
-- Timestamp parsing assumes valid typed source columns; verify against actual Neon schema.
-- Compare query 1 with the notebook before claiming numerical parity.

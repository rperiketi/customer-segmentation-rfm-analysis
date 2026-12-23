CREATE TABLE
`customer-segmentation-503702.rfm_analysis.rfm_scored` AS
WITH valid_orders AS (
  -- Clean base: exclude cancelled/returned orders, only completed revenue
  SELECT
    oi.order_id,
    oi.user_id,
    oi.sale_price,
    oi.created_at AS order_date
  FROM `bigquery-public-data.thelook_ecommerce.order_items` oi
  WHERE oi.status NOT IN ('Cancelled', 'Returned')
),

order_summary AS (
  -- Collapse to one row per order (sum of line items)
  SELECT
    user_id,
    order_id,
    order_date,
    SUM(sale_price) AS order_value
  FROM valid_orders
  GROUP BY user_id, order_id, order_date
),

customer_orders AS (
  -- Window functions: days since previous order, running totals
  SELECT
    user_id,
    order_id,
    order_date,
    order_value,
    LAG(order_date) OVER (PARTITION BY user_id ORDER BY order_date) AS prev_order_date,
    SUM(order_value) OVER (PARTITION BY user_id ORDER BY order_date) AS running_ltv
  FROM order_summary
),

rfm_base AS (
  SELECT
    user_id,
    GREATEST(DATE_DIFF(CURRENT_DATE(), MAX(DATE(order_date)), DAY), 0) AS recency_days,
    COUNT(DISTINCT order_id) AS frequency,
    SUM(order_value) AS monetary
  FROM customer_orders
  GROUP BY user_id
),

rfm_scored AS (
  -- NTILE for quintile scoring (5 = best, 1 = worst)
  SELECT
    user_id,
    recency_days,
    frequency,
    monetary,
    NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,   -- lower recency_days = more recent = higher score
    NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
    NTILE(5) OVER (ORDER BY monetary ASC) AS m_score
  FROM rfm_base
)

SELECT
  r.user_id,
  CONCAT(u.first_name, ' ', u.last_name) AS customer_name,
  r.recency_days,
  r.frequency,
  r.monetary,
  r.r_score,
  r.f_score,
  r.m_score,
  CONCAT(r.r_score, r.f_score, r.m_score) AS rfm_segment_code
FROM rfm_scored r
LEFT JOIN `bigquery-public-data.thelook_ecommerce.users` u
  ON r.user_id = u.id
ORDER BY r.monetary DESC;

-- =====================================================
-- Macro Metrics
-- =====================================================

-- Total revenue and profit (completed transactions only)
SELECT COUNT(*) AS completed_tx
, SUM(t.revenue_usd)::numeric AS total_revenue,
    SUM(t.profit_usd)::numeric AS gross_profit_ex_shipping,
    SUM(t.shipping_cost_usd)::numeric AS total_shipping,
    SUM(t.profit_usd - t.shipping_cost_usd)::numeric AS net_profit_after_shipping
FROM transactions t WHERE t.status = 'completed';
--#############################
-- Metrics by country
--###############################
select sum(t.revenue_usd::numeric) as total_revenue, 
sum(t.profit_usd::numeric) - sum(t.shipping_cost_usd ::numeric) as total_profit
from transactions t where t.status = 'completed';

with country_agg as (
  select t.country, 
  sum(t.revenue_usd::numeric) as total_revenue,
  sum(t.profit_usd::numeric) - sum(t.shipping_cost_usd ::numeric) as total_profit
  from transactions t where t.status = 'completed' group by 1
)
select country, total_revenue, total_profit,
  round(total_revenue * 100.0 / nullif(sum(total_revenue) over (), 0), 2) as percent_revenue,
  round(total_profit * 100.0 / nullif(sum(total_profit) over (), 0), 2) as percent_profit 
from country_agg order by total_revenue desc, total_profit desc;
--###################
-- Metrics by month
--###################
SELECT
    DATE_TRUNC('month', t."date"::timestamp)::date AS month,
    SUM(t.revenue_usd::numeric) AS total_revenue
FROM transactions t
WHERE t.status = 'completed'
GROUP BY 1
ORDER BY month;
--######################
-- Metrics by category
--######################
with cat_agg as (
  select t.category, sum(t.revenue_usd::numeric) as total_revenue,
    sum((t.profit_usd - t.shipping_cost_usd)::numeric) as net_profit
  from transactions t where t.status = 'completed' group by 1
)
select category, total_revenue,
  round(total_revenue * 100.0 / nullif(sum(total_revenue) over (), 0), 2) as percent_revenue,
  round(net_profit * 100.0 / nullif(sum(net_profit) over (), 0), 2) as percent_profit
from cat_agg order by total_revenue desc;
--############################################
-- Status shares in percent (single pass, no subqueries)
--###################################################
SELECT
    ROUND(100.0 * COUNT(CASE WHEN t.status = 'completed' THEN 1 END) / COUNT(*), 2) AS completed_pct,
    ROUND(100.0 * COUNT(CASE WHEN t.status = 'cancelled' THEN 1 END) / COUNT(*), 2) AS cancelled_pct,
    ROUND(100.0 * COUNT(CASE WHEN t.status = 'refunded'  THEN 1 END) / COUNT(*), 2) AS refund_pct
FROM transactions t;


--###################################################
-- Data Quality Checks
-- #################################################

-- NULL values and date range in transactions
SELECT
    MIN(t."date"::date) AS min_date,
    MAX(t."date"::date) AS max_date,
    COUNT(*)            AS all_transactions,
    COUNT(CASE WHEN t.customer_id        IS NULL THEN 1 END) AS null_customer,
    COUNT(CASE WHEN t.transaction_id     IS NULL THEN 1 END) AS null_transaction,
    COUNT(CASE WHEN t.product_id         IS NULL THEN 1 END) AS null_product,
    COUNT(CASE WHEN t.revenue_usd        IS NULL THEN 1 END) AS null_revenue,
    COUNT(CASE WHEN t."date"             IS NULL THEN 1 END) AS null_date,
    COUNT(CASE WHEN t.shipping_cost_usd  IS NULL THEN 1 END) AS null_shipping_cost
FROM transactions t;

-- Customers who have not purchased anything
SELECT COUNT(*) AS customers_without_purchase
FROM customers c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
WHERE t.customer_id IS NULL;

-- Products that never appeared in any transaction
SELECT COUNT(*) AS unsold_products
FROM products p
LEFT JOIN transactions t ON p.product_id = t.product_id
WHERE t.transaction_id IS NULL;

-- Products with no COMPLETED sale (stricter definition).
-- The status filter must be inside the ON clause, not in WHERE,
-- otherwise the LEFT JOIN turns into an INNER JOIN.
SELECT COUNT(*) AS products_without_completed_sale
FROM products p
LEFT JOIN transactions t
       ON p.product_id = t.product_id
      AND t.status = 'completed'
WHERE t.transaction_id IS NULL;

-- Returns (DISTINCT protects against multiple return rows per transaction)
SELECT
    COUNT(DISTINCT t.transaction_id) AS all_transactions,
    COUNT(DISTINCT r.transaction_id) AS returned,
    COUNT(DISTINCT t.transaction_id)
      - COUNT(DISTINCT r.transaction_id) AS not_returned
FROM transactions t
LEFT JOIN "returns" r ON t.transaction_id = r.transaction_id;

-- Orphan returns: returns whose transaction does not exist in transactions
SELECT COUNT(*) AS orphan_returns
FROM "returns" r
LEFT JOIN transactions t ON r.transaction_id = t.transaction_id
WHERE t.transaction_id IS NULL;

-- Negative values in numeric columns
SELECT
    COUNT(CASE WHEN t.cost_usd          < 0 THEN 1 END) AS negative_cost,
    COUNT(CASE WHEN t.discount_pct      < 0 THEN 1 END) AS negative_discount,
    COUNT(CASE WHEN t.profit_usd        < 0 THEN 1 END) AS negative_profit,
    COUNT(CASE WHEN t.quantity          < 0 THEN 1 END) AS negative_quantity,
    COUNT(CASE WHEN t.revenue_usd       < 0 THEN 1 END) AS negative_revenue,
    COUNT(CASE WHEN t.shipping_cost_usd < 0 THEN 1 END) AS negative_shipping_cost,
    COUNT(CASE WHEN t.unit_price_usd    < 0 THEN 1 END) AS negative_unit_price
FROM transactions t;

-- Duplicate check: distinct IDs vs total rows
SELECT COUNT(DISTINCT t.transaction_id) AS distinct_transactions, COUNT(*) AS all_transactions
FROM transactions t;

SELECT COUNT(DISTINCT c.customer_id) AS distinct_customers, COUNT(*) AS all_customers
FROM customers c;

SELECT COUNT(DISTINCT p.product_id) AS distinct_products, COUNT(*) AS all_products
FROM products p;

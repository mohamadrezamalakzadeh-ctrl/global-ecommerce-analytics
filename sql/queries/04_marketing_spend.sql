-- 1. ROAS and POAS: transactions vs marketing_spend
WITH temp_table AS (
    SELECT LEFT(t.date, 7) AS year_month, t.channel,
           SUM(t.revenue_usd::numeric) AS total_revenue,
           SUM((t.profit_usd - COALESCE(t.shipping_cost_usd, 0))::numeric) AS net_profit,
           ROUND(SUM((t.profit_usd - COALESCE(t.shipping_cost_usd, 0))::numeric) / NULLIF(SUM(t.revenue_usd::numeric), 0), 3) AS net_profit_margin,
           ROUND(SUM(t.revenue_usd::numeric) / NULLIF(COUNT(*), 0), 3) AS aov
    FROM transactions t
    WHERE t.status = 'completed'
    GROUP BY 1, 2
)
SELECT ms.year_month, ms.channel, COALESCE(t.net_profit, 0) AS net_profit, ms.spend_usd,
       COALESCE(t.total_revenue, 0) AS total_revenue, t.aov, t.net_profit_margin,
       ROUND(t.total_revenue::numeric / NULLIF(ms.spend_usd::numeric, 0), 3) AS roas,
       ROUND(t.net_profit::numeric / NULLIF(ms.spend_usd::numeric, 0), 3) AS poas
FROM marketing_spend ms
LEFT JOIN temp_table t ON t.date = ms.year_month AND t.channel = ms.channel
ORDER BY roas ASC NULLS LAST, ms.year_month, ms.channel;

-- 2. Marketing Funnel
WITH new_transaction AS (
    SELECT LEFT(t.date, 7) AS year_month, t.channel,
           SUM(t.revenue_usd::numeric) AS revenue,
           SUM((t.profit_usd - COALESCE(t.shipping_cost_usd, 0))::numeric) AS profit,
           COUNT(DISTINCT t.customer_id) AS customers
    FROM transactions t
    WHERE t.status = 'completed'
    GROUP BY 1, 2
),
new_marketing AS (
    SELECT ms.year_month, ms.channel,
           SUM(ms.spend_usd::numeric) AS spend, SUM(ms.actual_orders::numeric) AS orders,
           SUM(ms.clicks::numeric) AS clicks, SUM(ms.impressions::numeric) AS impressions,
           SUM(ms.actual_customers::numeric) AS customers,
           SUM(ms.cac_usd::numeric * COALESCE(ms.actual_customers::numeric, 0)) AS total_cac_spend,
           SUM(COALESCE(ms.actual_customers::numeric, 0)) AS cac_customers
    FROM marketing_spend ms
    GROUP BY 1, 2
)
SELECT m.channel, m.year_month,
       ROUND(SUM(m.clicks) * 100.0 / NULLIF(SUM(m.impressions), 0), 2) AS ctr_pct,
       ROUND(SUM(m.orders) * 100.0 / NULLIF(SUM(m.clicks), 0), 3) AS cvr,
       ROUND(SUM(m.spend) / NULLIF(SUM(m.clicks), 0), 2) AS cpc,
       ROUND(SUM(m.spend) * 1000.0 / NULLIF(SUM(m.impressions), 0), 2) AS cpm,
       ROUND(SUM(m.spend) / NULLIF(SUM(m.orders), 0), 2) AS cpo,
       ROUND(COALESCE(SUM(t.profit), 0) / NULLIF(SUM(m.spend), 0), 2) AS poas,
       ROUND(COALESCE(SUM(t.profit), 0) - SUM(m.spend), 2) AS net_profit,
       ROUND((COALESCE(SUM(t.profit), 0) - SUM(m.spend)) * 100.0 / NULLIF(SUM(m.spend), 0), 2) AS roi_pct,
       ROUND(SUM(m.total_cac_spend) / NULLIF(SUM(m.cac_customers), 0), 3) AS cac,
       ROUND(COALESCE(SUM(t.profit), 0) / NULLIF(SUM(t.customers), 0), 3) AS profit_per_customer,
       ROUND(COALESCE(SUM(t.profit), 0) / NULLIF(SUM(m.total_cac_spend) / NULLIF(SUM(m.cac_customers), 0), 0), 2) AS profit_cac
FROM new_marketing m
LEFT JOIN new_transaction t ON t.year_month = m.year_month AND t.channel = m.channel
GROUP BY m.channel, m.year_month
ORDER BY net_profit DESC;

-- 3. Share of Each Metric (Full Channel Coverage)
WITH new_transaction AS (
    SELECT LEFT(t.date, 7) AS year_month, t.channel,
           SUM((t.profit_usd - COALESCE(t.shipping_cost_usd, 0))::numeric) AS profit,
           SUM(t.revenue_usd::numeric) AS revenue
    FROM transactions t
    WHERE t.status = 'completed'
    GROUP BY 1, 2
),
new_marketing AS (
    SELECT ms.year_month, ms.channel,
           SUM(ms.actual_orders::numeric) AS orders, SUM(ms.spend_usd::numeric) AS spend,
           SUM(ms.actual_customers::numeric) AS customers
    FROM marketing_spend ms
    GROUP BY 1, 2
),
combined AS (
    SELECT COALESCE(ms.channel, t.channel) AS channel,
           COALESCE(SUM(ms.spend), 0) AS total_spend,
           COALESCE(SUM(t.profit), 0) AS total_profit,
           COALESCE(SUM(t.revenue), 0) AS total_revenue,
           COALESCE(SUM(ms.orders), 0) AS total_orders,
           COALESCE(SUM(ms.customers), 0) AS total_customers
    FROM new_marketing ms
    FULL JOIN new_transaction t ON ms.channel = t.channel AND ms.year_month = t.year_month
    GROUP BY 1
)
SELECT channel, total_spend, total_profit,
       ROUND(total_spend * 100.0 / NULLIF(SUM(total_spend) OVER (), 0), 2) AS spend_share_pct,
       ROUND(total_profit * 100.0 / NULLIF(SUM(total_profit) OVER (), 0), 2) AS profit_share_pct,
       ROUND(total_revenue * 100.0 / NULLIF(SUM(total_revenue) OVER (), 0), 2) AS revenue_share_pct,
       ROUND(total_orders * 100.0 / NULLIF(SUM(total_orders) OVER (), 0), 2) AS order_share_pct,
       ROUND(total_customers * 100.0 / NULLIF(SUM(total_customers) OVER (), 0), 2) AS customer_share_pct
FROM combined
ORDER BY profit_share_pct DESC;

-- 4. Reconciliation: Transactions vs Marketing Spend
WITH new_transaction AS (
    SELECT LEFT(t.date, 7) AS year_month, t.channel,
           SUM((t.profit_usd - COALESCE(t.shipping_cost_usd, 0))::numeric) AS net_profit,
           SUM(t.revenue_usd::numeric) AS revenue,
           COUNT(DISTINCT t.customer_id) AS customers,
           COUNT(DISTINCT t.transaction_id) AS orders
    FROM transactions t
    WHERE t.status = 'completed'
    GROUP BY 1, 2
),
new_marketing AS (
    SELECT ms.year_month, ms.channel,
           SUM(ms.actual_orders::numeric) AS orders, SUM(ms.spend_usd::numeric) AS spend,
           SUM(ms.actual_customers::numeric) AS customer_marketing,
           SUM(ms.actual_revenue_usd::numeric) AS marketing_revenue
    FROM marketing_spend ms
    GROUP BY 1, 2
)
SELECT COALESCE(ms.year_month, t.year_month) AS year_month,
       COALESCE(ms.channel, t.channel) AS channel,
       COALESCE(t.orders, 0) - COALESCE(ms.orders, 0) AS order_diff,
       COALESCE(t.customers, 0) - COALESCE(ms.customer_marketing, 0) AS customer_diff,
       COALESCE(t.revenue, 0) - COALESCE(ms.marketing_revenue, 0) AS revenue_diff,
       COALESCE(t.net_profit, 0) - COALESCE(ms.spend, 0) AS net_profit_vs_spend_diff,
       ROUND((COALESCE(t.orders, 0) - COALESCE(ms.orders, 0)) * 100.0 / NULLIF(COALESCE(ms.orders, 0), 0), 3) AS order_diff_pct
FROM new_marketing ms
FULL JOIN new_transaction t ON ms.channel = t.channel AND ms.year_month = t.year_month
ORDER BY 1, 2;

SELECT LEFT(t.date, 7) AS year_month, t.channel,
       SUM(t.revenue_usd::numeric) FILTER (WHERE t.status = 'completed') AS completed_revenue,
       SUM(t.revenue_usd::numeric) FILTER (WHERE t.status = 'refunded') AS refunded_revenue,
       SUM(t.revenue_usd::numeric) FILTER (WHERE t.status = 'cancelled') AS cancelled_revenue,
       SUM(t.revenue_usd::numeric) FILTER (WHERE t.status NOT IN ('completed', 'refunded', 'cancelled') OR t.status IS NULL) AS other_revenue
FROM transactions t
GROUP BY 1, 2
ORDER BY 1, 2;

-- 5. Channel Decision Labeling
WITH new_transaction AS (
    SELECT LEFT(t.date, 7) AS year_month, t.channel,
           SUM((t.profit_usd - COALESCE(t.shipping_cost_usd, 0))::numeric) AS profit,
           SUM(t.revenue_usd::numeric) AS revenue,
           COUNT(DISTINCT t.customer_id) AS customers
    FROM transactions t
    WHERE t.status = 'completed'
    GROUP BY 1, 2
),
new_marketing AS (
    SELECT ms.year_month, ms.channel,
           SUM(ms.actual_orders::numeric) AS orders, SUM(ms.spend_usd::numeric) AS spend
    FROM marketing_spend ms
    GROUP BY 1, 2
),
shares AS (
    SELECT COALESCE(ms.channel, t.channel) AS channel,
           COALESCE(SUM(ms.spend), 0) AS total_spend,
           COALESCE(SUM(t.profit), 0) AS completed_profit,
           COALESCE(SUM(t.profit), 0) - COALESCE(SUM(ms.spend), 0) AS net_profit,
           ROUND(COALESCE(SUM(ms.spend), 0) * 100.0 / NULLIF(SUM(SUM(ms.spend)) OVER (), 0), 2) AS spend_share_pct,
           ROUND(COALESCE(SUM(t.profit), 0) * 100.0 / NULLIF(SUM(SUM(t.profit)) OVER (), 0), 2) AS profit_share_pct,
           ROUND((COALESCE(SUM(t.profit), 0) - COALESCE(SUM(ms.spend), 0)) * 100.0 / NULLIF(COALESCE(SUM(ms.spend), 0), 0), 2) AS roi_pct
    FROM new_marketing ms
    FULL JOIN new_transaction t ON ms.channel = t.channel AND ms.year_month = t.year_month
    GROUP BY 1
)
SELECT s.channel, s.completed_profit, s.total_spend, s.net_profit, s.roi_pct,
       CASE
           WHEN s.total_spend = 0 AND s.completed_profit > 0 THEN 'organic/unmatched'
           WHEN s.net_profit <= 0 THEN 'pause / cut'
           WHEN s.roi_pct >= 50 AND (s.profit_share_pct - s.spend_share_pct) >= 0 THEN 'scale'
           WHEN s.net_profit > 0 AND s.roi_pct >= 15 THEN 'optimize'
           ELSE 'watch'
       END AS decision_tag
FROM shares s
ORDER BY s.net_profit DESC;

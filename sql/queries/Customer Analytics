--___________________________________________________________________
--
--Premium vs. Non-Premium Customers
--______________________________________________________
WITH premium_stats AS (
    SELECT
        c.is_premium,
        COUNT(DISTINCT c.customer_id) AS count_customer,
        COUNT(t.transaction_id)       AS count_transaction,
        SUM(t.revenue_usd::numeric)   AS total_revenue,
        SUM(t.profit_usd::numeric)    AS total_profit
    FROM transactions t
    JOIN customers c ON t.customer_id = c.customer_id
    WHERE t.status = 'completed'
    GROUP BY c.is_premium
)
SELECT
    is_premium,
    count_customer,
    count_transaction,
    ROUND(total_revenue, 2)                                        AS total_revenue,
    ROUND(total_profit, 2)                                         AS total_profit,
    ROUND(total_revenue / count_transaction, 2)                    AS avg_revenue,
    ROUND(total_profit  / count_transaction, 2)                    AS avg_profit,
    ROUND(total_revenue / count_customer, 2)                       AS rev_per_customer,
    ROUND(total_profit  / count_customer, 2)                       AS profit_per_customer,
    ROUND(count_transaction::numeric / count_customer, 2)          AS orders_per_customer,
    ROUND(100 * total_profit / total_revenue, 2)                   AS profit_margin_pct,
    ROUND(100.0 * count_customer / SUM(count_customer) OVER (), 2) AS customer_share_pct,
    ROUND(100 * total_revenue / SUM(total_revenue) OVER (), 2)     AS revenue_share_pct
FROM premium_stats
ORDER BY is_premium DESC;


--#####################################
--Top 10 Customers by Revenue & Profit
--#####################################
SELECT
    c.customer_id,
    c.country,
    c.is_premium,
    ROUND(SUM(t.revenue_usd::numeric), 2) AS total_revenue,
    ROUND(SUM(t.profit_usd::numeric), 2)  AS total_profit,
    COUNT(t.transaction_id)               AS count_transaction
FROM customers c
JOIN transactions t
  ON t.customer_id = c.customer_id
 AND t.status = 'completed'
GROUP BY c.customer_id, c.country, c.is_premium
ORDER BY total_revenue DESC
LIMIT 10;



--###############################
--Age Group Performance
--#################################

SELECT
    CASE
        WHEN c.age < 25             THEN 'under 25'
        WHEN c.age BETWEEN 25 AND 34 THEN '25-34'
        WHEN c.age BETWEEN 35 AND 44 THEN '35-44'
        WHEN c.age BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55+'
    END AS age_group,
    COUNT(DISTINCT c.customer_id)                        AS count_customer,
    COUNT(t.transaction_id)                              AS count_transaction,
    ROUND(SUM(t.revenue_usd::numeric), 2)                AS total_revenue,
    ROUND(SUM(t.profit_usd::numeric), 2)                 AS total_profit,
    ROUND(SUM(t.revenue_usd::numeric)
          / COUNT(DISTINCT c.customer_id), 2)            AS rev_per_customer,
          round(sum(t.profit_usd ::numeric) / nullif(count(distinct c.customer_id),0),2) as profit_per_customer,
          round(sum(t.profit_usd::numeric )*100.0 / nullif(sum(t.revenue_usd::numeric ),0),2) as margin_profit,
          round(sum(t.revenue_usd ::numeric) / nullif(count(t.transaction_id ),0),2) as AOV,
          round(count(t.transaction_id  )::numeric/nullif(count(distinct c.customer_id ),0),2) as order_per_customer
FROM transactions t
JOIN customers c ON c.customer_id = t.customer_id
WHERE t.status = 'completed'
GROUP BY 1
ORDER BY min(c.age);

--##################################
--Customer Value by Country
--##################################

SELECT
    c.country ,
    COUNT(DISTINCT c.customer_id)                        AS count_customer,
    COUNT(t.transaction_id)                              AS count_transaction,
    ROUND(SUM(t.revenue_usd::numeric), 2)                AS total_revenue,
    ROUND(SUM(t.profit_usd::numeric), 2)                 AS total_profit,
    ROUND(SUM(t.revenue_usd::numeric)
          / COUNT(DISTINCT c.customer_id), 2)            AS rev_per_customer,
          round(sum(t.profit_usd ::numeric) / nullif(count(distinct c.customer_id),0),2) as profit_per_customer,
          round(sum(t.profit_usd::numeric )*100.0 / nullif(sum(t.revenue_usd::numeric ),0),2) as margin_profit,
          round(sum(t.revenue_usd ::numeric) / nullif(count(t.transaction_id ),0),2) as AOV,
          round(count(t.transaction_id  )::numeric/nullif(count(distinct c.customer_id ),0),2) as order_per_customer
FROM transactions t
JOIN customers c ON c.customer_id = t.customer_id
WHERE t.status = 'completed'
GROUP BY 1
ORDER BY total_profit desc;

















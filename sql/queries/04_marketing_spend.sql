-- roas and poas transaction and marketing_spend
--###############################################
with temp_tabel as (
  select
    left(t."date"::text, 7) as date,
    t.channel,
    sum(t.revenue_usd::numeric) as total_revenue,
    -- FIX 1: profit now net of shipping cost
    sum(t.profit_usd::numeric - coalesce(t.shipping_cost_usd::numeric, 0)) as total_profit,
    round(sum(t.profit_usd::numeric - coalesce(t.shipping_cost_usd::numeric, 0)) / nullif(sum(t.revenue_usd::numeric), 0), 3) as profit_margin,
    round(sum(t.revenue_usd::numeric) / nullif(count(*), 0), 3) as aov
  from transactions t
  where t.status = 'completed'
  group by 1, 2
)
select
  ms.year_month ,
  ms.channel,
  coalesce(t.total_profit, 0)  as total_profit,
  ms.spend_usd,
  coalesce(t.total_revenue, 0) as total_revenue,
  t.aov ,
  t.profit_margin ,
  round(t.total_revenue::numeric / nullif(ms.spend_usd::numeric, 0), 3) as roas,
  round(t.total_profit::numeric / nullif(ms.spend_usd::numeric, 0), 3) as poas
from marketing_spend ms
left join temp_tabel t
  on t.date = ms.year_month
 and ms.channel = t.channel
order by roas;
--
----#######################################
----Marketing Funnel
----######################################

with new_transaction as (
  select left(t.date::text, 7) as date, t.channel, sum(t.revenue_usd::numeric) as revenue,
  -- FIX 1: profit now net of shipping cost
  sum(t.profit_usd::numeric - coalesce(t.shipping_cost_usd::numeric, 0)) as profit,
  count(distinct t.customer_id) as customers
  from transactions t where t.status = 'completed' group by 1, 2
),
new_marketing as (
  select ms.year_month, ms.channel, sum(ms.spend_usd::numeric) as spend, sum(ms.actual_orders::numeric) as orders,
    sum(ms.clicks::numeric) as clicks, sum(ms.impressions::numeric) as impressions,
    sum(ms.actual_customers ) as customers,
    -- FIX 2: CAC taken directly from the marketing table (cac_usd)
    avg(ms.cac_usd::numeric) as cac_usd
  from marketing_spend ms group by 1, 2
)
select m.channel,m.year_month ,
  round(sum(m.clicks) * 100.0 / nullif(sum(m.impressions), 0), 2) as ctr_pct,
  round(sum(m.orders) * 100.0 / nullif(sum(m.clicks), 0), 3) as cvr,
  round(sum(m.spend) / nullif(sum(m.clicks), 0), 2) as cpc,
  round(sum(m.spend) * 1000.0 / nullif(sum(m.impressions), 0), 2) as cpm,
  round(sum(m.spend) / nullif(sum(m.orders), 0), 2) as cpo,
  round(coalesce(sum(t.profit), 0) / nullif(sum(m.spend), 0), 2) as poas,
  round(coalesce(sum(t.profit), 0) - sum(m.spend), 2) as net_profit,
  round((coalesce(sum(t.profit), 0) - sum(m.spend)) * 100.0 / nullif(sum(m.spend), 0), 2) as roi_pct,
  -- FIX 2: cac from cac_usd column of marketing_spend
  round(avg(m.cac_usd), 3) as cac,
  -- FIX 3: coalesce added so it's consistent with poas (0 instead of NULL when no sales)
  round(coalesce(sum(t.profit::numeric), 0) / nullif(sum(t.customers ::numeric),0),3) as profit_per_customers,
  -- FIX 2 + 3: profit / cac (cac from cac_usd) with coalesce
  round(coalesce(sum(t.profit), 0) / nullif(avg(m.cac_usd), 0), 2) as profit_cac
from new_marketing m
left join new_transaction t on t.date = m.year_month and t.channel = m.channel
group by m.channel,m.year_month  order by net_profit desc;

--###############################
-- share of each pct
--#############################

WITH new_transaction AS (
    SELECT LEFT(t.date, 7) AS year_month,         
           t.channel,
           -- FIX 1: profit now net of shipping cost
           SUM(t.profit_usd - COALESCE(t.shipping_cost_usd, 0))  AS profit,
           SUM(t.revenue_usd) AS revenue
    FROM transactions t
    WHERE t.status = 'completed'
    GROUP BY 1, 2
),
--
new_marketing AS (
    SELECT ms.year_month,
           ms.channel,
           SUM(ms.actual_orders) AS orders,
           SUM(ms.spend_usd)     AS spend,
           -- FIX 4: customers from marketing table (actual_customers)
           SUM(ms.actual_customers) AS customers
    FROM marketing_spend ms
    GROUP BY 1, 2
)
--
SELECT ms.channel,
       SUM(ms.spend) AS total_spend,
       COALESCE(SUM(t.profit), 0) AS total_profit,
       ROUND(SUM(ms.spend::numeric) * 100.0
             / NULLIF(SUM(SUM(ms.spend::numeric)) OVER (), 0), 2) AS spend_share_pct,
       ROUND(COALESCE(SUM(t.profit::numeric), 0) * 100.0          
             / NULLIF(SUM(SUM(t.profit::numeric)) OVER (), 0), 2) AS profit_share_pct,
       ROUND(COALESCE(SUM(t.revenue::numeric), 0) * 100.0
             / NULLIF(SUM(SUM(t.revenue::numeric)) OVER (), 0), 2) AS revenue_share_pct,
       ROUND(SUM(ms.orders::numeric) * 100.0
             / NULLIF(SUM(SUM(ms.orders::numeric)) OVER (), 0), 2) AS order_share_pct,
       -- FIX 4: uses ms.customers (actual_customers) instead of distinct customers from transactions
       ROUND(COALESCE(SUM(ms.customers::numeric), 0) * 100.0
             / NULLIF(SUM(SUM(ms.customers::numeric)) OVER (), 0), 2) AS customer_share_pct 
	FROM new_marketing ms
	LEFT JOIN new_transaction t
       ON ms.channel = t.channel
      AND ms.year_month = t.year_month                   
	GROUP BY ms.channel
	ORDER BY profit_share_pct DESC;

--###############################################
--Reconciliation
--################################################


WITH new_transaction AS (
    SELECT LEFT(t.date, 7) AS year_month,
           t.channel,
           SUM(t.profit_usd)  AS profit,
           SUM(t.revenue_usd) AS revenue,
           COUNT(DISTINCT t.customer_id)    AS customers,
           COUNT(DISTINCT t.transaction_id) AS orders
    FROM transactions t
    where t.status ='completed'
    GROUP BY 1, 2
),
--
new_marketing AS (
    SELECT ms.year_month,
           ms.channel,
           SUM(ms.actual_orders)      AS orders,
           SUM(ms.spend_usd)          AS spend,
           SUM(ms.actual_customers)   AS customer_marketing,
           SUM(ms.actual_revenue_usd) AS marketing_revenue
    FROM marketing_spend ms
    GROUP BY 1, 2
)
--
SELECT COALESCE(ms.year_month, t.year_month) AS year_month,
       COALESCE(ms.channel, t.channel)       AS channel,
       COALESCE(t.orders, 0)    - COALESCE(ms.orders, 0)             AS order_diff,      
       COALESCE(t.customers, 0) - COALESCE(ms.customer_marketing, 0) AS customer_diff,  
       COALESCE(t.revenue, 0)   - COALESCE(ms.marketing_revenue, 0)  AS revenue_diff,
       ROUND((COALESCE(t.orders, 0) - COALESCE(ms.orders, 0)) * 100.0
      / NULLIF(COALESCE(ms.orders, 0), 0)::numeric, 3) AS order_diff_pct   
FROM new_marketing ms
FULL JOIN new_transaction t                                           
       ON ms.channel = t.channel
      AND ms.year_month = t.year_month
ORDER BY 1, 2;                                                         

SELECT LEFT(t.date, 7) AS year_month,                                  
       t.channel,
       SUM(t.revenue_usd) FILTER (WHERE t.status = 'completed') AS completed_revenue,   
       SUM(t.revenue_usd) FILTER (WHERE t.status = 'refunded')  AS refunded_revenue,
       SUM(t.revenue_usd) FILTER (WHERE t.status = 'cancelled') AS cancelled_revenue,
       SUM(t.revenue_usd) FILTER (WHERE t.status NOT IN ('completed', 'refunded', 'cancelled')
                                     OR t.status IS NULL)       AS other_revenue        
FROM transactions t
GROUP BY 1, 2
ORDER BY 1, 2;


--##############################
--Labeling
--#############################


WITH new_transaction AS (
    SELECT LEFT(t.date, 7) AS year_month,
           t.channel,
           -- FIX 1: profit now net of shipping cost
           SUM(t.profit_usd - COALESCE(t.shipping_cost_usd, 0))  AS profit,
           SUM(t.revenue_usd) AS revenue,
           COUNT(DISTINCT t.customer_id) AS customers
    FROM transactions t
    WHERE t.status = 'completed'
    GROUP BY 1, 2
),
new_marketing AS (
    SELECT ms.year_month,
           ms.channel,
           SUM(ms.actual_orders) AS orders,
           SUM(ms.spend_usd)     AS spend
    FROM marketing_spend ms
    GROUP BY 1, 2
),
shares AS (
    SELECT COALESCE(ms.channel, t.channel) AS channel,                          
           COALESCE(SUM(ms.spend), 0)      AS total_spend,                     
           COALESCE(SUM(t.profit), 0)      AS completed_profit,
           COALESCE(SUM(t.profit), 0) - COALESCE(SUM(ms.spend), 0) AS net_profit,
           ROUND(COALESCE(SUM(ms.spend::numeric), 0) * 100.0                  
                 / NULLIF(SUM(SUM(ms.spend::numeric)) OVER (), 0), 2) AS spend_share_pct,
           ROUND(COALESCE(SUM(t.profit::numeric), 0) * 100.0
                 / NULLIF(SUM(SUM(t.profit::numeric)) OVER (), 0), 2) AS profit_share_pct,
           ROUND((COALESCE(SUM(t.profit::numeric), 0) - COALESCE(SUM(ms.spend::numeric), 0)) * 100.0
                 / NULLIF(COALESCE(SUM(ms.spend::numeric), 0), 0), 2) AS roi_pct
    FROM new_marketing ms
    FULL JOIN new_transaction t
           ON ms.channel = t.channel
          AND ms.year_month = t.year_month
    GROUP BY COALESCE(ms.channel, t.channel)                                
)                                                                         
SELECT s.channel,
       s.completed_profit,
       s.total_spend,
       s.net_profit,                                                       
       s.roi_pct,
       CASE WHEN s.total_spend = 0 AND s.completed_profit > 0 THEN 'organic/unmatched'  
            WHEN s.net_profit <= 0 THEN 'pause / cut'                                    
            WHEN s.roi_pct >= 50 AND (s.profit_share_pct - s.spend_share_pct) >= 0 THEN 'scale'
            WHEN s.net_profit > 0 AND s.roi_pct >= 15 THEN 'optimize'                    
            ELSE 'watch'
       END AS decision_tag                                                     
FROM shares s
ORDER BY s.net_profit DESC;

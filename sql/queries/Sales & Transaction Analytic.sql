--Time Trends & Seasonality
--####################################
select date_trunc('month',t."date" ::timestamp )::date as month,
count(t.transaction_id ) as count_transaction,
round(sum(t.revenue_usd ::numeric),2) as total_revenue,
round(sum(t.profit_usd ::numeric),2) as total_profit,
round(100 * sum(t.profit_usd ::numeric) / nullif(sum(t.revenue_usd::numeric ),0),2) as profit_margin_pct
from transactions t
where t.status ='completed'
group by 1 
order by month ;


--Order Status & Leakage
--################################

select count(case when t.status = 'completed' then 1 else null end) as count_completed,
count(case when t.status = 'refunded' then 1 else null end) as refunded_trans,
count(case when t.status = 'cancelled' then 1 else null end) as cancelled_trans,
count(*) as all_transaction,
round(100 * count(case when t.status = 'completed' then 1 else null end)::numeric / count(*),2) as completed_pct,
round(100 * count(case when t.status = 'refunded' then 1 else null end)::numeric / count(*),2) as refunded_pct,
round(100 * count(case when t.status = 'cancelled' then 1 else null end)::numeric / count(*),2) as cancelled_pct
from transactions t;

select t.status 
,round(sum(t.revenue_usd ::numeric),2) as total_revenue,
round(sum(t.profit_usd ::numeric),2) as total_profit,
round(sum(t.revenue_usd ::numeric) / count(* ),2) as aov,
ROUND(100 * SUM(t.revenue_usd::numeric)/ SUM(SUM(t.revenue_usd::numeric)) OVER (), 2) AS revenue_share_pct,
round(100 * sum(t.profit_usd  ::numeric) /sum(sum(t.profit_usd  ::numeric)) over (),2) as profit_share_pct,
ROUND((SUM(t.revenue_usd::numeric) / COUNT(*)) / (SUM(SUM(t.revenue_usd::numeric)) OVER () / SUM(COUNT(*)) OVER ()), 2) as aov_index
from transactions t
group by t.status 
order by total_revenue desc;
--################################
--Sales discount
--#################################
select t.discount_pct ,
count(*) as count_transaction,
sum(t.quantity ::numeric) as units_sold,
round(sum(t.revenue_usd ::numeric) / count(*),2) as aov,
round(100 * sum(t.shipping_cost_usd ::numeric) / nullif(sum(t.revenue_usd ::numeric),0),2) as shipping_pct_of_revenue,
round(100 * sum(t.profit_usd ::numeric) / nullif(sum(t.revenue_usd ::numeric),0),2) as profit_margin_pct
from  transactions t 
where t.status ='completed'
group by 1
order by t.discount_pct ;

select t.transaction_id ,
t.category ,
t.channel ,
t.country ,
t.profit_usd ,
t.discount_pct ,
ROUND((t.profit_usd::numeric * 100.0) / NULLIF(t.revenue_usd::numeric, 0), 2) AS margin_profit_pct,
t.shipping_cost_usd ,
t.cost_usd ,
t.quantity ,
t.unit_price_usd ,
t.status ,
t.revenue_usd 
from transactions t 
where t.profit_usd <0
order by t.profit_usd ;
--####################
--channel_analysis
--####################
SELECT t.channel, COUNT(*) AS tx_cnt, SUM(t.quantity::numeric) AS qty_sum,
       ROUND(SUM(t.revenue_usd::numeric), 2) AS total_rev,
       ROUND(SUM(t.profit_usd::numeric), 2) AS total_prof,
       ROUND(SUM(t.revenue_usd::numeric) / NULLIF(COUNT(*), 0), 2) AS aov,
       ROUND(100.0 * SUM(t.profit_usd::numeric) / NULLIF(SUM(t.revenue_usd::numeric), 0), 2) AS margin_pct
FROM transactions t
WHERE t.status = 'completed'
GROUP BY t.channel
ORDER BY total_rev DESC;

--#########################
--Payment Method
--###########################
SELECT t.payment_method,
       COUNT(*) AS tx_cnt_all,
       COUNT(*) FILTER (WHERE t.status = 'completed') AS tx_cnt_completed,
       ROUND(SUM(t.revenue_usd::numeric) FILTER (WHERE t.status = 'completed'), 2) AS total_rev,
       ROUND(SUM(t.revenue_usd::numeric) FILTER (WHERE t.status = 'completed')
             / NULLIF(COUNT(*) FILTER (WHERE t.status = 'completed'), 0), 2) AS avg_tx_amt,
       ROUND(100.0 * SUM(t.profit_usd::numeric) FILTER (WHERE t.status = 'completed')
             / NULLIF(SUM(t.revenue_usd::numeric) FILTER (WHERE t.status = 'completed'), 0), 2) AS margin_pct,
       ROUND(100.0 * COUNT(*) FILTER (WHERE t.status = 'refunded')::numeric / NULLIF(COUNT(*), 0), 2) AS refund_pct,
       ROUND(100.0 * COUNT(*) FILTER (WHERE t.status = 'cancelled')::numeric / NULLIF(COUNT(*), 0), 2) AS cancel_pct
FROM transactions t
GROUP BY t.payment_method
ORDER BY total_rev DESC;
--####################################
--Order Value Distribution & Top Transactions
--##################################
WITH buckets AS (
  SELECT revenue_usd::numeric AS rev,
         CASE WHEN revenue_usd::numeric < 100 THEN 1
              WHEN revenue_usd::numeric < 1000 THEN 2
              WHEN revenue_usd::numeric < 5000 THEN 3
              WHEN revenue_usd::numeric < 10000 THEN 4 ELSE 5 END AS ord,
         CASE WHEN revenue_usd::numeric < 100 THEN 'less_100'
              WHEN revenue_usd::numeric < 1000 THEN '100_to_1000'
              WHEN revenue_usd::numeric < 5000 THEN '1000_to_5000'
              WHEN revenue_usd::numeric < 10000 THEN '5000_to_10000' ELSE '10000_plus' END AS bucket
  FROM transactions WHERE status = 'completed'
)
SELECT bucket, COUNT(*) AS tx_cnt, ROUND(SUM(rev), 2) AS total_rev,
       ROUND(MIN(rev), 2) AS min_rev, ROUND(MAX(rev), 2) AS max_rev, ROUND(AVG(rev), 2) AS avg_rev
FROM buckets
GROUP BY bucket, ord
ORDER BY ord;

SELECT transaction_id, customer_id, product_id, country, revenue_usd, profit_usd, category,
       quantity, unit_price_usd, discount_pct, shipping_cost_usd, channel
FROM transactions
WHERE status = 'completed'
ORDER BY revenue_usd::numeric DESC, profit_usd::numeric DESC
LIMIT 50;

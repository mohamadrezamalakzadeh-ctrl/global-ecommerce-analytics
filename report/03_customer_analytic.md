# Customer Analytics — SQL Findings Summary

> **Profitability Basis:** All queries filter to `status = 'completed'` transactions joined against `customers` on `customer_id`. Profitability metrics standardize on shipping-adjusted **net profit** (`profit_usd - shipping_cost_usd`) alongside raw `profit_usd`, with all ratio calculations guarded by `NULLIF` to prevent division-by-zero errors.

## 1. Premium vs. Non-Premium Customers
Segments completed-order customers by `is_premium` using the `premium_stats` CTE to compare headcount (`count_customer`), order volume (`count_transaction`), revenue, raw profit (`total_profit`), and shipping-adjusted net profit (`net_profit`). Derives unit economics (`aov`, `net_profit_per_order`, `rev_per_customer`, `net_profit_per_customer`, `orders_per_customer`), efficiency (`net_margin_pct`), and portfolio shares (`customer_share_pct`, `revenue_share_pct`, `net_profit_share_pct`) to evaluate whether premium members generate disproportionate net profit relative to their share of the customer base.

## 2. Top 10 Customers by Revenue & Net Profit
Ranks the top `10` completed-order customers deterministically by `total_revenue DESC, net_profit DESC, c.customer_id`, displaying `country`, `is_premium`, order count, raw profit, shipping-adjusted `net_profit`, and `net_margin_pct`. Pairing `net_profit` and `net_margin_pct` with gross revenue verifies whether the highest-spending accounts remain truly profitable after shipping costs or carry lower-margin order mixes.

## 3. Age Group Performance
Buckets completed-order customers inside the `age_base` CTE into five ordered demographic cohorts (`under 25`, `25-34`, `35-44`, `45-54`, `55+`) plus an explicit `unknown` tier (`age_ord = 99`) so `NULL` ages are never misclassified into `55+`. Tracks active customers, order volume, raw and net profit, per-customer metrics (`rev_per_customer`, `net_profit_per_customer`, `orders_per_customer`), `aov`, and `net_margin_pct` to identify which age groups drive volume versus bottom-line margin.

## 4. Customer Value by Country
Aggregates completed transactions by `c.country` inside the `country_base` CTE to pair market size (`count_customer`, `count_transaction`, `total_revenue`) with unit economics (`rev_per_customer`, `net_profit_per_customer`, `aov`, `orders_per_customer`), `net_margin_pct`, and `net_profit_share_pct`. Ordering by `net_profit DESC` highlights the geographic markets contributing the most shipping-adjusted profit rather than merely the highest gross revenue.

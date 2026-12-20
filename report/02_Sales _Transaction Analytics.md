# SQL Analytical Layer — Findings Summary

> **Profitability Basis:** All margin and net-profit figures reflect shipping-adjusted net profit (`profit_usd - shipping_cost_usd`) unless explicitly labeled as gross/raw profit.

## 1. Monthly Time Trends & Seasonality
Across the 36 completed monthly cohorts (`2022-01` to `2024-12`), order volume, revenue, raw profit, and shipping-adjusted net profit follow a stable annual cycle with nearly flat year-over-year totals (**$15.47M** in 2022, **$15.49M** in 2023, and **$15.54M** in 2024; monthly average **~$1.29M**). Revenue peaks every **December** (up to **$2.12M** in Dec 2023) and troughs every **February** (down to **$0.76M** in Feb 2022), while comparing `profit_margin_pct` against `net_margin_pct` keeps shipping drag visible across every month.

## 2. Order Status & Leakage
Across all `100,000` transactions, **87.83%** (`87,825`) are `completed`, **7.13%** (`7,126`) are `refunded`, and **5.05%** (`5,049`) are `cancelled`. Together, **12.18%** of order volume (`12,175` orders; shares sum to `100.01%` due to rounding) leaks out of completed fulfillment, making post-checkout friction and return drivers a key target for investigation.

## 3. Revenue, Net Profit & AOV Index by Status
Breaking down all `100,000` transactions by status separates realized sales (`completed`, **$46.51M** revenue and **$13.95M** shipping-adjusted net profit) from non-completed leakage (`refunded` and `cancelled`, totaling **$6.36M** in gross revenue: **$3.71M** refunded and **$2.65M** cancelled). Using a CTE-backed `aov_index` (order AOV relative to the overall transaction average) safely compares average ticket sizes across statuses without nested-aggregate errors, while `net_profit_share_pct` prevents overstating non-completed order value.

## 4. Discount Impact on AOV, Shipping & Margins
Evaluating `completed` orders across `discount_pct` tiers pairs basket metrics (`count_transaction`, `units_sold`, `aov`) with both raw (`profit_margin_pct`) and shipping-adjusted (`net_margin_pct`) profitability, while tracking `shipping_pct_of_revenue`. Including `net_margin_pct` reveals whether promotional discounts erode real margin faster than headline revenue suggests—especially on lower-value orders where fixed shipping consumes a larger share.

## 5. Negative-Profit Completed Orders
Isolating `completed` transactions where `profit_usd < 0` (`31` rows in `transactions.csv`) surfaces the exact SKUs, channels, countries, and discount levels where gross margin turns negative before shipping, while `net_profit_usd` (`profit_usd - shipping_cost_usd`) shows how much deeper the real loss is. Filtering to `status = 'completed'` prevents refunded or cancelled rows from polluting operational loss audits.

## 6. Channel Performance & Net Profitability
Evaluating `completed` transactions by acquisition/sales `channel` pairs volume and ticket size (`tx_cnt`, `qty_sum`, `aov`) with gross profit (`total_prof`), shipping-adjusted net profit (`net_prof`), and `net_margin_pct`. Reporting `net_prof` alongside `total_rev` prevents high-volume channels with heavier shipping or lower-margin mixes from looking healthier than they are before `marketing_spend` is layered in.

## 7. Payment Method Performance & Risk
Aggregating all transactions by `payment_method` combines total vs. completed volume (`tx_cnt_all`, `tx_cnt_completed`), realized revenue (`total_rev`), average ticket (`avg_tx_amt`), and shipping-adjusted `net_margin_pct`—guarded with `COALESCE` and `NULLIF`—alongside `refund_pct` and `cancel_pct` leakage rates. Keeping leakage rates next to completed margin reveals whether a payment method attracts higher drop-off or post-purchase refunds.

## 8. Order Value Distribution & Buckets
Grouping `completed` transactions into five ordered revenue buckets (`less_100` through `10000_plus`) with volume, revenue, and `min`/`max`/`avg` stats exposes tail concentration. Pairing bucketed distributions with net-profit checks helps verify whether higher-ticket cohorts preserve profitability after shipping.

## 9. Top 50 Completed Transactions
Extracts the `50` highest-revenue `completed` orders (tie-broken by `profit_usd`) together with `net_profit_usd` (`profit_usd - shipping_cost_usd`), unit price, quantity, discount, shipping cost, category, country, and channel. This granular audit verifies whether top-ticket orders remain genuinely profitable after shipping and discounts—or whether outliers are driven by bulk quantities vs. high-value SKUs.

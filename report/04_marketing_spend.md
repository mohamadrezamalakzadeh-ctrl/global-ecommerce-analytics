# Marketing Spend & Profitability — SQL Findings Summary

> **Methodology & Profitability Basis:** Monthly cohorts are keyed on `LEFT(t.date, 7)` (`YYYY-MM`) and `channel`, filtering `transactions` to `status = 'completed'` for revenue and profitability metrics. Shipping-adjusted net profit (`profit_usd - COALESCE(shipping_cost_usd, 0)`) is used across all ROAS, POAS, share, reconciliation, and decision-labeling queries, with `NULLIF` guards against division by zero.

## 1. ROAS & POAS (`transactions` vs. `marketing_spend`)
Pre-aggregates completed transactions by `year_month` and `channel` in `temp_table` (computing `total_revenue`, `net_profit`, `net_profit_margin`, and `aov`), then left-joins onto `marketing_spend` to calculate `roas` and `poas`. Ordering by `roas ASC NULLS LAST` surfaces underperforming or zero-return paid cohorts first without letting `NULL` ratios obscure active spend.

## 2. Marketing Funnel & Unit Economics
Combines `new_transaction` and `new_marketing` CTEs to pair top-of-funnel efficiency (`ctr_pct`, `cvr`, `cpc`, `cpm`, `cpo`) with bottom-line marketing economics (`poas`, `net_profit`, `roi_pct`, `profit_per_customer`, and `profit_cac`). Customer-weighted `cac` (`SUM(cac_usd * actual_customers) / NULLIF(SUM(actual_customers), 0)`) avoids nested-average distortion when rolling up monthly channel records.

## 3. Share of Spend, Revenue, Profit & Volume
Uses a `FULL JOIN` inside `combined` so organic or unmatched channels with completed orders are retained alongside paid channels when computing `spend_share_pct`, `profit_share_pct`, `revenue_share_pct`, `order_share_pct`, and `customer_share_pct`. Sorting by `profit_share_pct DESC` highlights where bottom-line contribution concentrates relative to ad budget share.

## 4. Reconciliation & Status Leakage
Compares realized `completed` transactions against `marketing_spend` via `FULL JOIN` (`order_diff`, `customer_diff`, `revenue_diff`, `net_profit_vs_spend_diff`, and `order_diff_pct`) to expose attribution gaps or timing mismatches. A companion `FILTER`-based status query breaks down monthly channel revenue across `completed`, `refunded`, `cancelled`, and `other`/null statuses so leakage is visible before budget decisions.

## 5. Channel Decision Labeling
Rolls up shipping-adjusted `completed_profit`, `total_spend`, `net_profit`, `roi_pct`, and share spreads (`profit_share_pct - spend_share_pct`) to assign each channel an operational tag: `organic/unmatched`, `pause / cut`, `scale`, `optimize`, or `watch`. Ordering by `net_profit DESC` prioritizes capital allocation toward channels that remain profitable after both shipping and media spend.

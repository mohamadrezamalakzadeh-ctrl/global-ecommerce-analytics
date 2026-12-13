# Data Modeling & Schema Overview

## 1. Core Fact & Dimension Structure
- **Central Fact Table (`transactions`):** Transaction-level records (`transaction_id`) linked to `customers` (`customer_id`) and `products` (`product_id`), containing order dates, status, channel, geography, and financial metrics (`quantity`, `unit_price_usd`, `discount_pct`, `revenue_usd`, `cost_usd`, `profit_usd`, `shipping_cost_usd`).
- **Customer Dimension (`customers`):** Customer attributes keyed by `customer_id` (`country`, `currency`, `age`, `gender`, `registration_date`, `is_premium`, `email_verified`).
- **Product Dimension (`products`):** Product catalog keyed by `product_id` (`name`, `category`, `brand`, `unit_price_usd`, `unit_cost_usd`, `weight_kg`, `is_active`, `launch_date`).

## 2. Supporting & Analytical Tables
- **Returns (`returns`):** Return events (`return_id`) referencing `transaction_id` (plus `customer_id` and `product_id`), with `return_date`, `reason`, `refund_amount_usd`, and `restocked`.
- **Price History (`price_history`):** Monthly product pricing & elasticity records (`product_id` + `year_month`), including `listed_price_usd`, `base_price_usd`, `competitor_price_usd`, `price_index`, `is_promotional`, `price_elasticity`, `units_sold`, `revenue_usd`, and `margin_pct`.
- **Supplier Costs (`supplier_costs`):** Supplier options and cost/reliability metrics per product (`product_id` + `supplier_name` / `supplier_rank`), including `unit_cost_usd`, `ordering_cost_usd`, `annual_holding_cost_usd`, `holding_cost_pct`, `lead_time_days`, `min_order_qty`, `reliability_score`, and `is_primary`.
- **Inventory (`inventory`):** Stock snapshot per `product_id` (`stock_units`, `reorder_point`, `warehouse_location`, `last_restock_date`, `supplier_lead_days`).
- **Marketing Spend (`marketing_spend`):** Monthly channel performance (`year_month` + `channel`), including `spend_usd`, `impressions`, `clicks`, `ctr`, `actual_orders`, `actual_customers`, `actual_revenue_usd`, `roas`, `cac_usd`, `cost_per_order_usd`, and `month_multiplier`.

## 3. Key Modeling Notes
- Join `transactions` with `price_history` on `product_id` and monthly period (`YYYY-MM`).
- Analyze `marketing_spend` against `transactions` at the `year_month` and `channel` level rather than row-level `transaction_id`.
- Verify full-dataset primary key uniqueness and check if `returns` ever has multiple rows per `transaction_id` before aggregating.

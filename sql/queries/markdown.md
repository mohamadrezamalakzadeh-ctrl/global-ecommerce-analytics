# SQL Analysis & Data Quality Findings

---

## Macro Metrics

### 1. Total Revenue and Profit (Completed Transactions Only)
- **Total Revenue (`total_revenue`):** `$[total_revenue]`
- **Total Profit (`total_profit`):** `$[total_profit]`

### 2. Metrics by Country (Completed Transactions Only)
Ordered by `total_revenue DESC, total_profit DESC`:

| Country | Total Revenue (USD) | Total Profit (USD) |
| :--- | :---: | :---: |
| `[Country 1]` | `$[revenue]` | `$[profit]` |
| `[Country 2]` | `$[revenue]` | `$[profit]` |
| `[Country 3]` | `$[revenue]` | `$[profit]` |

### 3. Metrics by Month (Completed Transactions Only)
Ordered chronologically by `month`:

- **Time Period Covered:** `2022-01` to `2024-12` (`36` months)
- **Total Revenue (36 Months):** `$46,508,812.94`
- **Average / Median Monthly Revenue:** `$1,291,911.47` / `$1,240,157.35`
- **Peak Revenue Month:** `2023-12` (`$2,115,455.20`) — December consistently leads every year (`2022-12`: `$2,000,166.60`, `2024-12`: `$1,944,573.20`)
- **Lowest Revenue Month:** `2022-02` (`$763,084.20`) — February consistently records the lowest revenue each year (`2023-02`: `$811,560.30`, `2024-02`: `$872,654.50`)
- **Annual Totals:** `2022`: `$15,472,200.90` | `2023`: `$15,494,101.90` | `2024`: `$15,542,510.14`
- **Key Takeaway:** Strong year-end seasonality (Nov–Dec) and post-holiday dips (Jan–Feb) repeat each year, while overall annual revenue remains flat around ~$15.5M.

---

## Data Quality Checks

### 6. NULL Values and Date Range in Transactions
- **Min Date (`min_date`):** `[min_date]`
- **Max Date (`max_date`):** `[max_date]`
- **All Transactions (`all_transactions`):** `[all_transactions]`
- **Null Customer (`null_customer`):** `[null_customer]`
- **Null Transaction (`null_transaction`):** `[null_transaction]`
- **Null Product (`null_product`):** `[null_product]`
- **Null Revenue (`null_revenue`):** `[null_revenue]`
- **Null Date (`null_date`):** `[null_date]`
- **Null Shipping Cost (`null_shipping_cost`):** `[null_shipping_cost]`

### 7. Customers Who Have Not Purchased Anything
- **Customers Without Purchase (`customers_without_purchase`):** `[customers_without_purchase]`

### 8. Products That Never Appeared in Any Transaction
- **Unsold Products (`unsold_products`):** `[unsold_products]`

### 9. Products with No COMPLETED Sale
- **Products Without Completed Sale (`products_without_completed_sale`):** `[products_without_completed_sale]`

### 10. Returns Coverage (`DISTINCT` Transaction Check)
- **All Transactions (`all_transactions`):** `[all_transactions]`
- **Returned (`returned`):** `[returned]`
- **Not Returned (`not_returned`):** `[not_returned]`

### 11. Orphan Returns
- **Orphan Returns (`orphan_returns`):** `[orphan_returns]`

### 12. Negative Values in Numeric Columns
- **Negative Cost (`negative_cost`):** `[negative_cost]`
- **Negative Discount (`negative_discount`):** `[negative_discount]`
- **Negative Profit (`negative_profit`):** `[negative_profit]`
- **Negative Quantity (`negative_quantity`):** `[negative_quantity]`
- **Negative Revenue (`negative_revenue`):** `[negative_revenue]`
- **Negative Shipping Cost (`negative_shipping_cost`):** `[negative_shipping_cost]`
- **Negative Unit Price (`negative_unit_price`):** `[negative_unit_price]`

### 13. Duplicate Check: Distinct IDs vs. Total Rows
- **Transactions:** `[distinct_transactions]` distinct vs. `[all_transactions]` total rows
- **Customers:** `[distinct_customers]` distinct vs. `[all_customers]` total rows
- **Products:** `[distinct_products]` distinct vs. `[all_products]` total rows

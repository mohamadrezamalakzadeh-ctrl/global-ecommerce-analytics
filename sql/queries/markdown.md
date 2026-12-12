# SQL Analysis & Data Quality Findings

---

## Macro Metrics

### 1. Total Revenue and Profit (Completed Transactions Only)
- **Total Revenue (`total_revenue`):** `$46,508,228`
- **Total Profit (`total_profit`):** `$15,746,565`


### 2. Metrics by Country (Completed Transactions Only)
Ordered by `total_revenue DESC, total_profit DESC` (`10` countries):

- **Highest Revenue & Profit:** `USA` leads with `$14,280,040` revenue (`30.70%` share) and `$4,807,666` profit (`30.53%` share), roughly **2x** the revenue of second-place `UK` (`$7,104,892.5`, `15.28%` share).
- **Lowest Revenue & Profit:** `Sweden` has the lowest revenue (`$965,324.3`, `2.08%` share) and profit (`$335,079.34`), with `USA` generating roughly **14.8x** as much revenue.
- **Market Concentration:** The top 3 countries (`USA`, `UK`, `Germany`) account for `56.63%` of total revenue, while the top 5 (`USA`, `UK`, `Germany`, `France`, `Spain`) account for `74.86%`.
- **Profit Margin Consistency:** Profit margins across all 10 countries stay tightly clustered between `33.59%` (`Italy`) and `34.71%` (`Sweden`), showing that revenue scale—rather than margin differences—drives profit gaps across markets.

### 3. Metrics by Month (Completed Transactions Only)
Ordered chronologically by `month`:

- **Time Period Covered:** `2022-01` to `2024-12` (`36` months)
- **Total Revenue (36 Months):** `$46,508,812.94`
- **Average / Median Monthly Revenue:** `$1,291,911.47` / `$1,240,157.35`
- **Peak Revenue Month:** `2023-12` (`$2,115,455.20`) — December consistently leads every year (`2022-12`: `$2,000,166.60`, `2024-12`: `$1,944,573.20`)
- **Lowest Revenue Month:** `2022-02` (`$763,084.20`) — February consistently records the lowest revenue each year (`2023-02`: `$811,560.30`, `2024-02`: `$872,654.50`)
- **Annual Totals:** `2022`: `$15,472,200.90` | `2023`: `$15,494,101.90` | `2024`: `$15,542,510.14`
- **Key Takeaway:** Strong year-end seasonality (Nov–Dec) and post-holiday dips (Jan–Feb) repeat each year, while overall annual revenue remains flat around ~$15.5M.

- ### 4. Metrics by Category (Completed Transactions Only)
Ordered by `total_revenue DESC` (`7` categories):

- **Highest Revenue & Profit Share:** `Electronics` leads in revenue with `$21,461,062` (`46.14%` of total revenue) and ranks first in profit share at `28.11%`, though its profit share is noticeably lower than its revenue share—pointing to tighter margins or higher unit costs[cite: 5].
- **Strong Margin Contributors:** `Clothing` (`$7,775,633.5` revenue, `16.72%` share) contributes `25.86%` of total profit, followed by `Sports & Outdoors` (`$6,773,456` revenue, `14.56%` share, `17.94%` profit share) and `Home & Kitchen` (`$6,286,209` revenue, `13.52%` share, `14.55%` profit share)[cite: 5].
- **Smaller Categories:** `Beauty & Health` (`$2,347,889.8`, `5.05%` revenue, `8.59%` profit) punches above its weight in profit share, while `Toys & Games` (`$1,245,845.9`, `2.68%` revenue, `3.73%` profit) and `Books` (`$618,772.6`, `1.33%` revenue, `1.23%` profit) make up the smallest portions[cite: 5].
- **Category Concentration:** The top 3 categories (`Electronics`, `Clothing`, `Sports & Outdoors`) account for `77.42%` of total revenue and `71.91%` of total profit[cite: 5].

### 5. Status Shares in Percent
- **Completed (`completed_pct`):** `87.83%`
- **Cancelled (`cancelled_pct`):** `5.05%`
- **Refunded (`refund_pct`):** `7.13%`
- **Key Takeaway:** Nearly `88%` of transactions are completed successfully, while `12.18%` are lost to cancellations (`5.05%`) and refunds (`7.13%`), making return-rate reduction an important focus area.


## Data Quality Checks

### 6. NULL Values and Date Range in Transactions
- **Min Date (`min_date`):** `2022-01-01`
- **Max Date (`max_date`):** `2024-12-31`
- **All Transactions (`all_transactions`):** `100,000`
- **Null Customer (`null_customer`):** `0`
- **Null Transaction (`null_transaction`):** `0`
- **Null Product (`null_product`):** `0`
- **Null Revenue (`null_revenue`):** `0`
- **Null Date (`null_date`):** `0`
- **Null Shipping Cost (`null_shipping_cost`):** `0`
- **Key Takeaway:** The full dataset contains `100,000` transactions spanning an exact 3-year window (`2022-01-01` to `2024-12-31`) with zero `NULL` values across all checked core and financial fields.

### 7. Customers Who Have Not Purchased Anything
- **Customers Without Purchase (`customers_without_purchase`):** `[23]`

### 8. Products That Never Appeared in Any Transaction
- **Unsold Products (`unsold_products`):** `[0]`

### 9. Products with No COMPLETED Sale
- **Products Without Completed Sale (`products_without_completed_sale`):** `[0]`

### 10. Returns Coverage (`DISTINCT` Transaction Check)
- **All Transactions (`all_transactions`):** `100,000`
- **Returned (`returned`):** `7,126`
- **Not Returned (`not_returned`):** `92,874`
- **Key Takeaway:** `7,126` transactions (`7.13%` of all `100,000` transactions) have a recorded return, matching the `7.13%` `refunded` share observed in the transaction status breakdown.

### 11. Orphan Returns
- **Orphan Returns (`orphan_returns`):** `[0]`

### 12. Negative Values in Numeric Columns
- **Negative Cost (`negative_cost`):** `[0]`
- **Negative Discount (`negative_discount`):** `[0]`
- **Negative Profit (`negative_profit`):** `[36]`
- **Negative Quantity (`negative_quantity`):** `[0]`
- **Negative Revenue (`negative_revenue`):** `[0]`
- **Negative Shipping Cost (`negative_shipping_cost`):** `[0]`
- **Negative Unit Price (`negative_unit_price`):** `[0]`

### 13. Duplicate Check: Distinct IDs vs. Total Rows
- **Transactions:** `[distinct_transactions]` distinct vs. `[100,000]` total rows
- **Customers:** `[distinct_customers]` distinct vs. `[8000]` total rows
- **Products:** `[distinct_products]` distinct vs. `[500]` total rows

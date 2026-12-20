## SQL Phase Report — Key Findings

### Macro Revenue & Profitability
Across `87,825` completed transactions (`2022-01-01` to `2024-12-31`), revenue reached **$46.51M** (`$46,508,818.70`). Deducting **$1.79M** in shipping adjusts profit from **$15.75M** (`33.86%` margin) to **$13.95M** net profit (**`30.00%`** margin).

### Revenue & Net Profit by Country
The **USA** leads with **30.70%** of revenue (`$14.28M`) and **31.91%** of net profit (`$4.45M`, `31.18%` margin), followed by the **UK** (`15.28%`) and **Germany** (`10.65%`); the top three generate **56.63%** of revenue and **57.29%** of net profit. **Canada** has the highest net margin (`31.39%`) and **Australia** the lowest (`27.89%`).

### Monthly Revenue Trend
Across **36 months**, monthly revenue averaged **$1.29M** (`$1,291,911.63`) with flat annual totals (**$15.47M** in 2022, **$15.49M** in 2023, **$15.54M** in 2024). Seasonality peaks every **December** (high of **$2.12M** in Dec 2023) and troughs every **February** (low of **$0.76M** in Feb 2022).

### Revenue & Net Profit by Category
**Electronics** leads revenue (**46.14%**, `$21.46M`) but contributes **29.54%** of net profit (`$4.12M`). **Clothing** (`16.72%` revenue, `25.65%` net profit, `$3.58M`) and **Beauty & Health** (`5.05%` revenue, `8.59%` net profit, `$1.20M`) are highly margin-accretive, while **Books** (`1.33%` revenue) drops to **0.13%** of net profit (`$18.8K`).

### Order Status Distribution
Out of `100,000` transactions, **87.83%** are `completed` (`87,825`), **7.13%** `refunded` (`7,126`), and **5.05%** `cancelled` (`5,049`), representing **$6.36M** in non-completed revenue (`$3.71M` refunded, `$2.65M` cancelled; rounded shares sum to `100.01%`).

### Data Quality & Integrity Checks
* **Coverage & NULLs:** All `100,000` rows (`2022-01-01` to `2024-12-31`) have zero `NULL`s in core fields.
* **Unconverted Customers:** **23** of `8,000` customers (**0.29%**) have no transactions (`7,977` active, no orphan IDs).
* **Negative Values:** Zero negatives in `cost_usd`, `discount_pct`, `quantity`, `revenue_usd`, `shipping_cost_usd`, and `unit_price_usd`; `profit_usd` has **36** negative rows (**31** completed), rising to **6,400** net-negative completed orders after shipping.
* **Uniqueness:** No duplicate IDs in `transactions` (`100,000`) or `customers` (`8,000`); `products` pending source table.
* **Catalog & Returns Reconciliation:** Queries are prepared for unsold SKUs, SKUs without completed sales (`ON` filter guard), `COUNT(DISTINCT)` return coverage, and orphan returns; exact counts for `products` and `returns` are pending their source tables (`transactions.csv` includes `500` distinct `product_id`s in completed orders and `7,126` refunded rows).

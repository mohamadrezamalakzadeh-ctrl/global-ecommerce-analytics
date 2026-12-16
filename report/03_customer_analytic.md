# E-Commerce Sales & Customer Analytics (SQL Phase)

An end-to-end analysis of a global e-commerce dataset. This repository currently covers the **SQL phase**: data validation, macro KPIs, and customer segmentation. The Python (statistics, segmentation, forecasting) and Power BI (dashboard) phases build on the views created here.

> **Note on the data:** the dataset appears to be **synthetic** (nearly identical annual revenue, almost constant profit margins across countries, zero NULLs). The goal of this project is to demonstrate the analytical method, not to draw conclusions about a real market.

## Dataset

Kaggle *Global E-Commerce & Supply Chain* dataset, 8 CSV tables loaded into PostgreSQL:
`customers`, `products`, `transactions`, `returns`, `inventory`, `price_history`, `supplier_costs`, `marketing_spend`.

| Item | Value |
|---|---|
| Transactions | 100,000 |
| Period | 2022-01-01 to 2024-12-31 (36 months) |
| Customers / products | 8,000 / 500 |
| Status split | completed 87.83%, refunded 7.13%, cancelled 5.05% |

**Definition used everywhere:** revenue and profit include only transactions with `status = 'completed'` (87,825 transactions, 7,956 customers).

## Headline KPIs

| Metric | Value |
|---|---|
| Total revenue | **$46,508,818.72** |
| Total profit | **$15,746,378.84** |
| Overall profit margin | 33.9% |
| Average order value | ~$530 |
| Orders per customer | ~11 |

## Data Quality Findings

- **No NULLs** in transaction ID, customer, product, date, revenue, or shipping cost.
- **23 customers** never made a purchase; **0 products** are unsold; **0 orphan returns**.
- **7,126 returned transactions** (7.13%), consistent in size with the `refunded` status share.
- **36 transactions have negative profit** (all other numeric columns are non-negative).
- **Floating-point issue:** the financial columns were stored as floating point, so summing them in different orders gave totals that differed by hundreds of dollars (total vs. sum of monthly totals). Casting to `numeric` *inside* the aggregate (`SUM(revenue_usd::numeric)`) fixed it: country, age-group, and premium breakdowns now all reconcile exactly to the totals above.

## Key Findings

### 1. Revenue is flat and strongly seasonal
- Annual revenue is almost constant: about $15.47M (2022), $15.49M (2023), $15.54M (2024).
- December is the peak month every year (best: Dec 2023, ~$2.12M); February is the weakest.

### 2. Revenue is concentrated in a few countries and categories

| Country | Customers | Revenue | Share | Margin |
|---|---|---|---|---|
| USA | 2,438 | $14.28M | 30.7% | 33.7% |
| UK | 1,210 | $7.10M | 15.3% | 33.7% |
| Germany | 942 | $4.95M | 10.6% | 34.5% |
| France | 822 | $4.60M | 9.9% | 33.7% |
| Spain | 476 | $3.88M | 8.3% | 33.7% |
| Italy | 539 | $3.65M | 7.8% | 33.6% |
| Canada | 599 | $3.00M | 6.4% | 34.1% |
| Australia | 349 | $2.15M | 4.6% | 34.3% |
| Netherlands | 366 | $1.93M | 4.2% | 34.1% |
| Sweden | 215 | $0.97M | 2.1% | 34.7% |

- Top 3 countries = 56.6% of revenue; top 5 = 74.9%.
- Margins barely differ by country (33.6%–34.7%), so country profit differences are driven by scale, not margin.

| Category | Revenue share | Profit share |
|---|---|---|
| Electronics | 46.1% | 28.1% |
| Clothing | 16.7% | 25.9% |
| Sports & Outdoors | 14.6% | 17.9% |
| Home & Kitchen | 13.5% | 14.6% |
| Beauty & Health | 5.1% | 8.6% |
| Toys & Games | 2.7% | 3.7% |
| Books | 1.3% | 1.2% |

Electronics brings almost half of revenue but only 28% of profit (implied margin roughly 21%, versus roughly 52% for Clothing and 58% for Beauty & Health). Category-level margins vary far more than country-level margins.

### 3. Premium customers are not more valuable

| | Premium | Non-premium |
|---|---|---|
| Customers | 1,736 (21.8%) | 6,220 (78.2%) |
| Revenue share | 22.0% | 78.0% |
| Revenue per customer | $5,898 | $5,831 |
| Profit per customer | $1,848 | $2,016 |
| Orders per customer | 11.65 | 10.87 |
| Average order value | $506 | $537 |
| Profit margin | 31.3% | 34.6% |

Premium customers order more often but with smaller baskets and a ~3.2-point lower margin. Their revenue share equals their customer share, so the premium segment adds no extra revenue and yields less profit per customer. *Hypothesis to test:* premium customers receive larger discounts.

### 4. Age has almost no effect
Revenue per customer ranges only from $5,562 (45–54) to $6,018 (25–34), and margins stay within 33.7%–34.0%. The `55+` group is the largest simply because its bracket is open-ended.

### 5. A handful of extreme customers distort the averages
A typical customer places about 11 orders and generates about $5,800. Yet:

- `CUST01713` (Italy, premium) has **1,671 transactions and $762K** in revenue (about 1.6% of total revenue from one customer).
- The **top 5 customers generate $2.49M (5.4% of revenue)** while being 0.06% of customers.
- Spain's and Italy's high "revenue per customer" ($8,152 and $6,765) is largely driven by these outliers: two top-5 customers account for ~22% of Spain's revenue and one accounts for ~21% of Italy's.

Country-level averages should therefore be read together with medians, and the outliers investigated (business accounts vs. anomalous data).

## Recommendations

1. **Review the premium program's economics.** Check discount depth and program cost; premium currently lowers profit per customer.
2. **Review Electronics pricing and supplier cost.** It is the largest category but has the weakest margin.
3. **Plan inventory and marketing around December** and use February for promotions.
4. **Investigate top customers** before using country-level averages in decisions; consider a dedicated key-account view.
5. **Reduce returns/cancellations** (about 12% of transactions); identify the categories and products driving them.

## Limitations and Next Steps

- The 36 negative-profit transactions need root-cause analysis (discount, shipping cost, or data error).
- Returns should be reconciled one-to-one with `status = 'refunded'` (matching counts are not proof of matching rows).
- The currency question (`customers.currency` vs. `*_usd` columns) should be confirmed by comparing financial magnitudes across currencies.
- Not yet covered: marketing efficiency, inventory, price history, and supplier costs.
- **Python:** statistical test for the premium difference, outlier detection, RFM/K-Means segmentation, monthly forecasting, return-risk model.
- **Power BI:** star-schema model, DAX measures, multi-page dashboard built on the SQL views.

## Repository Structure

```
ecommerce-analytics/
├── data/          # raw CSVs (or link to the Kaggle dataset)
├── sql/           # quality checks, macro metrics, customer analysis
├── notebooks/     # Python phase (planned)
├── powerbi/       # dashboard (planned)
└── README.md
```

## Tools

PostgreSQL · DBeaver · Python (pandas, scikit-learn) · Power BI

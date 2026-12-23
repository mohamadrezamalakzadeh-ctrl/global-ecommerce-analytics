# Global E-Commerce Analytics

End-to-end analysis of a global e-commerce business using SQL and Power BI, with Python planned for later stages.

> 🚧 **Work in progress.** Only part of the analysis is complete, and several datasets have not been analyzed yet. Findings may change as the project continues.

## Business Objectives

- Analyze sales performance and profitability
- Understand customer behavior
- Measure marketing effectiveness
- Evaluate supplier performance
- Monitor inventory health
- Analyze product returns

## Dataset

| Table | Content | Analysis status |
|---|---|---|
| `transactions.csv` | Sales, discounts, cost, profit, shipping, channel, status | ✅ Core analysis done |
| `customers.csv` | Demographics, country, premium status | 🟡 Initial analysis |
| `marketing_spend.csv` | Spend, clicks, orders, ROAS, CAC by channel and month | 🟡 Queries written, findings not yet reported |
| `products.csv` | Product catalog, category, brand, price, cost | ⬜ Only data-quality queries prepared |
| `_returns.csv` | Return reasons, refunds, restocking | ⬜ Only reconciliation queries prepared |
| `price_history.csv` | Monthly prices, competitor prices, promotions, elasticity | ⬜ Not analyzed |
| `inventory.csv` | Stock levels, reorder points, lead times | ⬜ Not analyzed |
| `supplier_costs.csv` | Supplier costs, lead times, reliability | ⬜ Not analyzed |

## Key Findings So Far

Completed transactions, 2022–2024:

- **Revenue:** $46.51M from 87,825 completed orders.
- **Net profit after shipping:** $13.95M (30.00% margin).
- **Markets:** the USA leads with 30.70% of revenue; the USA, UK and Germany together generate 56.63%.
- **Categories:** Electronics brings 46.14% of revenue but 29.54% of net profit.
- **Seasonality:** revenue peaks in December and is lowest in February, while annual totals stay almost flat.
- **Order leakage:** 7.13% of all orders are refunded and 5.05% cancelled ($6.36M in revenue).

## Progress

- [x] Business understanding
- [x] Data modeling (schema overview)
- [x] Dataset understanding and data-quality checks (transactions, customers)
- [x] Sales and transaction analytics
- [ ] Customer analytics (in progress)
- [ ] Marketing analytics (in progress)
- [ ] Returns, product, pricing, inventory and supplier analysis
- [ ] Exploratory data analysis with Python
- [ ] RFM segmentation
- [ ] Power BI dashboard (first version exported)
- [ ] Final business report

## Repository Structure

| Area | SQL | Report |
|---|---|---|
| Dataset understanding | [query](sql/queries/01_dataset_understanding.sql) | [report](report/01_dataset_understanding.md) |
| Sales and transactions | [query](sql/queries/02_Sales%20%26%20Transaction%20Analytic.sql) | [report](report/02_Sales%20_Transaction%20Analytics.md) |
| Customers | [query](sql/queries/03_customer_analytics.sql) | [report](report/03_customer_analytic.md) |
| Marketing | [query](sql/queries/04_marketing_spend.sql) | [report](report/04_marketing_spend.md) |

- [Data model](report/data_modeling.md)
- [Dashboard preview (PDF)](report/global_sale_result.pdf)

## Tools

SQL, Power BI. Python (Pandas, NumPy) is planned.

## Author

Mohammadreza Malekzadeh

# Customer Analytics Report (`SQL Phase`)

## Scope & Methodology
This report analyzes customer behavior, purchasing frequency, basket size (`AOV`), and profitability across **7,956 active customers** and **87,825 completed orders** (`status = 'completed'`) between `2022-01-01` and `2024-12-31`.
- **Headline Customer Benchmarks:** Total revenue of `$46,508,818.72`, total profit of `$15,746,378.84`, average order value (`AOV`) of `~$529.56`, average orders per customer of `11.04`, average revenue per customer of `$5,845.75`, and average profit per customer of `$1,979.18`.
- **Precision Note:** All monetary aggregations use explicit numeric casting (`SUM(...::numeric)`) to prevent floating-point rounding discrepancies across breakdowns.

---

## 1. Premium vs. Non-Premium Performance
Comparison between subscription/loyalty tiers (`is_premium`) to evaluate whether the `Premium` segment drives higher customer value:

| Metric | Premium | Non-Premium | Difference (Premium vs. Non-Premium) |
| :--- | :--- | :--- | :--- |
| **Active Customers** | `1,736` (`21.82%`) | `6,220` (`78.18%`) | — |
| **Completed Orders** | `20,225` (`23.03%`) | `67,600` (`76.97%`) | — |
| **Total Revenue** | `$10,238,702.09` (`22.01%`) | `$36,270,116.63` (`77.99%`) | — |
| **Total Profit** | `$3,208,930.74` (`20.38%`) | `$12,537,448.10` (`79.62%`) | — |
| **Orders per Customer** | `11.65` | `10.87` | `+7.18%` |
| **Average Order Value (`AOV`)** | `$506.24` | `$536.54` | `-5.65%` |
| **Revenue per Customer** | `$5,897.87` | `$5,831.21` | `+1.14%` |
| **Profit per Customer** | `$1,848.46` | `$2,015.67` | `-8.30%` |
| **Profit Margin (`%`)** | `31.34%` | `34.57%` | `-3.23 pp` |

### Key Insights
- **Higher Frequency, Smaller Baskets:** `Premium` customers place `7.18%` more orders per customer (`11.65` vs. `10.87`), but spend `5.65%` less per order (`$506.24` vs. `$536.54`), leaving revenue per customer nearly identical (`+1.14%`).
- **Margin Erosion Reduces Per-Customer Profit:** Because `Premium` orders carry a `3.23` percentage-point lower profit margin (`31.34%` vs. `34.57%`), each `Premium` customer generates **`$167.21` (`8.30%`) less profit** than a non-premium customer.
- **Hypothesis for Next Phases:** Investigate whether deeper promotional discounts or shipping subsidies on `Premium` accounts are eroding order margins.

---

## 2. Top 10 High-Value Customers & Revenue Concentration
Evaluation of the top 10 revenue-generating customers to measure revenue concentration and identify outliers:

| Rank | Customer ID | Country | Segment | Orders | Total Revenue | Total Profit | AOV | Profit Margin |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **1** | `CUST01713` | Italy | Premium | `1,671` | `$762,417.42` | `$246,153.23` | `$456.26` | `32.29%` |
| **2** | `CUST01068` | USA | Non-Premium | `876` | `$492,703.58` | `$167,460.89` | `$562.45` | `33.99%` |
| **3** | `CUST05248` | Spain | Non-Premium | `806` | `$428,276.62` | `$148,548.08` | `$531.36` | `34.69%` |
| **4** | `CUST03000` | Spain | Non-Premium | `746` | `$423,129.41` | `$142,976.96` | `$567.20` | `33.79%` |
| **5** | `CUST00785` | USA | Non-Premium | `604` | `$383,136.38` | `$125,427.65` | `$634.33` | `32.74%` |
| **6** | `CUST01593` | USA | Non-Premium | `425` | `$230,141.54` | `$78,657.06` | `$541.51` | `34.18%` |
| **7** | `CUST04788` | Netherlands | Non-Premium | `381` | `$220,571.96` | `$76,227.79` | `$578.93` | `34.56%` |
| **8** | `CUST03425` | Spain | Non-Premium | `323` | `$181,520.96` | `$60,571.79` | `$561.98` | `33.37%` |
| **9** | `CUST06388` | Canada | Non-Premium | `306` | `$167,589.79` | `$56,097.82` | `$547.68` | `33.47%` |
| **10** | `CUST06260` | USA | Non-Premium | `286` | `$157,445.75` | `$56,771.80` | `$550.51` | `36.06%` |

### Key Insights
- **Moderate Overall Concentration:** The top 10 customers (`0.13%` of active buyers) account for **`$3,446,933.41` (`7.41%` of total revenue)**, **`$1,158,893.07` (`7.36%` of total profit)**, and **`6,424` orders (`7.31%`)**.
- **Extreme Outlier Effect (`CUST01713`):** The #1 customer (`CUST01713`, Italy, Premium) alone generates `$762.4K` (`1.64%` of company revenue) across `1,671` orders—more than `54%` above the #2 customer.
- **Segment & Geographic Mix:** `9` of the top `10` customers are `Non-Premium`; geographically, `USA` (`4`) and `Spain` (`3`) dominate the top-customer list.

---

## 3. Age Group Performance
Customer volume, order frequency, and per-customer value across demographic age brackets:

| Age Group | Customers | Orders | Total Revenue | Total Profit | Rev / Customer | Profit / Customer | Profit Margin | AOV | Orders / Customer |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **under 25** | `929` | `10,333` | `$5,516,847.82` | `$1,856,323.63` | `$5,938.48` | `$1,998.20` | `33.65%` | `$533.91` | `11.12` |
| **25–34** | `1,430` | `16,135` | `$8,605,059.84` | `$2,900,250.70` | `$6,017.52` | `$2,028.15` | `33.70%` | `$533.32` | `11.28` |
| **35–44** | `1,404` | `15,856` | `$8,103,019.68` | `$2,750,124.06` | `$5,771.38` | `$1,958.78` | `33.94%` | `$511.04` | `11.29` |
| **45–54** | `1,386` | `14,568` | `$7,709,364.25` | `$2,622,158.30` | `$5,562.31` | `$1,891.89` | `34.01%` | `$529.20` | `10.51` |
| **55+** | `2,807` | `30,933` | `$16,574,527.13` | `$5,617,522.15` | `$5,904.71` | `$2,001.25` | `33.89%` | `$535.82` | `11.02` |

### Key Insights
- **Highest Per-Customer Value in `25–34`:** Customers aged `25–34` lead in both revenue per customer (`$6,017.52`) and profit per customer (`$2,028.15`).
- **Largest Total Volume in `55+`:** The `55+` cohort generates `35.64%` of total revenue (`$16.57M`) primarily due to its broader, open-ended age bracket (`2,807` customers), while maintaining strong per-customer profitability (`$2,001.25`).
- **Uniform Unit Economics Across Ages:** Profit margins remain tightly clustered (`33.65%–34.01%`) and revenue per customer varies by less than `8.2%` between the highest (`25–34`) and lowest (`45–54`) cohorts.

---

## 4. Customer Value by Country
Comparison of total market scale versus per-customer value and order frequency across all 10 countries:

| Country | Customers | Orders | Total Revenue | Total Profit | Rev / Customer | Profit / Customer | Profit Margin | AOV | Orders / Customer |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **USA** | `2,438` | `26,691` | `$14,280,083.70` | `$4,807,674.57` | `$5,857.29` | `$1,971.97` | `33.67%` | `$535.01` | `10.95` |
| **UK** | `1,210` | `13,223` | `$7,104,878.36` | `$2,396,978.32` | `$5,871.80` | `$1,980.97` | `33.74%` | `$537.31` | `10.93` |
| **Germany** | `942` | `9,401` | `$4,950,984.43` | `$1,705,825.08` | `$5,255.82` | `$1,810.85` | `34.45%` | `$526.64` | `9.98` |
| **France** | `822` | `8,680` | `$4,600,586.06` | `$1,551,227.02` | `$5,596.82` | `$1,887.14` | `33.72%` | `$530.02` | `10.56` |
| **Spain** | `476` | `7,019` | `$3,880,117.18` | `$1,305,779.50` | `$8,151.51` | `$2,743.23` | `33.65%` | `$552.80` | `14.75` |
| **Italy** | `539` | `7,147` | `$3,646,067.02` | `$1,224,740.20` | `$6,764.50` | `$2,272.25` | `33.59%` | `$510.15` | `13.26` |
| **Canada** | `599` | `5,872` | `$2,998,538.71` | `$1,022,740.95` | `$5,005.91` | `$1,707.41` | `34.11%` | `$510.65` | `9.80` |
| **Australia** | `349` | `4,154` | `$2,152,064.65` | `$738,512.24` | `$6,166.37` | `$2,116.08` | `34.32%` | `$518.07` | `11.90` |
| **Netherlands** | `366` | `3,779` | `$1,930,174.87` | `$657,821.37` | `$5,273.70` | `$1,797.33` | `34.08%` | `$510.76` | `10.33` |
| **Sweden** | `215` | `1,859` | `$965,323.74` | `$335,079.59` | `$4,489.88` | `$1,558.51` | `34.71%` | `$519.27` | `8.65` |

### Key Insights
- **Scale Leaders vs. Per-Customer Leaders:** `USA` (`$14.28M`) and `UK` (`$7.10M`) lead in total volume due to customer base size, whereas `Spain` (`$8,151.51` revenue / `$2,743.23` profit per customer) and `Italy` (`$6,764.50` revenue / `$2,272.25` profit per customer) rank highest in per-customer value.
- **Outlier Distortion in Spain & Italy:** High per-customer averages in `Spain` and `Italy` are heavily lifted by top-10 whale accounts—`CUST01713` alone accounts for `~20.9%` of Italy's revenue, while `CUST05248` and `CUST03000` together represent `~21.9%` of Spain's revenue. Country averages should therefore be evaluated alongside medians in the Python EDA phase.

---

## Actionable Recommendations (Customer Segment)
1. **Audit Premium Program Economics:** Evaluate discount depth and shipping perks for `Premium` users, as the tier currently yields `8.30%` less profit per customer than non-premium accounts.
2. **Establish a Key-Account / Outlier View:** Separate ultra-high-frequency buyers (such as `CUST01713`) from standard retail averages when setting country-level benchmarks or marketing budgets.
3. **Boost Retention in Lower-Frequency Markets:** Target repeat-purchase campaigns in `Sweden` (`8.65` orders/customer), `Canada` (`9.80`), and `Germany` (`9.98`), where profit margins are healthy (`34.11%–34.71%`) but purchase frequency lags.

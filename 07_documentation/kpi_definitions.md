# KPI definitions and reconciliation

Baseline: 2025 retail dataset, unfiltered report. Revenue is based on valid line items of completed orders, using quantity × unit price × (1 − discount_pct). Monetary values are displayed to two decimals.

| KPI | Definition | Validated baseline |
|---|---|---:|
| Total revenue | Sum of net completed-sale line revenue | $635,640.96 |
| Total orders | Count of orders across all statuses | 500 |
| Completed orders | Count of completed orders | 383 |
| Units sold | Sum of valid completed-sale quantities | 2,861 |
| Average order value | Revenue / completed orders with valid line items (382) | $1,663.98 |
| Total customers | Count of clean customer records | 120 |
| Total inventory | Sum of quantity on hand | 18,689 |
| Low stock products | Distinct products with a store-level stock quantity below reorder level | 41 |
| MTD revenue | Revenue for December 2025 at the dataset endpoint | $57,317.88 |
| YTD revenue | Revenue for 2025 at the dataset endpoint | $635,640.96 |

## Additional metric
Cancellation rate: 57 cancelled orders / 500 total orders = 11.4%. This is derived from the order status counts, not included in the ten reconciled KPIs above.

## Interpretation notes
- Pending and cancelled orders are excluded from realized sales revenue.
- The AOV denominator excludes the completed order without valid line items.
- MTD/YTD refer to the dataset reporting period, not today's calendar date.
- Rounded category subtotals may differ from the grand total by one cent.
- See `../05_power_bi/sql_dax_validation.sql` for the SQL reconciliation logic. Exact measure definitions should be checked against the final Power BI file before release.

# Chocolate Shipments Analytics

A Power BI portfolio project that analyses chocolate shipments using a SQL Server star schema. The report shows where revenue comes from, which teams contribute the most profit, and how shipments are distributed across order statuses.

![Shipment Performance dashboard showing three KPIs and four charts](dashboard/shipment-performance.png)

## Data model

The shipment fact table has one row per shipment. Product, location, sales-team and calendar dimensions support analysis by category, region, team and date. The model joins shipments to products by PID, locations by GID, people by SPID and the calendar by shipment date.

## Dashboard

- **Sales Overview:** revenue and profitability KPIs, revenue over time, and revenue by market.
- **Shipment Performance:** profit, margin and average revenue per shipment, plus breakdowns by product category, region, order status and team. Selecting a chart category updates the KPI cards.

## Validation

All seven DAX measures and all four Shipment Performance chart breakdowns were reconciled against independent SQL Server queries. The reconciliation preserves unit-cost precision through the row-level boxes-times-cost calculation and rounds only the final result for comparison.

| Metric | Verified result |
| --- | ---: |
| Revenue | $44,692,389.00 |
| Cost | $24,452,520.54 |
| Profit | $20,239,868.46 |
| Profit margin | 45.29% |
| Average revenue per shipment | $5,653.69 |
| Shipments | 7,905 |
| Boxes | 3,784,002 |

Run [the read-only validation script](sql/shipment-performance-validation.sql) against a SQL Server database with the corresponding source tables. The headline totals reflect all order statuses as modelled, including cancelled records; they are not recognised-revenue figures. Raw files and the local Power BI model are not included in this public preview.

## Stack
Power BI Desktop · DAX · SQL Server · T-SQL

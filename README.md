# Chocolate Shipments Analytics

A Power BI portfolio project that analyses chocolate shipments using a SQL Server star schema. The report shows where revenue comes from, which teams contribute the most profit, and how shipments are distributed across order statuses.

## Data model

The star schema has one row per shipment in `dbo.fact_shipments` and four dimensions:

| Dimension | Join key | Analysis |
| --- | --- | --- |
| `dbo.dim_calendar` | `cal_date` → `Shipdate` | Shipment date |
| `dbo.dim_locations` | `GID` | Market and region |
| `dbo.dim_people` | `SPID` | Sales team |
| `dbo.dim_products` | `PID` | Product and category |

## Dashboard

[Download the Power BI Desktop report (.pbix)](dashboard/Chocolate%20Shipments%20Analytics.pbix). The report opens with imported data. To refresh on another computer, point **Transform data → Data source settings** at a SQL Server instance with the five tables above.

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

Run [the read-only validation script](sql/shipment-performance-validation.sql) against a SQL Server database with the corresponding source tables (located on data folder in files). The headline totals reflect all order statuses as modelled, including cancelled records; they are not recognised-revenue figures. The SQL script is read-only and expects one row per dimension key. To recreate the SQL source, import the CSVs into matching tables. The CSVs retain source ID prefixes; normalise `PID` and `GID` consistently on both sides (the Power BI model uses whole numbers), keep `SPID` as text, and use a unique numeric `ShipmentID`. Import dates as `date`, `Amount` as `decimal(19,4)`, `Boxes` as an integer and `Cost_per_box` as SQL Server `real` to reproduce the cost precision used in the verification.

## Data

- [Dimensions](data/Dimension): calendar, locations, people and products.
- [Fact](data/Fact): 7,905 shipment rows.

The practice data is adapted from [Chandoo’s data analyst course](https://chandoo.org/wp/free-data-analyst-course/). The public report and people CSV use rep IDs instead of names and omit photo links.

## Stack
Power BI Desktop · DAX · SQL Server · T-SQL

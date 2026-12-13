# Data Validation: Cancelled Orders in Revenue

## Issue Identified

During the validation of the Power BI dashboard, I discovered that the original revenue measure, `SUM(Amount)`, included cancelled orders in the total revenue calculation.

The shipment fact table contains records across different order statuses, including cancelled orders with populated transaction amounts. Including these amounts resulted in an overstatement of revenue and affected the accuracy of the financial KPIs.

## Impact

The inclusion of cancelled orders resulted in revenue being overstated by **$2,079,308.25**. This also affected the accuracy of the following measures:

- Total Revenue
- Total Cost
- Total Profit
- Profit Margin
- Average Revenue per Shipment

## Corrective Action

The DAX measures and SQL validation scripts were updated to include only orders with the following statuses when calculating financial KPIs:

- Delivered
- Shipped
- Placed

Cancelled orders, blank statuses and unrecognised statuses were excluded from financial calculations. All records were retained in the fact table to preserve historical data and support operational reporting.

The revised revenue measure represents the total value of non-cancelled orders. Recognised accounting revenue would require a separate business rule.

The following adjustments were also implemented:

- Applied consistent status filtering across revenue and cost measures to ensure accurate profit and margin calculations.
- Updated the average revenue calculation to use only eligible shipments.
- Implemented `KEEPFILTERS` in DAX to preserve existing filter and slicer selections.
- Maintained the original unit cost precision in SQL, with rounding applied only to the final results.

## Validation Results

The revised calculations were validated against SQL to ensure consistency between the source data and the Power BI dashboard.

| Validation Check | Expected Result |
| --- | ---: |
| Total Revenue Before Correction | $44,692,389.00 |
| Number of Cancelled Orders | 371 |
| Total Value of Cancelled Orders Excluded | $2,079,308.25 |
| Cancelled Orders Revenue Contribution | $0.00 |
| Total Revenue After Correction | $42,613,080.75 |
| Total Cost | $23,285,428.36 |
| Total Profit | $19,327,652.39 |
| Profit Margin | 45.36% |
| Eligible Shipments | 7,534 |
| Average Revenue per Eligible Shipment | $5,656.10 |
| Total Shipments Retained | 7,905 |
| Total Boxes Retained | 3,784,002 |

*The underlying DAX measure returns BLANK for cancelled orders, which represents a zero contribution to revenue.*

## Revenue Reconciliation

The revenue calculation was reconciled as follows:

**Original Revenue − Cancelled Order Value = Adjusted Revenue**

$44,692,389.00 − $2,079,308.25 = $42,613,080.75

The reconciliation confirms that the difference in revenue is fully accounted for by the exclusion of cancelled orders.

## Regression Testing

The following validation checks should be performed after each data refresh:

- Execute the [Status Audit](../sql/dax-measure-verifications.sql) to identify any new or unrecognised order statuses.
- Execute the [Revenue Reconciliation](../sql/shipment-performance-validation.sql) and compare the results against the saved DAX query in Power BI.
- Verify that cancelled orders remain visible in the shipment status visualisation while contributing zero revenue.
- Verify that revenue by product category, revenue by region and profit by team reconcile with the SQL results.
- Confirm that the total number of shipments and boxes remains unchanged by the financial filtering logic.

Any new order statuses should be reviewed before being incorporated into the financial reporting rules.

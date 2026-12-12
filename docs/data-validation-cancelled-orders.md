# Data validation: cancelled orders in revenue

## Finding
While reviewing the dashboard, Zimi found that the original `SUM(Amount)` included cancelled orders. The shipment fact is a record of orders across statuses, so a populated amount does not mean a sale went through. This was a reporting rule defect, not a reason to delete source rows.

## Rule
Financial KPIs use **Delivered, Shipped and Placed**. This measures non-cancelled order value, not recognised accounting revenue. A delivered-only or recognised-revenue KPI would require a separate business definition. Cancelled, blank and unrecognised statuses do not contribute to financial KPIs. They remain in the fact table and are visible in operational shipment counts. Review new statuses before adding them to the reporting rule.

Revenue and product-based cost use the same status set, so profit and margin use a consistent basis. Average revenue uses the count of the eligible shipments. DAX uses `KEEPFILTERS` so a status or other slicer narrows the measure rather than being overwritten. SQL keeps native unit cost precision until the final display rounding.

## Regression evidence
| Check | Expected result |
| --- | ---: |
| All source order amounts | $44,692,389.00 |
| Cancelled rows retained | 371 |
| Cancelled source amount excluded | $2,079,308.25 |
| Cancelled contribution to KPI | $0.00 (blank in the uncoerced measure) |
| Non-cancelled revenue | $42,613,080.75 |
| Non-cancelled cost | $23,285,428.36 |
| Non-cancelled profit | $19,327,652.39 |
| Profit margin | 45.36% |
| Eligible shipments | 7,534 |
| Average revenue per eligible shipment | $5,656.10 |
| All shipments / boxes retained | 7,905 / 3,784,002 |

`44,692,389.00 = 42,613,080.75 + 2,079,308.25` for this dataset. At refresh, run the [status audit](../sql/dax-measure-verifications.sql) and [reconciliation](../sql/shipment-performance-validation.sql), then compare with the saved DAX query in Power BI. Check that the cancelled row remains in the status chart but contributes zero revenue, and that category revenue, region revenue and team profit agree with SQL.
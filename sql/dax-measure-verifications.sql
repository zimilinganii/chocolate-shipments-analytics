-- Run in the project database. Sales KPIs exclude cancelled and unrecognised statuses.
WITH Eligible AS (
 SELECT ShipmentID, PID, CONVERT(decimal(19,4),Amount) AS Amount, Boxes
 FROM dbo.fact_shipments
 WHERE Order_Status IN ('Delivered','Shipped','Placed')
), Totals AS (
 SELECT SUM(s.Amount) AS Revenue,
        SUM(CONVERT(float,s.Boxes) * CONVERT(float,p.Cost_per_box)) AS Cost,
        COUNT(DISTINCT s.ShipmentID)+COALESCE(MAX(CASE WHEN s.ShipmentID IS NULL THEN 1 ELSE 0 END),0) AS EligibleShipments
 FROM Eligible AS s
 LEFT JOIN dbo.dim_products AS p ON s.PID=p.PID
)
SELECT CAST(Revenue AS decimal(19,2)) AS Total_revenue,
       CAST(Cost AS decimal(19,2)) AS Total_cost,
       CAST(CONVERT(float,Revenue)-Cost AS decimal(19,2)) AS Total_profit,
       CAST(COALESCE(100.0*(CONVERT(float,Revenue)-Cost)/NULLIF(CONVERT(float,Revenue),0),0) AS decimal(19,6)) AS Margin_pct,
       CAST(Revenue/NULLIF(EligibleShipments,0) AS decimal(19,2)) AS Avg_revenue_per_eligible_shipment,
       EligibleShipments
FROM Totals;

-- Regression evidence: all-order amount = eligible order amount + excluded amount.
-- Cancelled orders are retained in this audit and in the shipment status visual.
SELECT Order_Status, COUNT_BIG(*) AS Shipment_rows,
       SUM(CONVERT(decimal(19,4),Amount)) AS Source_amount,
       SUM(CASE WHEN Order_Status IN ('Delivered','Shipped','Placed')
                THEN CONVERT(decimal(19,4),Amount) ELSE CONVERT(decimal(19,4),0) END) AS KPI_amount,
       CASE WHEN Order_Status IN ('Delivered','Shipped','Placed') THEN 'Included'
            WHEN Order_Status='Cancelled' THEN 'Excluded: cancelled'
            ELSE 'Excluded: review status' END AS KPI_treatment
FROM dbo.fact_shipments
GROUP BY Order_Status
ORDER BY Order_Status;
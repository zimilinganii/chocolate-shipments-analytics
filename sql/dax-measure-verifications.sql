SELECT SUM(dbo.fact_shipments.Amount) AS Total_revenue FROM dbo.fact_shipments;

SELECT CAST(SUM(CONVERT(float,s.Boxes) * CONVERT(float,p.Cost_per_box)) AS decimal(19,2)) AS Total_cost FROM dbo.fact_shipments AS s
INNER JOIN dbo.dim_products AS p
ON s.PID = p.PID;

SELECT CAST(
    (SELECT SUM(Amount) FROM dbo.fact_shipments)
    -
    (SELECT SUM(CONVERT(float,s.Boxes) * CONVERT(float,p.Cost_per_box))
     FROM dbo.fact_shipments AS s
     INNER JOIN dbo.dim_products AS p
     ON s.PID = p.PID) AS decimal(19,2)) AS Total_profit;

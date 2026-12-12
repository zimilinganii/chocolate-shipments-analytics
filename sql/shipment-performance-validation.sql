-- Shipment Performance: read-only reconciliation for the renamed star schema.
-- Sales include Delivered, Shipped and Placed only; all statuses remain in operations counts.
-- This is order value, not recognised accounting revenue.
-- Preserve native floating-point unit cost until the final display rounding.
WITH Fact AS (
 SELECT ShipmentID, PID, GID, SPID, Order_Status, CONVERT(decimal(19,4),Amount) AS Revenue, CONVERT(bigint,Boxes) AS Boxes
 FROM dbo.fact_shipments
), Eligible AS (
 SELECT * FROM Fact WHERE Order_Status IN ('Delivered','Shipped','Placed')
), Products AS (SELECT PID, Category, CONVERT(float,Cost_per_box) AS UnitCost FROM dbo.dim_products),
Costed AS (SELECT f.*, p.Category, CONVERT(float,f.Boxes)*p.UnitCost AS Cost FROM Eligible f LEFT JOIN Products p ON p.PID=f.PID),
T AS (
 SELECT SUM(Revenue) AS Revenue, SUM(Cost) AS Cost, (SELECT SUM(Boxes) FROM Fact) AS Boxes,
 COUNT(DISTINCT ShipmentID)+COALESCE(MAX(CASE WHEN ShipmentID IS NULL THEN 1 ELSE 0 END),0) AS EligibleShipments,
 (SELECT COUNT(DISTINCT ShipmentID)+COALESCE(MAX(CASE WHEN ShipmentID IS NULL THEN 1 ELSE 0 END),0) FROM Fact) AS Shipments
 FROM Costed
), Checks AS (
 SELECT 'Totals' AS Section, v.Metric AS Label, v.Val AS [Value] FROM T CROSS APPLY (VALUES
 ('Revenue',CAST(Revenue AS decimal(28,6))), ('Cost',CAST(Cost AS decimal(28,6))),
 ('Profit',CAST(CONVERT(float,Revenue)-Cost AS decimal(28,6))),
 ('Margin pct',CAST(COALESCE(100.0*(CONVERT(float,Revenue)-Cost)/NULLIF(CONVERT(float,Revenue),0),0) AS decimal(28,6))),
 ('Average revenue',CAST(Revenue/NULLIF(EligibleShipments,0) AS decimal(28,6))),
 ('Shipments',CAST(Shipments AS decimal(28,6))), ('Boxes',CAST(Boxes AS decimal(28,6)))) v(Metric,Val)
 UNION ALL SELECT 'Category revenue',Category,CAST(SUM(Revenue) AS decimal(28,6)) FROM Costed GROUP BY Category
 UNION ALL SELECT 'Region revenue',l.Region,CAST(SUM(f.Revenue) AS decimal(28,6)) FROM Eligible f LEFT JOIN dbo.dim_locations l ON l.GID=f.GID GROUP BY l.Region
 UNION ALL SELECT 'Status shipments',Order_Status,CAST(COUNT(DISTINCT ShipmentID)+MAX(CASE WHEN ShipmentID IS NULL THEN 1 ELSE 0 END) AS decimal(28,6)) FROM Fact GROUP BY Order_Status
 UNION ALL SELECT 'Team profit',p.Team,CAST(CONVERT(float,SUM(f.Revenue))-SUM(f.Cost) AS decimal(28,6)) FROM Costed f LEFT JOIN dbo.dim_people p ON p.SPID=f.SPID GROUP BY p.Team
)
SELECT Section, STRING_AGG(CONVERT(nvarchar(max), CONCAT(Label, '=', CASE WHEN Label='Margin pct' AND Section='Totals' THEN CONVERT(varchar(40),[Value]) ELSE CONVERT(varchar(40),CAST([Value] AS decimal(28,2))) END)), ' | ') WITHIN GROUP (ORDER BY Label) AS Reconciliation FROM Checks GROUP BY Section ORDER BY Section;
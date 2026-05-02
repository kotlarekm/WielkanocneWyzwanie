;WITH OBT 
AS 
(
SELECT fo.OrderID, fo.OrderDateKey, fo.ProductKey, fo.CustomerKey, fo.Quantity, 
fo.Revenue, fo.Cost, fo.IsReturned, 
dm.ProductName, dm.Category, dm.SubCategory, dm.UnitPrice, dm.UnitCost,
dm.IsActive, dm.Tags, 
dc.CustomerName, dc.City, dc.Region, dc.CustomerType,
dd.FullDate, dd.Year, dd.Quarter, dd.Month, dd.MonthName, dd.WeekOfYear, dd.DayOfWeek,
dd.DayName, dd.IsWeekend, dd.IsHoliday_PL, dd.FiscalYear, dd.FiscalQuarter, dd.YearMonth
FROM [dbo].[FactOrders] AS fo
LEFT JOIN [dbo].[DimProduct] AS dm ON fo.ProductKey = dm.ProductKey
LEFT JOIN [dbo].[DimCustomer] AS dc ON fo.CustomerKey = dc.CustomerKey
LEFT JOIN [dbo].[DimDate] AS dd ON fo.OrderDateKey = dd.DateKey
),

-- do eksploracji najlepiej wyrzuciæ sobie top 100 z tabeli
--SELECT TOP 100 *
--FROM OBT

-- Zad 1, obrót YTD do koñca marca 2026
--SELECT SUM(Revenue) AS DochodMarzecYTD
--FROM OBT
--WHERE Year = 2026 AND OrderDateKey <= 20260331

-- Obrót YTD 
--SELECT 
--	DISTINCT Year, Month, 
--	SUM(Revenue) OVER(PARTITION BY Year ORDER BY Month ) AS ObrótYTD
--FROM OBT
--ORDER BY Year, Month

--Zad 2 
sums AS (
    SELECT 
        YearMonth,
        SUM(Revenue) AS RevenueSum
    FROM OBT
    GROUP BY YearMonth
)

--SELECT
--    YearMonth,
--    RevenueSum,
--    RevenueSum - LAG(RevenueSum) OVER (ORDER BY YearMonth) AS RevenueGrowth
--FROM sums
--ORDER BY YearMonth;

SELECT
    YearMonth,
    RevenueSum,
    RevenueSum - LAG(RevenueSum) OVER (ORDER BY YearMonth) AS RevenueGrowth
FROM sums
ORDER BY RevenueGrowth;
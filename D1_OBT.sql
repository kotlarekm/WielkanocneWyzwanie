--;WITH OBT 
--AS 
--(
--SELECT fo.OrderID, fo.OrderDateKey, fo.ProductKey, fo.CustomerKey, fo.Quantity, 
--fo.Revenue, fo.Cost, fo.IsReturned, 
--dm.ProductName, dm.Category, dm.SubCategory, dm.UnitPrice, dm.UnitCost,
--dm.IsActive, dm.Tags, 
--dc.CustomerName, dc.City, dc.Region, dc.CustomerType,
--dd.FullDate, dd.Year, dd.Quarter, dd.Month, dd.MonthName, dd.WeekOfYear, dd.DayOfWeek,
--dd.DayName, dd.IsWeekend, dd.IsHoliday_PL, dd.FiscalYear, dd.FiscalQuarter, dd.YearMonth
--FROM [dbo].[FactOrders] AS fo
--LEFT JOIN [dbo].[DimProduct] AS dm ON fo.ProductKey = dm.ProductKey
--LEFT JOIN [dbo].[DimCustomer] AS dc ON fo.CustomerKey = dc.CustomerKey
--LEFT JOIN [dbo].[DimDate] AS dd ON fo.OrderDateKey = dd.DateKey
--)

-- do eksploracji najlepiej wyrzuciæ sobie top 100 z tabeli
--SELECT TOP 100 *
--FROM OBT

-- WHERE 1=1 - wygodnie siê potem pisze dodatkowe warunki - zawsze tak samo
--SELECT Category, SUM(Revenue) as Suma
--FROM OBT
--WHERE 1=1 
-- AND Month = 3 
-- AND Year = 2026
--GROUP BY Category

--SELECT SUM(Revenue) as Suma
--FROM OBT
-- 712374.85 ca³kowita suma

--SELECT SUM(Revenue) as Suma
--FROM OBT
--WHERE CustomerKey IN (5,6,7)

--SELECT 
--	(SELECT SUM(Revenue) as Suma FROM OBT WHERE CustomerKey IN (5,6,7) AND YearMonth = '2026-03') / 
--	(SELECT SUM(Revenue) as Suma FROM OBT WHERE YearMonth = '2026-03') * 100 AS UdzialProcent


;WITH OBT_PROMO
AS
(
SELECT fo.OrderID, fo.OrderDateKey, fo.ProductKey, fo.CustomerKey, fo.Quantity, 
fo.Revenue, fo.Cost, fo.IsReturned, 
dm.ProductName, dm.Category, dm.SubCategory, dm.UnitPrice, dm.UnitCost,
dm.IsActive, dm.Tags, 
dc.CustomerName, dc.City, dc.Region, dc.CustomerType,
fp.FactPromotionID, fp.PromotionKey, fp.StartDateKey, fp.EndDateKey,
dd.FullDate, dd.Year, dd.Quarter, dd.Month, dd.MonthName, dd.WeekOfYear, dd.DayOfWeek,
dd.DayName, dd.IsWeekend, dd.IsHoliday_PL, dd.FiscalYear, dd.FiscalQuarter, dd.YearMonth
FROM [dbo].[FactOrders] AS fo
LEFT JOIN [dbo].[DimProduct] AS dm ON fo.ProductKey = dm.ProductKey
LEFT JOIN [dbo].[DimCustomer] AS dc ON fo.CustomerKey = dc.CustomerKey
LEFT JOIN [dbo].[DimDate] AS dd ON fo.OrderDateKey = dd.DateKey
LEFT JOIN [dbo].[FactPromotions] AS fp ON dm.ProductKey = fp.ProductKey AND fo.OrderDateKey BETWEEN fp.StartDateKey AND fp.EndDateKey
)

SELECT TOP 100 *
FROM OBT_PROMO
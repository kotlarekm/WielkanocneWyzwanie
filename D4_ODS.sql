WITH OBT
AS
(
SELECT 
	o.OrderID,
	o.OrderDateKey,
	o.ProductKey,
	o.CustomerKey,
	o.Quantity, o.Revenue, o.Cost, o.IsReturned,
	o. OrderCreatedAt, o.ActualShipDateKey, o.IsExpress,
	c.MaxShipDays, c.SLA_Label,
	s.DelayReason, s.NewDeadlineDateKey
FROM ods.Orders AS o
LEFT JOIN ods.CustomerSLA AS c ON o.CustomerKey = c.CustomerKey
LEFT JOIN ods.ShipmentDelays AS s ON o.OrderID = s.OrderID
),

--SELECT COUNT(DISTINCT OrderID)
--FROM ods.ShipmentDelays

-- Przygotowanie flag i wskaznikow
OBT_WithDeadline 
AS 
(
SELECT *
	,CASE 
		WHEN IsExpress = 0 THEN	DATEADD(DAY, MaxShipDays, CAST(OrderCreatedAt AS DATE))
		WHEN IsExpress = 1 AND MaxShipDays = 1 THEN DATEADD(DAY, MaxShipDays, CAST(OrderCreatedAt AS DATE))
		ELSE DATEADD(DAY, (MaxShipDays-1), CAST(OrderCreatedAt AS DATE))
	END AS Deadline
FROM OBT
),

OBT_DeadlineWorkday
AS(
SELECT
o.*,
d.IsHoliday_PL, 
d.DayOfWeek,
CASE
WHEN d.IsHoliday_PL = 1 OR d.DayOfWeek = 7 THEN DATEADD(DAY, 1, CAST(o.Deadline AS DATE))
	ELSE o.Deadline
END	AS DeadlineWorkday
FROM OBT_WithDeadline AS o
LEFT JOIN ods.DimDate AS d ON d.DateKey = CONVERT(INT, FORMAT(o.Deadline, 'yyyyMMdd'))
),

OBT_Delayed
AS(
SELECT *,
CASE
	WHEN ISNUMERIC(o.NewDeadlineDateKey) = 1 THEN CONVERT(DATE, CONVERT(char(8),o.NewDeadlineDateKey))
	ELSE o.DeadlineWorkday
END AS DeadlineWorkdayNew
FROM OBT_DeadlineWorkday AS o
),

OBT_OTIF
AS(
SELECT *,
CASE
	WHEN CONVERT(DATE, CONVERT(char(8),o.ActualShipDateKey)) <= o.DeadlineWorkdayNew THEN 'OnTime'
	WHEN CONVERT(DATE, CONVERT(char(8),o.ActualShipDateKey)) > o.DeadlineWorkdayNew THEN 'Delayed'
	WHEN ISNULL(o.ActualShipDateKey, 1) = 1 THEN 'InProgress'
END AS Timely
FROM OBT_Delayed AS o
)

-- Zad 1
--SELECT 
--    Timely,
--    COUNT(*) AS Cnt,
--    100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS PctOfTotal
--FROM OBT_OTIF AS o
--LEFT JOIN ods.DimDate AS d 
--    ON d.DateKey = o.OrderDateKey
--WHERE d.YearMonth = '2026-03'
--GROUP BY Timely;

--Zad 2
--SELECT 
--    c.CustomerName,
--    o.Timely,
--    COUNT(*) AS Cnt,
--    100.0 * COUNT(*) 
--        / SUM(COUNT(*)) OVER (PARTITION BY c.CustomerName) AS PctWithinCustomer
--FROM OBT_OTIF AS o
--LEFT JOIN ods.DimDate AS d 
--    ON d.DateKey = o.OrderDateKey
--LEFT JOIN ods.DimCustomer AS c 
--    ON c.CustomerKey = o.CustomerKey
--GROUP BY c.CustomerName, o.Timely
--ORDER BY o.Timely, PctWithinCustomer;

-- Zad 5
SELECT 
    p.Category,
    o.Timely,
    COUNT(*) AS Cnt,
    100.0 * COUNT(*) 
        / SUM(COUNT(*)) OVER (PARTITION BY p.Category) AS PctWithinCategory
FROM OBT_OTIF AS o
LEFT JOIN ods.DimDate AS d 
    ON d.DateKey = o.OrderDateKey
LEFT JOIN ods.DimProduct AS p 
    ON p.ProductKey = o.ProductKey
GROUP BY p.Category, o.Timely
ORDER BY p.Category, o.Timely, PctWithinCategory;
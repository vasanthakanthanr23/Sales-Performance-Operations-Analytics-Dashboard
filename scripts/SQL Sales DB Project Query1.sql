Create Database SalesobsDB

USE SalesobsDB;
GO

-- 1. Check row counts across all 4 tables
SELECT 'Orders' AS TableName, COUNT(*) AS RowCounts FROM Orders
UNION ALL
SELECT 'OrderItems', COUNT(*) FROM OrderItems
UNION ALL
SELECT 'Customers', COUNT(*) FROM Customers
UNION ALL
SELECT 'Products', COUNT(*) FROM Products;

-- 2. Fix the 91 NULL cells in OrderItems
UPDATE OrderItems
SET discount_percentage = 
    CASE 
        WHEN gross_sales > 0 THEN ROUND(discount_amount / gross_sales, 4)
        ELSE 0 
    END
WHERE discount_percentage IS NULL;

USE SalesObsDB;
GO

-- Stored Procedure to extract and transform sales & operations data for Power BI
CREATE OR ALTER PROCEDURE sp_GetSalesAndOpsData
AS
BEGIN
    -- CTE + JOINs: Combine line items with order dates, operations, and product info
    WITH SalesBase AS (
        SELECT
            oi.order_id,
            o.order_date,
            o.order_status,
            o.sales_channel,
            o.customer_id,
            o.region,
            o.warehouse,
            o.delivery_days,
            o.estimated_delivery_days,
            o.delivery_status,
            o.return_status,
            oi.product_id,
            p.product_category,
            p.product_subcategory,
            oi.quantity,
            oi.gross_sales,
            oi.discount_amount,
            oi.net_sales,
            oi.product_cost,
            oi.profit
        FROM OrderItems oi
        INNER JOIN Orders o
            ON oi.order_id = o.order_id
        INNER JOIN Products p
            ON oi.product_id = p.product_id
        WHERE o.order_status <> 'Cancelled'
    )
    -- Window Function: Calculate running total revenue per region by date
    SELECT
        *,
        CASE 
            WHEN delivery_days <= estimated_delivery_days THEN 'On Time'
            ELSE 'Delayed'
        END AS sla_status,
        DENSE_RANK() OVER (
            PARTITION BY region
            ORDER BY gross_sales DESC
        ) AS regional_sale_rank
    FROM SalesBase;
END;
GO

-- Test the Stored Procedure
EXEC sp_GetSalesAndOpsData;

USE SalesobsDB;
GO

-- 1. Exact Product Categories (for Sheet 1)
SELECT DISTINCT product_category 
FROM Products 
ORDER BY product_category;

-- 2. Exact Regions, Years, and Actual Sales (for Sheet 2)
SELECT 
    o.region,
    YEAR(o.order_date) AS sales_year,
    ROUND(SUM(oi.gross_sales), 2) AS actual_gross_sales
FROM OrderItems oi
INNER JOIN Orders o ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY o.region, YEAR(o.order_date)
ORDER BY o.region, sales_year;
/* Category and product performance. */
USE SalesDataWarehouse;
GO

SELECT
    dp.category,
    dp.subcategory,
    SUM(fs.sales_amount) AS revenue,
    SUM(fs.quantity) AS units_sold,
    COUNT(DISTINCT fs.order_number) AS orders,
    CAST(1.0 * SUM(fs.sales_amount) / NULLIF(SUM(fs.quantity), 0) AS DECIMAL(18, 2))
        AS realized_unit_price
FROM gold.fact_sales AS fs
INNER JOIN gold.dim_products AS dp
    ON fs.product_key = dp.product_key
GROUP BY dp.category, dp.subcategory
ORDER BY revenue DESC;
GO

WITH product_sales AS (
    SELECT
        dp.product_key,
        dp.product_number,
        dp.product_name,
        dp.category,
        SUM(fs.sales_amount) AS revenue,
        SUM(fs.quantity) AS units_sold,
        COUNT(DISTINCT fs.order_number) AS orders
    FROM gold.fact_sales AS fs
    INNER JOIN gold.dim_products AS dp
        ON fs.product_key = dp.product_key
    GROUP BY
        dp.product_key,
        dp.product_number,
        dp.product_name,
        dp.category
)
SELECT TOP (20)
    product_number,
    product_name,
    category,
    revenue,
    units_sold,
    orders,
    DENSE_RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM product_sales
ORDER BY revenue DESC, product_number;
GO

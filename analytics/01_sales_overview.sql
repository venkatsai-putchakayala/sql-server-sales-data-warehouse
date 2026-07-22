/* Executive sales overview and monthly trend. */
USE SalesDataWarehouse;
GO

SELECT
    SUM(sales_amount) AS total_revenue,
    COUNT(DISTINCT order_number) AS total_orders,
    SUM(quantity) AS units_sold,
    COUNT(DISTINCT customer_key) AS purchasing_customers,
    CAST(1.0 * SUM(sales_amount) / NULLIF(COUNT(DISTINCT order_number), 0) AS DECIMAL(18, 2))
        AS average_order_value
FROM gold.fact_sales;
GO

SELECT
    DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1) AS sales_month,
    SUM(sales_amount) AS revenue,
    COUNT(DISTINCT order_number) AS orders,
    SUM(quantity) AS units_sold,
    CAST(
        100.0 * (
            SUM(sales_amount)
            - LAG(SUM(sales_amount)) OVER (
                ORDER BY DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1)
            )
        )
        / NULLIF(
            LAG(SUM(sales_amount)) OVER (
                ORDER BY DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1)
            ),
            0
        ) AS DECIMAL(10, 2)
    ) AS revenue_growth_pct
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1)
ORDER BY sales_month;
GO

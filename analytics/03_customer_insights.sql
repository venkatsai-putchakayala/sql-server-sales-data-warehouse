/* Customer value, recency, and behavioral segments. */
USE SalesDataWarehouse;
GO

WITH customer_metrics AS (
    SELECT
        dc.customer_key,
        dc.customer_number,
        CONCAT(dc.first_name, N' ', dc.last_name) AS customer_name,
        dc.country,
        MIN(fs.order_date) AS first_order_date,
        MAX(fs.order_date) AS last_order_date,
        COUNT(DISTINCT fs.order_number) AS order_count,
        SUM(fs.sales_amount) AS lifetime_revenue,
        SUM(fs.quantity) AS lifetime_units
    FROM gold.dim_customers AS dc
    INNER JOIN gold.fact_sales AS fs
        ON dc.customer_key = fs.customer_key
    GROUP BY
        dc.customer_key,
        dc.customer_number,
        dc.first_name,
        dc.last_name,
        dc.country
),
scored AS (
    SELECT
        *,
        NTILE(4) OVER (ORDER BY lifetime_revenue DESC) AS revenue_quartile
    FROM customer_metrics
)
SELECT TOP (50)
    customer_number,
    customer_name,
    country,
    first_order_date,
    last_order_date,
    order_count,
    lifetime_revenue,
    lifetime_units,
    CASE revenue_quartile
        WHEN 1 THEN N'High value'
        WHEN 2 THEN N'Growth'
        WHEN 3 THEN N'Occasional'
        ELSE N'Low value'
    END AS customer_segment
FROM scored
ORDER BY lifetime_revenue DESC, customer_number;
GO

SELECT
    dc.country,
    COUNT(DISTINCT fs.customer_key) AS purchasing_customers,
    SUM(fs.sales_amount) AS revenue,
    CAST(1.0 * SUM(fs.sales_amount) / NULLIF(COUNT(DISTINCT fs.customer_key), 0) AS DECIMAL(18, 2))
        AS revenue_per_customer
FROM gold.fact_sales AS fs
INNER JOIN gold.dim_customers AS dc
    ON fs.customer_key = dc.customer_key
GROUP BY dc.country
ORDER BY revenue DESC;
GO

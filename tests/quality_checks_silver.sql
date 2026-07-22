/*
Exploratory Silver checks.

Empty result sets are expected for defect searches. Distinct-value result sets
are included to make standardization easy to review manually.
*/
USE SalesDataWarehouse;
GO

-- Customer key defects: expect no rows.
SELECT cst_id, COUNT(*) AS record_count
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING cst_id IS NULL OR COUNT(*) > 1;

-- Customer outer whitespace: expect no rows.
SELECT cst_key, cst_firstname, cst_lastname
FROM silver.crm_cust_info
WHERE cst_key <> TRIM(cst_key)
   OR cst_firstname <> TRIM(cst_firstname)
   OR cst_lastname <> TRIM(cst_lastname);

-- Standardized customer values: review the small list.
SELECT DISTINCT cst_marital_status
FROM silver.crm_cust_info
ORDER BY cst_marital_status;

SELECT DISTINCT cst_gndr
FROM silver.crm_cust_info
ORDER BY cst_gndr;

-- Product defects: expect no rows.
SELECT prd_id, COUNT(*) AS record_count
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING prd_id IS NULL OR COUNT(*) > 1;

SELECT prd_id, prd_nm, prd_cost, prd_start_dt, prd_end_dt
FROM silver.crm_prd_info
WHERE prd_nm <> TRIM(prd_nm)
   OR prd_cost IS NULL
   OR prd_cost < 0
   OR prd_end_dt < prd_start_dt;

SELECT DISTINCT prd_line
FROM silver.crm_prd_info
ORDER BY prd_line;

-- Sales defects: expect no rows.
SELECT *
FROM silver.crm_sales_details
WHERE sls_order_dt > sls_ship_dt
   OR sls_order_dt > sls_due_dt;

SELECT DISTINCT sls_sales, sls_quantity, sls_price
FROM silver.crm_sales_details
WHERE sls_sales IS NULL
   OR sls_quantity IS NULL
   OR sls_price IS NULL
   OR sls_sales <= 0
   OR sls_quantity <= 0
   OR sls_price <= 0
   OR sls_sales <> sls_quantity * sls_price
ORDER BY sls_sales, sls_quantity, sls_price;

-- Very old dates are retained for review; future dates should not exist.
SELECT DISTINCT bdate
FROM silver.erp_cust_az12
WHERE bdate < '1924-01-01'
   OR bdate > CAST(GETDATE() AS DATE)
ORDER BY bdate;

SELECT DISTINCT gen
FROM silver.erp_cust_az12
ORDER BY gen;

SELECT DISTINCT cntry
FROM silver.erp_loc_a101
ORDER BY cntry;

-- Category whitespace: expect no rows.
SELECT *
FROM silver.erp_px_cat_g1v2
WHERE cat <> TRIM(cat)
   OR subcat <> TRIM(subcat)
   OR maintenance <> TRIM(maintenance);

SELECT DISTINCT maintenance
FROM silver.erp_px_cat_g1v2
ORDER BY maintenance;
GO

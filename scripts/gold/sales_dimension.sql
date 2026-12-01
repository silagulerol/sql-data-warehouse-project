use DataWarehouse;
GO

--Building fact: Use the dimension's surrogate keys instead of ID's
--to easily connect facts with dimensions
CREATE VIEW gold.fact_sales AS 
(
    SELECT
        --keys
        sd.[sls_ord_num] AS order_number
        --,[sls_prd_key]  --original id
        ,pr.product_key --surrogate key
        --,[sls_cust_id] --original id
        ,cu.customer_key --surrogate key
        --dates
        ,sd.[sls_order_dt] as order_date
        ,sd.[sls_ship_dt] as shipping_date
        ,sd.[sls_due_dt] as due_date
        --measures
        ,sd.[sls_sales] as sales_amount
        ,sd.[sls_quantity] as quantity
        ,sd.[sls_price] as price
    FROM silver.crm_sales_details sd
    LEFT JOIN gold.dim_products as pr ON sd.sls_prd_key = pr.product_number
    LEFT JOIN gold.dim_customers as cu ON sd.sls_cust_id = cu.customer_id
)



--==========================
-- FACT CHECK: check if all dimension tables can successfully join to the fact table
--==========================
/*
SELECT * FROM gold.fact_sales as sa
LEFT JOIN gold.dim_products as pr ON sa.product_key = pr.product_key
LEFT JOIN gold.dim_customers as cu ON sa.customer_key = cu.customer_key
WHERE cu.customer_key IS NULL OR pr.product_key IS NULL
*/

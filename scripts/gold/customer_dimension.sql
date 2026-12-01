USE DATAWAREHOUSE;
GO
 
CREATE VIEW gold.dim_customers AS
(
    SELECT 
        ROW_NUMBER() OVER (ORDER BY cst_id) AS customer_key
        ,ci.[cst_id] as customer_id
        ,ci.[cst_key] as customer_number
        ,ci.[cst_firstname] as first_name
        ,ci.[cst_lastname] as last_name
        ,la.[cntry] as country 
        ,ci.[cst_marital_status] as marital_status
        ,ci.[cst_gndr] AS gender
        ,ca.[bdate] as birthdate
        ,ci.[cst_create_date] as create_date
    FROM silver.crm_cust_info as ci
    LEFT JOIN silver.erp_cust_az12 as ca ON ci.cst_key = ca.cid
    LEFT JOIN silver.erp_loc_a101 as la ON ci.cst_key = la.cid
)


--==========================
-- CHECKING JOINING LOGIC
--==========================
/*
--After joining table, check if any duplicates were introduced by the join logic
SELECT 
    customer_id,
    count(*)
from(
    SELECT 
        ci.[cst_id] as customer_id
        ,ci.[cst_key] as customer_number
        ,ci.[cst_firstname] as first_name
        ,ci.[cst_lastname] as last_name
        ,la.[cntry] as country 
        ,ci.[cst_marital_status] as marital_status
        ,ci.[cst_gndr] AS gender
        ,ca.[bdate] as birthdate
        ,ci.[cst_create_date] as create_date
    FROM silver.crm_cust_info as ci
    LEFT JOIN silver.erp_cust_az12 as ca ON ci.cst_key = ca.cid
    LEFT JOIN silver.erp_loc_a101 as la ON ci.cst_key = la.cid
)t 
GROUP BY customer_id
HAVING count(*) > 1

--Data integration for ci.[cst_gndr] and ca.[gen] 
--Check every combinations for [cst_gndr] and ca.[gen] 
SELECT DISTINCT
     ci.[cst_gndr] AS Gender
    ,ca.[gen] as gen
FROM silver.crm_cust_info as ci
LEFT JOIN silver.erp_cust_az12 as ca ON ci.cst_key = ca.cid
LEFT JOIN silver.erp_loc_a101 as la ON ci.cst_key = la.cid

--After this query we see that gen is unnecessary column. it doesn't provide important information.
--NULLs often come from joined tables, NULL will appear if SQL finds no match!
--If there is important information in the second system(erp), then we can use below code fro gender column
--SELECT WHEN ci.[cst_key] != 'n/a' THEN ci.[cst_key]
--       ELSE COALESCE(ca.[gen], 'n/a')
--       END as new_gen

*/
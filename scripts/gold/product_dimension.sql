use DataWarehouse;
go
CREATE VIEW gold.dim_products AS
(
    SELECT
        ROW_NUMBER() OVER (ORDER BY prd_start_dt, prd_id) as product_key
        ,pi.[prd_id] as product_id
        ,pi.[prd_key] as product_number
        ,pi.[prd_nm] as product_name   
        ,pi.[cat_id] as category_id
        ,pcg.[cat] as category
        ,pcg.[subcat] as subcategory
        ,pcg.[maintenance]  
        ,pi.[prd_cost] as cost
        ,pi.[prd_line] as line
        ,pi.[prd_start_dt] as start_date
    FROM [silver].[crm_prd_info] as pi
    LEFT JOIN [silver].[erp_px_cat_g1v2] as pcg ON pi.cat_id = pcg.id
    --since [silver].[crm_prd_info] contains both historical and current data we make an condition to get current data only
    WHERE prd_end_dt IS NULL --filter out historical data 
)


--==========================
-- CHECKING JOINING LOGIC
--==========================
/*
SELECT 
    product_id,
    count(*)
FROM (
        SELECT
        ROW_NUMBER() OVER (ORDER BY prd_id) as product_key
        ,[prd_id] as product_id
        ,[cat_id] as category_id
        ,[prd_key] as product_number
        ,[prd_nm] as product_name
        ,[prd_cost] as cost
        ,[prd_line] as line
        ,[prd_start_dt] as start_date
        ,[cat] as category
        ,[subcat] as subcategory
        ,[maintenance] as maintenance
    FROM [silver].[crm_prd_info] as pi
    LEFT JOIN [silver].[erp_px_cat_g1v2] as pcg ON pi.cat_id = pcg.id
    --since [silver].[crm_prd_info] contains both historical and current data we make an condition to get current data only
    WHERE prd_end_dt IS NULL --filter out historical data
)t 
GROUP BY product_id
HAVING count(*) >1
*/
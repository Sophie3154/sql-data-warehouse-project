-- Check for duplicates
SELECT   cst_id,
         COUNT(*)
FROM     (SELECT ci.cst_id,
                 ci.cst_key,
                 ci.cst_firstname,
                 ci.cst_lastname,
                 ci.cst_marital_status,
                 ci.cst_gndr,
                 ci.cst_create_date,
                 ca.bdate,
                 ca.gen,
                 la.cntry
          FROM   silver.crm_cust_info AS ci
                 LEFT OUTER JOIN
                 silver.erp_cust_az12 AS ca
                 ON ci.cst_key = ca.cid
                 LEFT OUTER JOIN
                 silver.erp_loc_a101 AS la
                 ON ci.cst_key = la.cid) AS t
GROUP BY cst_id
HAVING   COUNT(*) > 1;

-- Data integration for gender columns
SELECT   DISTINCT ci.cst_gndr,
                  ca.gen,
                  CASE WHEN ci.cst_gndr != 'N/A' THEN ci.cst_gndr ELSE COALESCE (ca.gen, 'N/A') END AS new_gen -- CRM is the Master for gender info
FROM     silver.crm_cust_info AS ci
         LEFT OUTER JOIN
         silver.erp_cust_az12 AS ca
         ON ci.cst_key = ca.cid
         LEFT OUTER JOIN
         silver.erp_loc_a101 AS la
         ON ci.cst_key = la.cid
ORDER BY 1,
         2;

-- Check for data integrity
SELECT   prd_key,
         COUNT(*)
FROM     (SELECT pn.prd_id,
                 pn.cat_id,
                 pn.prd_key,
                 pn.prd_nm,
                 pn.prd_cost,
                 pn.prd_line,
                 pn.prd_start_dt,
                 pc.cat,
                 pc.subcat,
                 pc.maintenance
          FROM   silver.crm_prd_info AS pn
                 LEFT OUTER JOIN
                 silver.erp_px_cat_g1v2 AS pc
                 ON pn.cat_id = pc.id
          WHERE  prd_end_dt IS NULL) AS t -- Filter out all historical data
GROUP BY prd_key
HAVING   COUNT(*) > 1;

-- Foreign Key Integrity (Dimensions)
SELECT *
FROM   gold.fact_sales AS f
       LEFT OUTER JOIN
       gold.dim_customers AS c
       ON c.customer_key = f.customer_key
WHERE  c.customer_key IS NULL;

SELECT *
FROM   gold.fact_sales AS f
       LEFT OUTER JOIN
       gold.dim_products AS p
       ON p.product_key = f.product_key
WHERE  p.product_key IS NULL;


  create view "db_warehouse"."public_development"."stg_masked_transactions__dbt_tmp"
    
    
  as (
    

SELECT
    transaction_id,
    CONCAT(LEFT(user_id::text, 2), '****', RIGHT(user_id::text, 4)) AS user_id_masked,
    product_category,
    amount,
    currency,
    transaction_date,
    status,
    data_quality_score,
    is_anomaly
FROM "db_warehouse"."public"."stg_raw_transactions"
  );
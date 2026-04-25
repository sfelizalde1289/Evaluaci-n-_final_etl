
  create view "db_warehouse"."public"."stg_raw_transactions__dbt_tmp"
    
    
  as (
    

SELECT
    transaction_id,
    user_id,
    product_category,
    amount,
    currency,
    transaction_date,
    status,
    ingested_at,
    1.0 AS data_quality_score,
    CASE
        WHEN amount < 100 THEN 'BAJO'
        WHEN amount < 500 THEN 'MEDIO'
        ELSE 'ALTO'
    END AS transaction_value_tier,
    CASE
        WHEN amount < 0 THEN TRUE
        ELSE FALSE
    END AS is_anomaly,
    EXTRACT(DOW FROM transaction_date) IN (0,6) AS is_weekend,
    EXTRACT(DAY FROM transaction_date) AS transaction_day,
    EXTRACT(MONTH FROM transaction_date) AS transaction_month
FROM prod.raw_transactions
  );
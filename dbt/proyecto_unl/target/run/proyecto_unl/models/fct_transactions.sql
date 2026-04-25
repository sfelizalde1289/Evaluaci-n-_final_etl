
  
    

  create  table "db_warehouse"."public"."fct_transactions__dbt_tmp"
  
  
    as
  
  (
    

SELECT
    transaction_id,
    user_id,
    product_category,
    amount,
    transaction_date,
    status,
    data_quality_score,
    EXTRACT(YEAR FROM transaction_date) AS transaction_year,
    EXTRACT(QUARTER FROM transaction_date) AS transaction_quarter,
    CASE
        WHEN EXTRACT(MONTH FROM transaction_date) <= 6 THEN 'S1'
        ELSE 'S2'
    END AS transaction_semester,
    TO_CHAR(transaction_date, 'Day') AS transaction_day_name,
    data_quality_score * 0.8 + 
    (CASE WHEN amount > 0 THEN 1 ELSE 0 END) * 0.2 AS composite_reliability_score,
    is_anomaly
FROM "db_warehouse"."public"."stg_raw_transactions"
WHERE data_quality_score >= 0.7
  );
  

  
    

  create  table "db_warehouse"."public"."dim_users__dbt_tmp"
  
  
    as
  
  (
    

WITH user_metrics AS (
    SELECT
        user_id,
        COUNT(*) AS total_transactions,
        SUM(amount) AS lifetime_value,
        AVG(amount) AS avg_ticket_size,
        MAX(transaction_date) AS last_transaction_date,
        MIN(transaction_date) AS first_transaction_date
    FROM "db_warehouse"."public"."stg_raw_transactions"
    GROUP BY user_id
),

segments AS (
    SELECT
        user_id,
        total_transactions,
        lifetime_value,
        avg_ticket_size,
        last_transaction_date,
        first_transaction_date,
        NTILE(5) OVER (ORDER BY lifetime_value) AS value_segment,
        NTILE(5) OVER (ORDER BY total_transactions) AS frequency_segment,
        NTILE(5) OVER (ORDER BY last_transaction_date DESC) AS recency_segment
    FROM user_metrics
)

SELECT
    user_id,
    total_transactions,
    lifetime_value,
    avg_ticket_size,
    last_transaction_date,
    first_transaction_date,
    value_segment,
    frequency_segment,
    recency_segment,
    (value_segment + frequency_segment + recency_segment) / 3.0 AS rfm_score,
    CASE
        WHEN EXTRACT(DAY FROM (CURRENT_DATE - last_transaction_date)) <= 30 THEN TRUE
        ELSE FALSE
    END AS is_active_user,
    CASE
        WHEN EXTRACT(DAY FROM (CURRENT_DATE - last_transaction_date)) BETWEEN 31 AND 90 THEN TRUE
        ELSE FALSE
    END AS is_at_risk_user,
    CASE
        WHEN EXTRACT(DAY FROM (CURRENT_DATE - last_transaction_date)) > 90 THEN TRUE
        ELSE FALSE
    END AS is_churned_user,
    EXTRACT(DAY FROM (CURRENT_DATE - last_transaction_date)) AS days_since_last_transaction
FROM segments
  );
  

  create view "db_warehouse"."public_intermediate"."int_transactions_enriched__dbt_tmp"
    
    
  as (
    

WITH user_aggregates AS (
    SELECT
        user_id,
        COUNT(*) AS user_total_transactions,
        AVG(amount) AS user_avg_transaction_amount
    FROM "db_warehouse"."public"."stg_raw_transactions"
    GROUP BY user_id
),

category_aggregates AS (
    SELECT
        product_category,
        AVG(amount) AS category_avg_amount
    FROM "db_warehouse"."public"."stg_raw_transactions"
    GROUP BY product_category
),

daily_aggregates AS (
    SELECT
        transaction_date::DATE AS day,
        AVG(amount) AS daily_avg_amount
    FROM "db_warehouse"."public"."stg_raw_transactions"
    GROUP BY transaction_date::DATE
),

seven_day_moving_avg AS (
    SELECT
        t.transaction_id,
        AVG(t.amount) OVER (PARTITION BY t.user_id ORDER BY t.transaction_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS daily_amount_7day_moving_avg
    FROM "db_warehouse"."public"."stg_raw_transactions" t
)

SELECT
    t.transaction_id,
    t.user_id,
    t.amount,
    u.user_total_transactions,
    u.user_avg_transaction_amount,
    c.category_avg_amount,
    s.daily_avg_amount,
    m.daily_amount_7day_moving_avg,
    (t.amount - u.user_avg_transaction_amount) / NULLIF(u.user_avg_transaction_amount, 0) * 100 AS deviation_from_user_avg_pct,
    (t.amount - s.daily_avg_amount) / NULLIF(s.daily_avg_amount, 0) * 100 AS deviation_from_daily_avg_pct,
    (u.user_total_transactions * t.amount / NULLIF(t.amount, 0)) AS composite_reliability_score
FROM "db_warehouse"."public"."stg_raw_transactions" t
LEFT JOIN user_aggregates u ON t.user_id = u.user_id
LEFT JOIN category_aggregates c ON t.product_category = c.product_category
LEFT JOIN daily_aggregates s ON t.transaction_date::DATE = s.day
LEFT JOIN seven_day_moving_avg m ON t.transaction_id = m.transaction_id
  );
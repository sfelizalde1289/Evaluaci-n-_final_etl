{{ config(materialized='view', schema='development') }}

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
FROM {{ ref('stg_raw_transactions') }}
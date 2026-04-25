

SELECT
    t.transaction_id,
    -- Usamos el prefijo public. para asegurar que dbt la encuentre
    public.pseudonymize_user(t.user_id) AS user_pseudo_id,
    t.amount,
    t.transaction_date,
    t.status
FROM "db_warehouse"."public"."fct_transactions" t
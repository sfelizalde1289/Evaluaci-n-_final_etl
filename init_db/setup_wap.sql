-- 1. Crear esquemas necesarios
CREATE SCHEMA IF NOT EXISTS audit;
CREATE SCHEMA IF NOT EXISTS prod;
CREATE SCHEMA IF NOT EXISTS analytics;

-- 2. Crear tabla en esquema AUDIT (donde escribe Airflow inicialmente)
CREATE TABLE IF NOT EXISTS audit.raw_transactions (
    transaction_id VARCHAR(50) PRIMARY KEY,
    user_id INT,
    amount NUMERIC(10, 2),
    transaction_date TIMESTAMP,
    status VARCHAR(20)
);

-- 3. Crear tabla en esquema PROD (la que dbt está buscando)
CREATE TABLE IF NOT EXISTS prod.raw_transactions (
    transaction_id VARCHAR(50) PRIMARY KEY,
    user_id INT,
    amount NUMERIC(10, 2),
    transaction_date TIMESTAMP,
    status VARCHAR(20)
);

-- 4. Tabla para el monitor de frescura (Tarea 2 del DAG)
CREATE TABLE IF NOT EXISTS audit.data_freshness_monitor (
    id SERIAL PRIMARY KEY,
    table_name VARCHAR(100),
    actual_arrival_time TIMESTAMP,
    status VARCHAR(20)
);

-- 5. Función de seudonimización (debe estar en public para ser global)
CREATE OR REPLACE FUNCTION public.pseudonymize_user(original_id INT)
RETURNS TEXT AS $$
BEGIN
    RETURN 'U_' || SUBSTRING(MD5('SALT_STALIN_' || original_id::TEXT) FROM 1 FOR 16);
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- 6. Script de carga inicial (para que dbt siempre encuentre datos al probar)
INSERT INTO prod.raw_transactions (transaction_id, user_id, amount, transaction_date, status)
VALUES 
('TXN001', 101, 250.00, NOW(), 'COMPLETED'),
('TXN002', 102, 125.50, NOW(), 'COMPLETED')
ON CONFLICT (transaction_id) DO NOTHING;
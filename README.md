Proyecto Final ETL - Stalin

Descripción
Este proyecto implementa un pipeline de datos completo utilizando una arquitectura moderna.

Arquitectura y Tecnologías
Orquestación: Apache Airflow.

Ingesta: Python scripts hacia MinIO (S3).

Calidad de Datos: Great Expectations (Quality Gate bloqueante).

Procesamiento: Apache Spark (Enmascaramiento PII).

Transformación: dbt (Modelado Dimensional).

Base de Datos: PostgreSQL.

Cómo funciona
El DAG coordina desde la llegada del dato crudo hasta su transformación final, asegurando que solo los datos que pasan las pruebas de calidad sean procesados y modelados.

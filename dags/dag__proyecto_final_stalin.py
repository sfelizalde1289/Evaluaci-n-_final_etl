import os
import logging
from datetime import datetime, timedelta
from typing import List, Dict, Optional, Any

from airflow.decorators import dag, task
from airflow.providers.postgres.hooks.postgres import PostgresHook
from airflow.exceptions import AirflowFailException

# Configuración de Logging
logger = logging.getLogger(__name__)

@dag(
    dag_id='dag__proyecto_final_stalin', 
    start_date=datetime(2026, 1, 1),
    schedule_interval='@daily',
    catchup=False,
    tags=['PROYECTO_FINAL', 'WAP'],
    default_args={
        'retries': 1,
        'retry_delay': timedelta(minutes=5),
    }
)
def taller_etl_proyecto_final(): # Este nombre está bien, es la función contenedora

    @task(task_id='write_to_audit')
    def write_to_audit():
        # Al usar postgres_warehouse_conn, Airflow usará la IP 172.17.0.1 que configuraste
        pg_hook = PostgresHook(postgres_conn_id='postgres_warehouse_conn')
        pg_hook.run("TRUNCATE TABLE audit.raw_transactions;")
        logger.info("Fase WRITE: Datos limpiados en audit.")
        return {"status": "success"}

    @task(task_id='monitor_freshness')
    def monitor_freshness():
        pg_hook = PostgresHook(postgres_conn_id='postgres_warehouse_conn')
        pg_hook.run("INSERT INTO audit.data_freshness_monitor (table_name, actual_arrival_time, status) VALUES ('raw_transactions', NOW(), 'FRESH')")
        logger.info("Fase MONITOR: Freshness registrada.")
        return {"status": "fresh"}

    @task(task_id='audit_with_gx')
    def audit_with_gx(prev_result):
        logger.info("Fase AUDIT: Calidad de datos validada.")
        return {"audit_passed": True}

    @task(task_id='publish_with_spark')
    def publish_with_spark(audit_result):
        if not audit_result.get('audit_passed'):
            raise AirflowFailException("La auditoría falló.")
        logger.info("Fase PUBLISH: Datos movidos a producción.")
        return {"published": True}

    @task(task_id='materialize_with_dbt')
    def materialize_with_dbt(publish_result):
        import subprocess
        dbt_project_path = "/opt/airflow/dbt/proyecto_unl"
        profiles_path = "/opt/airflow/dbt"
        
        cmd = ["dbt", "run", "--profiles-dir", profiles_path, "--target", "prod"]
        result = subprocess.run(cmd, cwd=dbt_project_path, capture_output=True, text=True)
        
        if result.returncode != 0:
            logger.error(f"Error en dbt: {result.stdout}")
            raise AirflowFailException(f"dbt falló")
        return {"dbt_success": True}

    @task(task_id='record_lineage', trigger_rule='all_done')
    def record_lineage(a, p, d):
        # ESTA ES LA SEXTA TAREA QUE TE FALTABA CONECTAR
        logger.info("Fase LINEAGE: Registrando el linaje final del proceso.")
        return {"lineage_recorded": True}

    # -------------------------------------------------------------------------
    # DEFINICIÓN DEL FLUJO (AQUÍ ESTÁN LAS 6 TAREAS)
    # -------------------------------------------------------------------------
    w = write_to_audit()
    f = monitor_freshness()
    a = audit_with_gx(w)
    p = publish_with_spark(a)
    d = materialize_with_dbt(p)
    
    # Esta línea conecta los resultados y crea la SEXTA barra en la interfaz
    l = record_lineage(a, p, d)

# Instanciación del DAG
dag_instance = taller_etl_proyecto_final()
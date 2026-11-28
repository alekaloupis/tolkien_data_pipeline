
import os
from datetime import datetime

from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.operators.trigger_dagrun import TriggerDagRunOperator

from cosmos import (
    DbtTaskGroup,
    ProjectConfig,
    ProfileConfig,
    ExecutionConfig,
)

from cosmos.operators.local import DbtRunOperationLocalOperator
from cosmos.profiles import PostgresUserPasswordProfileMapping


# --------------------------------------------------
# CONFIGURAÇÕES GERAIS DO DBT
# --------------------------------------------------

DBT_PROJECT_PATH = "/opt/airflow/dbt_tolkien"
DBT_EXECUTABLE_PATH = (
    f"{os.environ['AIRFLOW_HOME']}/dbt_venv/bin/dbt"
)

# Conexão do banco de dados gerenciada pelo Cosmos
profile_config = ProfileConfig(
    profile_name="default",
    target_name="dev",
    profile_mapping=PostgresUserPasswordProfileMapping(
        conn_id="airflow_db",
        profile_args={"schema": "public"},
    ),
)

execution_config = ExecutionConfig(
    dbt_executable_path=DBT_EXECUTABLE_PATH,
)


# --------------------------------------------------
# 1. DAG DE TRANSFORMAÇÃO DBT + COSMOS
# --------------------------------------------------

with DAG(
    dag_id="tolkien_dbt_transformations",
    start_date=datetime(2024, 1, 1),
    schedule_interval=None,
    catchup=False,
    tags=["dbt", "tolkien"],
) as dbt_dag:

    # Executa a macro dbt para criar as funções (UDFs) no PostgreSQL
    criar_funcoes_tratamento = DbtRunOperationLocalOperator(
        task_id="criar_funcoes_tratamento",
        project_dir=DBT_PROJECT_PATH,
        profile_config=profile_config,
        macro_name="criar_funcoes_tratamento",
        dbt_executable_path=DBT_EXECUTABLE_PATH,
        install_deps=True,
    )

    # Grupo de tarefas gerado automaticamente pelo Cosmos
    dbt_transformations = DbtTaskGroup(
        group_id="dbt_transformations",
        project_config=ProjectConfig(
            dbt_project_path=DBT_PROJECT_PATH,
        ),
        profile_config=profile_config,
        execution_config=execution_config,
        operator_args={
            "install_deps": True,
        },
    )

    # A criação das funções precisa terminar antes dos modelos
    criar_funcoes_tratamento >> dbt_transformations


# --------------------------------------------------
# 2. DAG DE EXTRAÇÃO (PYTHON -> DBT)
# --------------------------------------------------

with DAG(
    dag_id="tolkien_extract_and_transform",
    start_date=datetime(2024, 1, 1),
    schedule_interval="@daily",
    catchup=False,
    tags=["extract", "tolkien"],
) as extract_dag:

    extract_task = BashOperator(
        task_id="extract_api_to_bronze",
        bash_command="python /opt/airflow/scripts/extract_api.py",
    )

    trigger_dbt = TriggerDagRunOperator(
        task_id="trigger_dbt_transformations",
        trigger_dag_id="tolkien_dbt_transformations",
        wait_for_completion=True,
    )

    extract_task >> trigger_dbt

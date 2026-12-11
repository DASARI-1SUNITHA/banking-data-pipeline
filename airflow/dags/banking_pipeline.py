
from datetime import datetime, timedelta

from airflow import DAG
from airflow.providers.standard.operators.bash import BashOperator

DBT = "/home/sunitha/banking-data-pipeline/dbt_venv/bin/dbt"
PROJECT = "/home/sunitha/banking-data-pipeline/dbt/banking_dbt"
PROFILES = "/home/sunitha/.dbt"

def dbt_command(command):
    return (
        f"DBT_ENGINE_MANAGE_STATE=0 "
        f"{DBT} {command} "
        f"--project-dir {PROJECT} "
        f"--profiles-dir {PROFILES}"
    )

default_args = {
    "owner": "data_engineering",
    "retries": 1,
    "retry_delay": timedelta(minutes=2),
}

with DAG(
    dag_id="banking_data_pipeline",
    default_args=default_args,
    start_date=datetime(2026, 12, 8),
    schedule=None,
    catchup=False,
    tags=["banking", "snowflake", "dbt"],
) as dag:

    staging_cleansing = BashOperator(
        task_id="staging_and_cleansing",
        bash_command=dbt_command(
            "run --select stg_customers stg_customers_dedup stg_transactions"
        ),
    )

    data_validation = BashOperator(
        task_id="data_validation",
        bash_command=dbt_command(
            "run --select stg_customer_email_validation "
            "stg_transaction_validation stg_transaction_customer_check"
        ),
    )

    analytics_transformation = BashOperator(
        task_id="analytics_transformation",
        bash_command=dbt_command(
            "run --select path:models/analytics"
        ),
    )

    data_quality_tests = BashOperator(
        task_id="data_quality_tests",
        bash_command=dbt_command("test"),
    )

    (
        staging_cleansing
        >> data_validation
        >> analytics_transformation
        >> data_quality_tests
    )

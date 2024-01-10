"""
Archive History of Users, Roles, Grants,Warehouses and Queries by Warehouse
"""
from datetime import timedelta

import pendulum
from airflow import DAG
from airflow.models.baseoperator import chain
from airflow.utils.dates import days_ago
from airflow.utils.task_group import TaskGroup
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from deel_custom_packages.utils.slack_utils import slack_alert


OWNER = "Bilal"
DAG_ID = "snowflake_security"

default_args = {
    "owner": OWNER,
    "start_date": days_ago(1),
    "tags": ["snowflake", "security"],
    "retry_delay": timedelta(seconds=30),
    "depends_on_past": False,
    "catchup": False,
    "execution_timeout": timedelta(minutes=120),
    "on_failure_callback": slack_alert,
    "params": {
        "date_from": pendulum.today(tz="UTC").subtract(days=1).strftime("%Y-%m-%d"),
        "date_to": pendulum.today(tz="UTC").strftime("%Y-%m-%d"),
    },
    # "doc_md": "README.md",
}


with DAG(
    DAG_ID,
    default_args=default_args,
    params=default_args["params"],
    max_active_runs=1,
    catchup=False,
    schedule_interval="@daily",
) as dag:
    create_schema = SnowflakeOperator(
        task_id="create_schema",
        dag=dag,
        sql="ddl/create_schema.sql",
        snowflake_conn_id="snowflake_load_conn",
    )

    group_list = []
    for grant_type in ["users", "roles", "warehouses", "access_history"]:
        with TaskGroup(group_id=grant_type) as tg:
            read_data = SnowflakeOperator(
                task_id=f"ingest_{grant_type}",
                dag=dag,
                do_xcom_push=True,
                sql=f"sql/load_{grant_type}.sql",
                snowflake_conn_id="snowflake_load_conn",
            )
            archive_type = "query_history" if grant_type == "warehouses" else "grants"
            if grant_type not in ("access_history"):
                load_data = SnowflakeOperator(
                    task_id=f"ingest_{archive_type}_{grant_type}",
                    dag=dag,
                    sql=f"sql/load_{archive_type}_{grant_type}.sql",
                    snowflake_conn_id="snowflake_load_conn",
                )

                read_data >> load_data
            group_list.append(tg)

    chain(create_schema, group_list)

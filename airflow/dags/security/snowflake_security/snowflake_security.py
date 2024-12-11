"""
Archive History of Users, Roles, Grants,Warehouses and Queries by Warehouse
"""

from datetime import timedelta

from airflow import DAG
from airflow.models.baseoperator import chain
from airflow.utils.dates import days_ago
from airflow.utils.task_group import TaskGroup
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.airflow_utils import is_prod


DAG_ID = get_current_folder_name()  # snowflake_security

default_args = {
    "owner": get_owner("data_platform"),
    "start_date": days_ago(1),
    "retry_delay": timedelta(seconds=30),
    "depends_on_past": False,
    "catchup": False,
    "execution_timeout": timedelta(minutes=120),
    "on_failure_callback": slack.send_dag_failure_alert,
    "doc_md": "README.md",
}


with DAG(
    DAG_ID,
    default_args=default_args,
    max_active_runs=1,
    catchup=False,
    schedule_interval="@daily" if is_prod() else None,
    concurrency=2,
    doc_md="README.md",
    tags=["snowflake", "security"],
) as dag:
    create_schema = SnowflakeOperator(
        task_id="create_schema",
        dag=dag,
        sql="ddl/create_schema.sql",
        snowflake_conn_id="snowflake_load_conn",
    )

    create_wh_configs = SnowflakeOperator(
        task_id="create_wh_configs",
        dag=dag,
        sql="ddl/warehouse_configurations.sql",
        snowflake_conn_id="snowflake_load_conn",
    )

    group_list = []
    for grant_type in [
        "users",
        "roles",
        "warehouses",
        "access_history",
        "account_usage_query_history",
    ]:
        with TaskGroup(group_id=grant_type) as tg:
            read_data = SnowflakeOperator(
                task_id=f"ingest_{grant_type}",
                dag=dag,
                do_xcom_push=True,
                sql=f"sql/load_{grant_type}.sql",
                snowflake_conn_id="snowflake_security_conn",
            )
            archive_type = (
                "admin" if grant_type == "account_usage_query_history" else "grants"
            )
            if grant_type not in [
                "access_history",
                "warehouses",
                "users",  # TODO: Added because we have lots of users and it should be reduced before removing it
                "roles",  # TODO: Added because we have lots of roles and timing out
            ]:
                load_data = SnowflakeOperator(
                    task_id=f"ingest_{archive_type}_{grant_type}",
                    dag=dag,
                    sql=f"sql/load_{archive_type}_{grant_type}.sql",
                    snowflake_conn_id="snowflake_security_conn",
                )

                read_data >> load_data
            group_list.append(tg)

    chain(create_schema, create_wh_configs, group_list)

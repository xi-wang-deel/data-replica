import os
from datetime import datetime, timedelta
from airflow.decorators import dag
from airflow.operators.dummy import DummyOperator
from airflow.operators.python import PythonOperator
from dag_owners.owners import get_owner
from deel_custom_packages.operators.jira import JiraAdminApiOperator
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import (
    create_table,
    drop_table,
    load_delta_table,
    insert_delta_data
)

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2024, 1, 1),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}

raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")
airflow_audit_cols = {
    "_audit_created_date": "TIMESTAMP_TZ",
    "_audit_created_by": "VARCHAR",
}
custom_field_values_cols = {
    "ID": "VARCHAR NOT NULL PRIMARY KEY",
    "ALLOWED_VALUES": "VARIANT",
}

configs = [
    {
        "dag_id": "read_jira_custom_field_values_api",
        "dataset": "jira_custom_field_values",
        "is_paginated": False,
        "table_cols": custom_field_values_cols,
        "unique_key": "id",
    },
]


for config in configs:
    @dag(
        dag_id=config["dag_id"],
        schedule_interval="@daily" if is_prod() else None,
        tags=["api", "jira"],
        default_args=default_args,
        description="Fetch Jira custom fields data via API",
        max_active_runs=1,
        dagrun_timeout=timedelta(minutes=60),
        catchup=False,
    )
    def jira_api_dag():
        start_task = DummyOperator(task_id='start_task')
        end_task = DummyOperator(task_id='end_task')

        get_data = JiraAdminApiOperator(
            task_id="get_data",
            dataset=config["dataset"],
            is_paginated=config["is_paginated"],
            execution_timeout=timedelta(minutes=60),
            on_failure_callback=slack.send_task_failure_alert,
        )

        t_create_table = PythonOperator(
            task_id="create_table",
            provide_context=True,
            python_callable=create_table,
            op_kwargs={
                "db": raw_db,
                "schema": "api",
                "table_name": config["dataset"],
                "cols_dict": {**config["table_cols"], **airflow_audit_cols},
                "role": role,
            },
        )

        t_create_delta = PythonOperator(
            task_id="create_delta",
            provide_context=True,
            python_callable=create_table,
            op_kwargs={
                "db": raw_db,
                "schema": "api",
                "table_name": f"{config['dataset']}_delta",
                "cols_dict": config["table_cols"],
                "drop_first": True,
                "role": role,
            },
        )

        t_load_delta = PythonOperator(
            task_id="load_delta",
            python_callable=load_delta_table,
            provide_context=True,
            op_kwargs={"task_id": "get_data", "role": role, "warehouse": warehouse},
        )

        t_merge_data = PythonOperator(
            task_id="merge_data",
            python_callable=insert_delta_data,
            provide_context=True,
            op_kwargs={
                "db": raw_db,
                "table_name": config["dataset"],
                "unique_key": config["unique_key"],
                "role": role,
                "warehouse": warehouse,
            },
        )

        t_drop_delta = PythonOperator(
            task_id="drop_delta",
            provide_context=True,
            python_callable=drop_table,
            op_kwargs={
                "db": raw_db,
                "schema": "api",
                "table_name": f"{config['dataset']}_delta",
                "role": role,
                "warehouse": warehouse,
            },
        )

        start_task >> [
            get_data, t_create_delta
            ] >> t_load_delta >> t_merge_data >> t_drop_delta >> end_task
        start_task >> t_create_table >> t_merge_data >> t_drop_delta >> end_task

    jira_api_dag()

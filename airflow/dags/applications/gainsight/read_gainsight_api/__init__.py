from datetime import datetime, timedelta
from airflow import DAG
import pendulum

from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

# from airflow.operators.bash import BashOperator

from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.operators.gainsight import GainsightApiOperator
from deel_custom_packages.utils.slack_utils import slack

# from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from airflow.utils.task_group import TaskGroup
from deel_custom_packages.utils.airflow_utils import is_prod


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2024, 3, 5),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
    "params": {
        "date_from": pendulum.today(tz="UTC").subtract(days=3).strftime("%Y-%m-%d"),
        "date_to": pendulum.today(tz="UTC").strftime("%Y-%m-%d"),
        "page_size": 1000,
    },
    "concurrency": 1,
}

columns_dict = {
    "task": [
        "Gsid",
        "ModifiedDate",
    ],
    "cta": [
        "name",
        "Comments",
        "CompanyId",
        "ModifiedDate",
        "ModifiedById",
    ],
}
with DAG(
    dag_id=get_current_folder_name(),  # read_gainsight_api
    schedule_interval="@daily" if is_prod() else None,
    tags=["gainsight", "api", "dbt"],
    default_args=default_args,
    max_active_runs=1,
    concurrency=1,
    doc_md="README.md",
    description="Fetch gainsight data and create data models",
    catchup=False,
) as dag:

    create_schema = SnowflakeOperator(
        task_id="create_schema",
        dag=dag,
        sql="ddl/create_schema.sql",
        snowflake_conn_id="snowflake_load_conn",
    )

    # transform = BashOperator(
    #     dag=dag,
    #     task_id="dbt_build",
    #     bash_command=f"dbt --use-experimental-parser build -s tag:api_gainsight {DBT_CONFIG}",
    #     on_failure_callback=send_dbt_failure_alert,
    # )
    groups = []
    for endpoint in ["task", "cta", "successPlan", "activity"]:
        with TaskGroup(group_id=endpoint, dag=dag) as tg:
            extract = GainsightApiOperator(
                task_id="fetch",
                endpoint_type=endpoint,
                columns_list=(
                    columns_dict.get(endpoint)
                    if endpoint in columns_dict
                    else columns_dict["task"]
                ),
                date_from="{{ params.date_from }}",
                date_to="{{ params.date_to }}",
                page_size="{{ params.page_size }}",
            )

            load = SnowflakeOperator(
                task_id="stage",
                snowflake_conn_id="snowflake_load_conn",
                sql=f"""{{{{ task_instance.xcom_pull(task_ids='{endpoint}.fetch') }}}}""",
            )

            create_schema >> extract >> load
            groups.append(tg)

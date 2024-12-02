from datetime import datetime, timedelta
import os
from airflow.decorators import dag
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.operators.typeform import TypeformOpperator
from deel_custom_packages.operators.bash import CustomBashOperator
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.airflow_utils import is_prod


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2022, 8, 7),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
    "doc_md": "README.md",
    "params": {
        "date_from": "2022-01-01T12:48:26Z",
        "force_resync": False,
        "endpoints": [
            "mgUwvsKu",
            "dMKUxHlw",
            "fiTacGjM",
            "uCQtcNoh",
            "No8lb4eB",
            "qxOCY3x6",
            "dkXv5BrB",
            "mChFUBrz",
            "LVT4GbZt",
            "Stclo3y1",
            "pagiY5uG",
            "Ku4xnuGR",
        ],
    },
}

raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")


@dag(
    dag_id=get_current_folder_name(),  # read_typeform_api
    schedule_interval="0 */3 * * *" if is_prod() else None,
    tags=["typeform", "api", "dbt"],
    default_args=default_args,
    render_template_as_native_obj=True,
    max_active_runs=1,
    doc_md="README.md",
    catchup=False,
)
def main():
    dbt_build = CustomBashOperator(
        task_id="dbt_build",
        bash_command=f"dbt --use-experimental-parser build -s tag:typeform {DBT_CONFIG}",
        on_failure_callback=slack.send_dbt_failure_alert,
    )

    api_task = TypeformOpperator(
        task_id="fetch_endpoints",
        dataset="TYPEFORM_API_DATA",
        date_from="{{ params.date_from }}",
        force_resync="{{ params.force_resync }}",
        endpoints="{{ params.endpoints }}",
    )

    stage_task = SnowflakeOperator(
        task_id="stage_data",
        snowflake_conn_id="snowflake_load_conn",
        sql="{{ task_instance.xcom_pull(task_ids='fetch_endpoints') }}",
    )

    get_form_questions = TypeformOpperator(
        task_id="get_form_questions",
        dataset="TYPEFORM_QUESTIONS",
        endpoints="{{ params.endpoints }}",
    )

    stage_form_questions = SnowflakeOperator(
        task_id="stage_form_questions",
        snowflake_conn_id="snowflake_load_conn",
        sql="{{ task_instance.xcom_pull(task_ids='get_form_questions') }}",
    )

    api_task >> stage_task >> dbt_build

    get_form_questions >> stage_form_questions


main()

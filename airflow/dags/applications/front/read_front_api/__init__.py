import os
from datetime import datetime, timedelta
from airflow import DAG
import pendulum
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.operators.front import FrontApiOperator

from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import dbt_post_execution_callback
from airflow.utils.task_group import TaskGroup
from deel_custom_packages.utils.airflow_utils import is_prod

RAW_DB = os.getenv("SNOWFLAKE_RAW_DB", "DEV_RAW")

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2021, 9, 21),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
    "params": {
        "date_from": pendulum.today(tz="UTC").subtract(days=1).strftime("%Y-%m-%d"),
        "date_to": pendulum.today(tz="UTC").strftime("%Y-%m-%d"),
        "wait_time_seconds": 30,
        "max_api_retry": 5,
    },
    "concurrency": 1,
}

columns_dict = {
    "messages": [
        "Activity ID",
        "Type",
        "Source",
        "Message ID",
        "Conversation ID",
        "Segment",
        "Segment start",
        "Segment end",
        "Direction",
        "Status",
        "Status at activity time",
        "Inbox",
        "Inbox API ID",
        "Inbox at activity time",
        "Inbox API IDs at activity time",
        "Previous inbox IDs",
        "Message date",
        "Autoreply",
        "Reaction time",
        "Total reply time",
        "Handle time",
        "Response time",
        "Stage resolution time",
        "Replies to resolution",
        "Attributed to",
        "Assignee",
        "Author",
        "Contact name",
        "Contact handle",
        "Account names",
        "To",
        "Cc",
        "Bcc",
        "Extract",
        "Tags",
        "Tag API IDs",
        "Tags at activity time",
        "Tag API IDs at activity time",
        "Tag application duration",
        "Activity API ID",
        "Message API ID",
        "Comment API ID",
        "Conversation API ID",
        "Message original ID",
        "New Conversation",
        "First response",
        "Business hours",
        "Subject",
        "Account name",
        "Survey rating",
        "Survey comment",
        "Segment closed",
        "Segment contains messages",
        "Last segment activity",
    ],
    "events": [
        "Activity ID",
        "Type",
        "Source",
        "Message ID",
        "Conversation ID",
        "Segment",
        "Segment start",
        "Segment end",
        "Direction",
        "Status",
        "Status at activity time",
        "Inbox",
        "Inbox API ID",
        "Inbox at activity time",
        "Inbox API IDs at activity time",
        "Previous inbox IDs",
        "Message date",
        "Autoreply",
        "Reaction time",
        "Total reply time",
        "Handle time",
        "Response time",
        "Stage resolution time",
        "Replies to resolution",
        "Attributed to",
        "Assignee",
        "Author",
        "Contact name",
        "Contact handle",
        "Account names",
        "To",
        "Cc",
        "Bcc",
        "Extract",
        "Tags",
        "Tag API IDs",
        "Tags at activity time",
        "Tag API IDs at activity time",
        "Tag application duration",
        "Activity API ID",
        "Message API ID",
        "Comment API ID",
        "Conversation API ID",
        "Message original ID",
        "New Conversation",
        "First response",
        "Business hours",
        "Subject",
        "Account name",
        "Survey rating",
        "Survey comment",
        "Segment closed",
        "Segment contains messages",
        "Last segment activity",
    ],
}

create_schema_params = {
    "warehouse_": "LOADING" if is_prod() else "DEV",
    "messages_table": f"{RAW_DB}.api.t_front_messages_api_data",
    "messages_view": f"{RAW_DB}.api.front_messages_api_data",
    "events_table": f"{RAW_DB}.api.t_front_events_api_data",
    "events_view": f"{RAW_DB}.api.front_events_api_data",
    "messages_columns": columns_dict["messages"],
    "events_columns": columns_dict["events"],
}

dag = DAG(
    dag_id=get_current_folder_name(),  # read_front_api
    schedule_interval="@daily" if is_prod() else None,
    tags=["front", "api", "dbt"],
    default_args=default_args,
    max_active_runs=1,
    concurrency=1,
    description="Fetch Front data and create data models",
    catchup=False,
)

create_schema = SnowflakeOperator(
    task_id="create_schema",
    dag=dag,
    sql="ddl/create_schema.sql",
    snowflake_conn_id="snowflake_load_conn",
    params=create_schema_params,
)


transform = DbtCoreOperator(
    dag=dag,
    task_id="dbt_build",
    dbt_command="dbt --use-experimental-parser build -s tag:api_front",
    on_failure_callback=dbt_post_execution_callback,
    on_success_callback=dbt_post_execution_callback,
)

for endpoint in ["messages", "events"]:
    groups = []
    with TaskGroup(group_id=endpoint, dag=dag) as tg:
        extract = FrontApiOperator(
            task_id="fetch",
            dag=dag,
            report_type=endpoint,
            columns_list=columns_dict[endpoint],
            data_interval_start=default_args["params"]["date_from"],
            data_interval_end=default_args["params"]["date_to"],
            wait_time_seconds=default_args["params"]["wait_time_seconds"],
            max_api_retry=default_args["params"]["max_api_retry"],
        )

        load = SnowflakeOperator(
            task_id="stage",
            snowflake_conn_id="snowflake_load_conn",
            sql=f"""{{{{ task_instance.xcom_pull(task_ids='{endpoint}.fetch') }}}}""",
            dag=dag,
        )

        create_schema >> extract >> load >> transform
        groups.append(tg)

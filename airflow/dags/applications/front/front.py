from datetime import datetime, timedelta
from airflow import DAG
import pendulum
# from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from airflow.operators.bash import BashOperator

from deel_custom_packages.operators.front import FrontApiOperator
from deel_custom_packages.operators.custom_snowflake_op import CustomSnowflakeOperator
from deel_custom_packages.utils.slack_utils import slack_alert, send_dbt_failure_alert
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from airflow.utils.task_group import TaskGroup


default_args = {
    "depends_on_past": False,
    "start_date": datetime(2021, 9, 21),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
    "params": {
        "date_from": pendulum.today(tz="UTC").subtract(days=1).strftime("%Y-%m-%d"),
        "date_to": pendulum.today(tz="UTC").strftime("%Y-%m-%d"),
        "wait_time_seconds": 30,
        "max_api_retry": 5,
    },
    "max_active_tasks": 1,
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
dag = DAG(
    dag_id="read_front_api",
    schedule_interval="@daily",
    tags=["front", "api", "dbt"],
    default_args=default_args,
    max_active_runs=1,
    max_active_tasks=1,
    description="Fetch Front data and create data models",
    catchup=False,
)

# create_schema = SnowflakeOperator(
#     task_id="create_schema",
#     dag=dag,
#     sql="ddl/create_schema.sql",
#     snowflake_conn_id="snowflake_load_conn",
# )

transform = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:api_front {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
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

        # load = SnowflakeOperator(
        #     task_id="stage",
        #     snowflake_conn_id="snowflake_load_conn",
        #     sql=f"""{{{{ task_instance.xcom_pull(task_ids='{endpoint}.fetch') }}}}""",
        #     dag=dag,
        # )

        load = CustomSnowflakeOperator(
            task_id="stage",
            script_type="xcom",
            sql=f"{endpoint}.fetch",
            dag=dag,
        )

        # create_schema >>
        extract >> load >> transform
        groups.append(tg)

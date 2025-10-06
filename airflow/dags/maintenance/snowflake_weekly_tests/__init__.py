import datetime
from airflow import DAG
from airflow.models import Variable
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.operators.sql_test import SQLTestOperator
from deel_custom_packages.utils.slack_utils import slack


DBS = Variable.get("snowflake_dev_dbs")
default_args = {
    "owner": get_owner("data_platform"),
    "on_failure_callback": slack.send_dag_failure_alert,
    "start_date": datetime.datetime(2022, 7, 17),
}

dag = DAG(
    dag_id=get_current_folder_name(),  # snowflake_weekly_tests
    default_args=default_args,
    schedule_interval="0 0 * * 1",
    tags=["test", "snowflake", "db"],
    description="Run Weekly Tests",
    catchup=False,
)


SQLTestOperator(
    dag=dag,
    task_id="journal_entries_tests",
    test_folders="journal_entries",
    message_type="csv",
    msg_header="As of {date}, there are *{row_count}* missing *{filename}* entries.",
    slack_channel="C03DV8WU0KB",
)

import datetime
from airflow import DAG
from dag_owners.owners import get_owner
from deel_custom_packages.operators.bash import CustomBashOperator
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime.datetime(2021, 9, 9),
    "on_failure_callback": slack.send_dag_failure_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # adhoc_dbt_models
    schedule_interval=None,
    tags=["manual", "adhoc"],
    default_args=default_args,
    description="Adhoc tag dbt models, manual executions only",
    catchup=False,
)

tags = "adhoc"

dbt_build = CustomBashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser "
    f"--no-write-json build -s tag:{tags} {DBT_CONFIG}",
)

dbt_build

import datetime
from airflow import DAG
from airflow.models import Variable
from airflow.operators.python import PythonOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from looker_api.looker_users.looker_api_users_utils import (
    execute_all_users_pipeline,
    run_user_attributes_update,
)


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime.datetime(2023, 9, 13),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": datetime.timedelta(minutes=5),
}


dag = DAG(
    dag_id=get_current_folder_name(),  # looker_users
    schedule_interval="30 3 * * *",
    tags=["raw", "looker", "api", "users"],
    default_args=default_args,
    description="Extract and load Looker user data from Looker API",
    max_active_runs=1,
    catchup=False,
)

looker_users_etl = PythonOperator(
    dag=dag,
    task_id="get_all_looker_users",
    python_callable=execute_all_users_pipeline,
    op_kwargs={
        "db": "DEV_RAW" if Variable.get("is_prod", "false") == "false" else "RAW"
    },
)

update_user_attributes = PythonOperator(
    dag=dag,
    task_id="update_user_attributes",
    python_callable=run_user_attributes_update,
)

looker_users_etl >> update_user_attributes

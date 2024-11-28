import datetime

from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.empty import EmptyOperator
from airflow.models.variable import Variable

from dag_owners.owners import get_owner

from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack

from maintenance.airflow.airflow_dag_info.utils import AirflowDagInfoUtils

"""
This DAG is collects relevant data for all airflow dags, such as schedule, has dbt commands, fivetran syncs etc.
The data is stored on snowflake in raw.data_observability.airflow_dags
"""

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime.datetime(2023, 8, 1),
    "email": ["leonardo.henriques@deel.com"],
    "email_on_failure": False,
    "on_failure_callback": slack.send_dag_failure_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # airflow_dags_info
    schedule_interval="0 4 * * *",
    tags=["maintenance", "data observability"],
    default_args=default_args,
    description="Collects data relevant to DAGs and makes it available on snowflake",
    catchup=False,
)

start = EmptyOperator(
    dag=dag,
    task_id="start"
)

end = EmptyOperator(
    dag=dag,
    task_id="end"
)

dag_info = PythonOperator(
    dag=dag,
    task_id="ingest_dags_info",
    python_callable=AirflowDagInfoUtils.store_airflow_dags_info,
    op_kwargs={
        "target_database": "DEV_RAW" if str(Variable.get("is_prod")).lower() == "false" else "RAW",
        "target_schema": "data_observability",
        "target_table": "airflow_dags"
    }
)

dag_info.set_upstream(start)
dag_info.set_downstream(end)

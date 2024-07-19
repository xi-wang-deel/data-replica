import logging
import datetime
from airflow import DAG
from airflow.operators.python import PythonOperator
from deel_custom_packages.operators.fivetran_connectors import FivetranApiOperator
from deel_custom_packages.utils.snowflake_utils import snowflake_connection
from deel_custom_packages.utils.slack_utils import slack


def insert_snowflake(**context):
    copy_into_dict = context["ti"].xcom_pull(task_ids="get_data_and_stage")
    for key, sql in copy_into_dict.items():
        with snowflake_connection() as conn:
            cursor = conn.cursor()
            for command in sql.split(";"):
                if "copy into" in command or "truncate table" in command:
                    logging.info(command)
                    command = command.replace(".api.", ".data_observability.")
                cursor.execute(command)


default_args = {
    "owner": "Leonardo Henriques",
    "depends_on_past": False,
    "start_date": datetime.datetime(2023, 8, 14),
    "email": ["leonardo.henriques@deel.com"],
    "email_on_failure": False,
    "on_failure_callback": slack.send_dag_failure_alert,
}

dag = DAG(
    dag_id="fivetran_connectors_info",
    schedule_interval="0 4 * * *",
    tags=["maintenance", "data observability"],
    default_args=default_args,
    description="Collects fivetran connectors, schemas, tables and columns",
    catchup=False,
)

get_data_and_stage = FivetranApiOperator(
    dag=dag, task_id="get_data_and_stage", group_id="tobacco_pharynx"
)

insert_into_snowflake = PythonOperator(
    task_id="insert_snowflake",
    dag=dag,
    python_callable=insert_snowflake,
    provide_context=True,
)

get_data_and_stage >> insert_into_snowflake

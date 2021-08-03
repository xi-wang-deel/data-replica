from airflow import DAG
from airflow.operators.bash import BashOperator
import datetime

default_args = {
    'start_date': datetime.datetime(2021,1,1)
}

dag = DAG(
    'dbt_config',
    default_args=default_args,
    description='An Airflow DAG to invoke simple dbt commands',
    # schedule_interval=timedelta(days=1),
)

# mkdir_dbt = BashOperator(
#     task_id='Make_dbt_dir',
#     bash_command='mkdir -p /usr/local/airflow/dags/dbt',
#     dag=dag
# )

dbt_init = BashOperator(
    task_id='dbt_init',
    bash_command='cd /usr/local/airflow/dags/dbt && dbt init dbt_pipeline --adapter snowflake',
    dag=dag
)
dbt_init
# mkdir_dbt >> dbt_init

import datetime
from airflow import DAG
from airflow.models import Variable
from airflow.utils.task_group import TaskGroup
from airflow.exceptions import AirflowException
from airflow.operators.bash import BashOperator
from airflow.operators.python import PythonOperator
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor

from utils import exe_cmd
from dbt_utils import DBT_CONFIG
from snowflake_utils import (
    check_snapshot_duplicates,
    snowflake_connection
)
from slack_utils import (
    slack_alert,
    slack_miss_sla
)


default_args = {
    'depends_on_past': False,
    'wait_for_downstream': False,
    'max_active_runs': 1,
    'start_date': datetime.datetime(2021, 8, 11),
    'on_failure_callback': slack_alert,
    'retries': 2,
    'retry_delay': datetime.timedelta(minutes=1),
    'sla': datetime.timedelta(minutes=45),
}

def build_dbt_models():
    dbt_models = Variable.get('dbt_hourly_tags').split(',')
    dbt_models = 'tag:' + ' tag:'.join(dbt_models)
    command=f'dbt --use-experimental-parser --no-write-json build -s {dbt_models} {DBT_CONFIG}'

    returncode, output = exe_cmd(command)
    if returncode == 0:
        return output

    # Check for dups and delete them
    delete_query = check_snapshot_duplicates()
    if delete_query is None:
        raise AirflowException(output)

    con = snowflake_connection('dbt')
    con.cursor().execute(delete_query)
    con.close()

    return build_dbt_models()


dag = DAG(
    dag_id='deel_database',
    schedule_interval='@hourly',
    tags=['raw', 'fivetran', 'deel_platform'],
    default_args=default_args,
    description='Extract and load from deel databases',
    sla_miss_callback=slack_miss_sla,
    catchup=False,
)

deel_dbs_group = TaskGroup(group_id='deel_dbs', dag=dag)

deel_trigger = FivetranOperator(
    task_id='deel_trigger',
    fivetran_conn_id='fivetran_conn',
    connector_id='palm_continually',
    task_group=deel_dbs_group,
    dag=dag
)

deel_sensor = FivetranSensor(
    task_id='deel_sensor',
    fivetran_conn_id='fivetran_conn',
    connector_id='palm_continually',
    poke_interval=5,
    task_group=deel_dbs_group,
    dag=dag,
    timeout=60*60,
)

load_check = BashOperator(
    dag=dag,
    task_id='fivetran_load_check',
    bash_command=f'dbt --use-experimental-parser --no-write-json test -m fivetran_load {DBT_CONFIG}'
)

dbt_build = PythonOperator(
    dag=dag,
    task_id='dbt_build',
    python_callable=build_dbt_models
)

deel_trigger >> deel_sensor >> load_check >> dbt_build

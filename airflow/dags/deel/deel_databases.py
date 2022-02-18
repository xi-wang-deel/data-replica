import datetime
from airflow import DAG
from airflow.utils.task_group import TaskGroup
from airflow.operators.bash import BashOperator
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor

from dbt_utils import(
    DbtTaskGenerator,
    DBT_CONFIG
)
from slack_utils import(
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

dag = DAG(
    dag_id='elt_deel_databases',
    schedule_interval='@hourly',
    tags=['raw', 'fivetran', 'deel_platform'],
    default_args=default_args,
    description='Extract and load from deel databases',
    sla_miss_callback=slack_miss_sla,
    catchup=False,
)

deel_dbs_group = TaskGroup(group_id='deel_dbs', dag=dag)

stage_deel = FivetranOperator(
    task_id='stage_deel',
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

deel_snapshots = DbtTaskGenerator(
    dag=dag,
    tag='snapshot'
)

load_check = BashOperator(
    dag=dag,
    task_id='fivetran_load_check',
    bash_command=f'dbt --use-experimental-parser --no-write-json test -m fivetran_public {DBT_CONFIG}'
)

stage_deel >> deel_sensor >> load_check
deel_snapshots.map_tasks(upstream=load_check) 
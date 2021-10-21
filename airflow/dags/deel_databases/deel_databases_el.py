import datetime
from airflow import DAG
from airflow.utils.task_group import TaskGroup
from airflow.operators.dummy_operator import DummyOperator
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor

from dbt_utils import DbtTaskGenerator
from slack_utils import slack_alert


default_args = {
    'owner':'Piotr',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 8, 11),
    'on_failure_callback': slack_alert,
}

dag = DAG(
    dag_id='elt_deel_databases',
    schedule_interval='0 */1 * * *',
    tags=['raw', 'fivetran', 'deel_platform'],
    default_args=default_args,
    description='Extract and load from deel databases',
    catchup=False,
)

deel_dbs_group = TaskGroup(group_id='deel_dbs', dag=dag)
stitch_db_group = TaskGroup(group_id='stitch_db', dag=dag)

stage_rds = FivetranOperator(
    task_id='stage_rds',
    fivetran_conn_id='fivetran_conn',
    connector_id='enjoying_staff',
    task_group=deel_dbs_group,
    dag=dag
)

rds_sensor = FivetranSensor(
    task_id='rds_sensor',
    fivetran_conn_id='fivetran_conn',
    connector_id='enjoying_staff',
    poke_interval=5,
    task_group=deel_dbs_group,
    dag=dag
)

stage_stitch = FivetranOperator(
    task_id='stage_stitch',
    fivetran_conn_id='fivetran_conn',
    connector_id='watery_unfailing',
    task_group=stitch_db_group,
    dag=dag
)

stitch_sensor = FivetranSensor(
    task_id='stitch_sensor',
    fivetran_conn_id='fivetran_conn',
    connector_id='watery_unfailing',
    poke_interval=5,
    task_group=stitch_db_group,
    dag=dag
)

stitch_rds_tasks = DbtTaskGenerator(
    dag=dag,
    tag='stitch_rds'
)

deel_snapshots = DbtTaskGenerator(
    dag=dag,
    tag='snapshot'
)

stage_stitch >> stitch_sensor
stage_rds >> rds_sensor

stitch_rds_tasks.map_tasks(upstream=stitch_sensor)
deel_snapshots.map_tasks(upstream = rds_sensor) 

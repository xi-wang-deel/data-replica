import datetime
from airflow import DAG
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor
from dbt_utils import DbtTaskGenerator
from slack_utils import slack_alert


default_args = {
    'owner':'Piotr',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 8, 11),
    "email": ["piotr@letsdeel.com"],
    "email_on_failure": False,
    'on_failure_callback': slack_alert,
}

# TODO should every single EL / ELT pipeline start with elt?
dag = DAG(
    dag_id="elt_deel_databases",
    schedule_interval="0 */1 * * *",
    tags=["raw", "deel_platform"],
    default_args=default_args,
    description='Extract and load from deel databases',
    catchup=False,
)

stage_rds = FivetranOperator(
    task_id='stage_rds',
    fivetran_conn_id='fivetran_conn',
    connector_id='enjoying_staff',
    dag=dag
)

rds_sensor = FivetranSensor(
    task_id='rds_sensor',
    fivetran_conn_id='fivetran_conn',
    connector_id='enjoying_staff',
    poke_interval=5,
    dag=dag
)

postgres_rds_tasks = DbtTaskGenerator(
    dag=dag,
    tag='postgres_rds'
)

stitch_rds_tasks = DbtTaskGenerator(
    dag=dag,
    tag='stitch_rds'
)

stage_rds >> rds_sensor
postgres_rds_tasks.map_tasks(upstream=rds_sensor)
stitch_rds_tasks.map_tasks(upstream=rds_sensor)

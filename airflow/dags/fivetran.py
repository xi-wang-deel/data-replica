import airflow
from airflow import DAG
from airflow.models import Variable
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

fivetrane_id = 'fir_use'

default_args = {
    "owner": "Airflow",
    "start_date": airflow.utils.dates.days_ago(1)
}

dag = DAG(
    dag_id='example_fivetran',
    default_args=default_args
)

fivetran_sync_start = FivetranOperator(
    task_id='fivetran-task',
    fivetran_conn_id='fivetran_conn',
    connector_id=fivetrane_id,
    dag=dag
)

fivetran_sync_wait = FivetranSensor(
    task_id='fivetran-sensor',
    fivetran_conn_id='fivetran_conn',
    connector_id=fivetrane_id,
    poke_interval=5,
    dag=dag
)

snowflake_count = SnowflakeOperator(
    task_id='snowflake_op_sql_list', 
    dag=dag, 
    snowflake_conn_id='snowflake_conn', 
    sql="select count(*) from RAW.GOOGLE_SHEETS.FIVETRAN_GOOGL_TEST"
)

snowflake_count >> fivetran_sync_start >> fivetran_sync_wait >> snowflake_count
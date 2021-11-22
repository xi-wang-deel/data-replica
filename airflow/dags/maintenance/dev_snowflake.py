import datetime
from airflow import DAG
from airflow.models import Variable
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from airflow.sensors.external_task import ExternalTaskSensor

from slack_utils import slack_alert

DBS = Variable.get('snowflake_dev_dbs')

base_sql="""
    -- Init
    create or replace database dev_{db} clone {db};
    grant usage on database dev_{db} to developer;

    -- Schemas
    grant ownership on all schemas in database dev_{db} to role developer revoke current grants;
    grant ownership on future schemas in database dev_{db} to role developer revoke current grants;

    -- Tables
    grant ownership on all tables in database dev_{db} to role developer revoke current grants;
    grant ownership on future tables in database dev_{db} to role developer revoke current grants;

    -- Views
    grant ownership on all views in database dev_{db} to role developer revoke current grants;
    grant ownership on future views in database dev_{db} to role developer revoke current grants;
    
    -- Functions
    grant ownership on all functions in database dev_{db} to role developer revoke current grants;
    grant ownership on future functions in database dev_{db} to role developer revoke current grants;

    -- Privileges
    grant all privileges on database dev_{db} to role developer;

    -- Looker
    grant usage on database dev_{db} to role reporter;

    grant usage on all schemas in database dev_{db} to role reporter;
    grant select on all tables in database dev_{db} to role reporter;
    grant select on all views in database dev_{db} to role reporter;

    grant usage on future schemas in database dev_{db} to role reporter;
    grant select on future tables in database dev_{db} to role reporter;
    grant select on future views in database dev_{db} to role reporter;
"""


default_args = {
    'owner': 'Leo',
    'on_failure_callback': slack_alert,
    'start_date': datetime.datetime(2021,8,16)
}

dag = DAG(
    dag_id='refresh_dev_dbs',
    default_args=default_args,
    schedule_interval='@daily',
    tags= ['maintenance', 'snowflake', 'db'],
    description='Recreate develompent databases in Snowflake',
    catchup=False,
)

wait_db_cleanup = ExternalTaskSensor(
    dag=dag,
    task_id='wait_db_cleanup',
    external_dag_id='clean_snowflake',
    timeout=60*50,
)

for db in DBS.split(','):
    wait_db_cleanup >> SnowflakeOperator(
        task_id='refresh_dev_' + db, 
        dag=dag, 
        snowflake_conn_id='snowflake_conn', 
        sql=base_sql.format(db=db)
    )
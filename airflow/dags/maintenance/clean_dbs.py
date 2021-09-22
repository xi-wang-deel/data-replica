import datetime
import json
import snowflake.connector
from airflow import DAG
from airflow.models import Variable
from airflow.hooks.base import BaseHook
from airflow.operators.python import PythonOperator
from airflow.sensors.external_task import ExternalTaskSensor

from dbt_utils import get_manifest
from slack_utils import slack_alert


snowflake_config = BaseHook.get_connection("snowflake_conn")
extra = json.loads(snowflake_config.get_extra())

con = snowflake.connector.connect(
    user=snowflake_config.login,
    password=snowflake_config.password,
    account=extra['account'] + '.' + extra['region'],
    warehouse='transforming',
    role='transformer',
)
cur = con.cursor()


def dbt_models() -> set:
    """Returns a set of the current dbt models in prod"""
    data = get_manifest()
    wanted = set(['model', 'seed'])
    return set([node.split('.')[-1].lower() for node in data['nodes'].keys() if node.split(".")[0] in wanted])


def snowflake_objs() -> list:
    """Returns a list of the current Snowflake objects in prod"""
    sql = """
        select 
            table_name, table_type, table_catalog, table_schema
        from 
            {db}.information_schema.tables
        where
            table_owner = 'TRANSFORMER'
            and table_schema like 'DBT%'
    """
    all_objs = list()
    for db in Variable.get('snowflake_dev_dbs').split(','):
        cur.execute(sql.format(db=db))
        objs = cur.fetchall()
        all_objs += objs
    
    return all_objs


def main() -> str:
    """Returns a sql command to drop obsolete objects"""
    models = dbt_models()
    objs = snowflake_objs()

    old_models = [obj for obj in objs if obj[0].lower() not in models]
    if not old_models:
        return 'No obsolete objects!'
    
    msg = 'Dropped:\n'
    for model in old_models:
        msg += f'{model[1]} {model[2]}.{model[3]}.{model[0]}\n'

        cur.execute('DROP {obj} {db}.{schema}.{tbl};'.format(
            tbl = model[0],
            obj = model[1].replace('BASE',''),
            db  = model[2],
            schema = model[3],
        ))

    con.close()
    return msg
        

default_args = {
    'owner': 'Leo',
    'on_failure_callback': slack_alert,
    'start_date': datetime.datetime(2021,9,22)
}

dag = DAG(
    dag_id='clean_snowflake',
    default_args=default_args,
    schedule_interval='@daily',
    tags= ['maintenance', 'snowflake'],
    description='Drop old Snowflake objects',
    catchup=False,
)

drop_obsolete_objects = PythonOperator(
    task_id='drop_obsolete_objects', 
    dag=dag, 
    python_callable=main
)

wait_dbt_docs = ExternalTaskSensor(
    dag=dag,
    task_id='wait_dbt_docs',
    external_dag_id='refresh_dbt_docs',
)

wait_dbt_docs >> drop_obsolete_objects
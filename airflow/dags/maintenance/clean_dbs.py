import re
import datetime
from airflow import DAG
from airflow.models import Variable
from airflow.operators.python import PythonOperator
from airflow.sensors.external_task import ExternalTaskSensor

from dbt_utils import get_manifest
from slack_utils import slack_alert
from utils import (
    make_request, 
    snowflake_connection, 
    read_aws_secret
)


tran_con = snowflake_connection(role='transformer', warehouse='transforming')
clone_con = snowflake_connection(role='cloner', warehouse='dev')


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
    cur = clone_con.cursor()
    all_objs = list()
    for db in Variable.get('snowflake_dev_dbs').split(','):
        cur.execute(sql.format(db=db))
        objs = cur.fetchall()
        all_objs += objs
    
    return all_objs


def pr_dbs():
    """Yields the current pull-request-dbs"""
    sql = """
        select
            database_name
        from
            util_db.information_schema.databases
        where
            database_owner = 'CLONER'
            and database_name like 'PR%'
    """
    cur = clone_con.cursor()
    cur.execute(sql)
    pr_dbs = cur.fetchall()
    for db in pr_dbs:
        yield db[0]


def open_pr_numbers() -> set:  
    """Returns a list containing the open pull-request numbers"""
    pr_endpoint = 'https://api.github.com/repos/letsdeel/data/pulls'
    
    # TODO: Get github_token from AWS instead
    # github_token = read_aws_secret('GITHUB_AUTH_TOKEN')
    github_token = Variable.get('github_token')
    
    headers = {
        'Authorization': 'token ' + github_token,
        'Accept': 'application/vnd.github.v3+json',
    }
    pr_response = make_request(pr_endpoint, headers=headers).json()
    pr_nums = set()
    for pr in pr_response:
        pr_nums.add(pr['number'])

    return pr_nums


def drop_obsolete_models() -> str:
    """Returns a sql command to drop obsolete objects"""
    models = dbt_models()
    objs = snowflake_objs()

    old_models = [obj for obj in objs if obj[0].lower() not in models]
    if not old_models:
        return 'No obsolete objects!'
    
    cur = tran_con.cursor()
    msg = 'Dropped:\n'
    for model in old_models:
        msg += f'{model[1]} {model[2]}.{model[3]}.{model[0]}\n'

        cur.execute('drop {obj} {db}.{schema}.{tbl};'.format(
            tbl = model[0],
            obj = model[1].replace('BASE',''),
            db  = model[2],
            schema = model[3],
        ))

    return msg


def drop_obsolete_pr_dbs() -> str:
    """Drop PR-dbs if they do not have an open PR"""
    open_prs = open_pr_numbers()
    cur = clone_con.cursor()

    dropped = list()
    for db in pr_dbs():
        if not re.match(r'PR[0-9]+_', db): continue
            
        db_pr = db.split('_')[0]
        if int(db_pr.replace('PR','')) not in open_prs:
            cur.execute(f'drop database {db};')
            dropped.append(db)

    return 'Dropped dbs:\n' + '\n'.join(dropped)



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

drop_obsolete_tables = PythonOperator(
    task_id='drop_obsolete_objects', 
    dag=dag, 
    python_callable=drop_obsolete_models
)

drop_obsolete_databases = PythonOperator(
    task_id='drop_obsolete_databases', 
    dag=dag, 
    python_callable=drop_obsolete_pr_dbs
)

wait_dbt_docs = ExternalTaskSensor(
    dag=dag,
    task_id='wait_dbt_docs',
    external_dag_id='refresh_dbt_docs',
    timeout=60*50,
)

wait_dbt_docs >> [drop_obsolete_tables, drop_obsolete_databases]

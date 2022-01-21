import os
import csv
import logging
from datetime import datetime, timedelta
from airflow import DAG
from airflow.models import Variable
from airflow import AirflowException
from airflow.utils.task_group import TaskGroup
from airflow.operators.python_operator import PythonOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor

from slack_utils import slack_alert
from dbt_utils import DbtTaskGenerator
from utils import (
    make_request,
    snowflake_connection
)
from aws_utils import (
    S3Interface,
    aws_secret,
)

"""
To rerun a given ticket pass the following config:
{'ticket_id': ticket_number} or set var zendesk_api_rerun_ticket_id

The config variable overrides the env variable.
"""

default_args = {
    'depends_on_past': False,
    'start_date': datetime(2021, 9, 21),
    'on_failure_callback': slack_alert,
    'retries': 1,
    'retry_delay': timedelta(minutes=1.5),
}

MAIN_TABLE_NAME = 'zd_ticket_audit'
STAGING_DIR = '/tmp/zendesk_task_audits/'
ZENDES_USER = aws_secret('DATA_EMAIL')
ZENDES_PSWD = aws_secret('ZENDESK_PASSWORD')

con = snowflake_connection()


def main(ticket_id: str):
    s3 = S3Interface()

    # Rerun ticket ID
    if ticket_id != 'None': 
        assert ticket_id.isnumeric()
    else: ticket_id = None


    # Clean staging folder
    if os.path.exists(STAGING_DIR):
        [os.remove(os.path.join(STAGING_DIR, filename))
            for filename in os.listdir(STAGING_DIR)]

    audit_tables = get_audits(ticket_id)
    csv_files = set(write_csv(name, data) for name, data in audit_tables.items())

    # Save and load into Snowflake
    copy_sql = 'use schema api;'
    for file_path in csv_files:
        s3.archive(file_path, 'zendesk')
        s3.stage(file_path)
        
        file_name = os.path.basename(file_path)
        table_name = file_name.replace('.csv', '')
        headers = get_csv_headers(file_path)

        copy_sql += f"""
            truncate table raw.api.{table_name};

            copy into raw.api.{table_name}({headers})
            from @s3_stage/{file_name}
            file_format = (format_name = csv_format skip_header = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"');
        """  

    Variable.set('zendesk_ticket_copy', copy_sql)
    con.close()
    return


def get_csv_headers(file_path):
    with open(file_path, 'r') as f:
        headers = f.readline()

    return headers.rstrip('\n').upper()


def get_last_audit_date():
    # Query Snowflake to get the max audit date to use as a stopping point
    target_db = os.getenv("SNOWFLAKE_TRANSFORMATION_DB")
    qry = f"""select to_varchar(ifnull(max(created_at), '2010-01-01'),'yyyy-mm-dd hh:mm:ss') 
               from {target_db}.dbt_zendesk.{MAIN_TABLE_NAME};"""
    max_date = con.cursor().execute(qry).fetchone()[0]

    logging.info(f'Using max audit date as: {max_date}')
    return datetime.strptime(max_date, '%Y-%m-%d %H:%M:%S')


def get_audits(rerun_id: str):
    
    if not rerun_id:
        rerun_id = Variable.get('zendesk_api_rerun_ticket_id', None)

    if not rerun_id:
        endpoint_url = 'https://letsdeel.zendesk.com/api/v2/ticket_audits'
        stop_date = get_last_audit_date()
    else:
        logging.info(f'Rerunning Ticket ID: {rerun_id}')
        Variable.set('zendesk_api_rerun_ticket_id', '')
        endpoint_url = f'https://letsdeel.zendesk.com/api/v2/tickets/{rerun_id}/audits'
        stop_date = datetime.now() # This will only work if there is no more than one page to process

    audit_date = datetime.now()
    holder = record_holder() 
    cnt = 1
    while endpoint_url and audit_date >= stop_date:   

        audits = make_request(endpoint_url, auth=(ZENDES_USER, ZENDES_PSWD)).json()
        endpoint_url = audits.get('before_url')
        after_url = audits.get('after_url')    

        logging.info(f'Looking at page {cnt} from the Zendek API. {endpoint_url}')  

        for audit in audits['audits']:
      
            has_history = False
            audit_date = datetime.strptime(audit['created_at'], '%Y-%m-%dT%H:%M:%SZ')
            id_fields = {
                'audit_id': audit['id'],
                'ticket_id': audit['ticket_id'],
            }

            for event in audit['events']:

                event_values = event.get('value')
                if not event_values or type(event_values) != dict or not event_values.get('history'):
                    continue
                
                if not has_history: has_history = True

                extra = {
                    **id_fields,
                    'event_id': event['id'],
                    'event_type': event.get('type'),
                    'visitor_id': event_values.get('visitor_id'),
                    'chat_id': event_values.get('chat_id'),
                    'tags': str(event_values.get('tags')),
                }
                [holder('event_history', {**extra, **e}) for e in event_values['history']]

            # Create other files if the audit has "history"
            if not has_history:
                continue

            audit_keys = ['audit_id', 'ticket_id', 'created_at', 'author_id', 'channel']
            audit_vals = [audit['id'], audit['ticket_id'], audit['created_at'], audit['author_id'], audit['via']['channel']]
            audit_tables = holder('', dict(zip(audit_keys, audit_vals)))

        cnt +=1
    return audit_tables


def record_holder():
    records = dict()

    def add_record(key_name:str, data: dict) -> dict:
        records.setdefault(key_name, {'headers': set(), 'rows': []})['headers'].update(data.keys())
        records[key_name]['rows'].append(data)

        return records
    return add_record


def write_csv(filename: str, data: dict) -> os.path:

    file_name = f'{MAIN_TABLE_NAME}_{filename}.csv'.replace('_.', '.')
    file_path = os.path.join(STAGING_DIR, file_name)

    if not os.path.exists(STAGING_DIR):
        os.mkdir(STAGING_DIR) 

    with open(file_path, 'w') as f:
        writer = csv.DictWriter(f, fieldnames=data['headers'], quotechar='"', quoting=csv.QUOTE_NONNUMERIC)
        writer.writeheader()
        try:
            writer.writerows(data['rows'])
        except Exception as e:
            api_headers = data['headers']
            raise AirflowException(f'Failed writing file "{file_name}".\nIncoming API header: {api_headers}\nError: {e}')

    return file_path



dag = DAG(
    dag_id='zendesk_refresh',
    schedule_interval='*/10 * * * *',
    tags=['zendesk', 'fivetran', 'api', 'dbt'],
    default_args=default_args,
    description='Generate, test and store zendesk support tickets',
    catchup=False,
)

fivetran_group = TaskGroup(group_id='fivetran', dag=dag)
api_group = TaskGroup(group_id='api', dag=dag)

stage_zendesk = FivetranOperator(
    task_id='stage_zendesk',
    fivetran_conn_id='fivetran_conn',
    connector_id='peach_dispatched',
    task_group=fivetran_group,
    dag=dag
)

zendesk_sensor = FivetranSensor(
    task_id='zendesk_sensor',
    fivetran_conn_id='fivetran_conn',
    connector_id='peach_dispatched',
    poke_interval=5,
    task_group=fivetran_group,
    dag=dag
)

fetch_api = PythonOperator(
    task_id='fetch_from_api',
    python_callable=main,
    task_group=api_group,
    op_kwargs={'ticket_id': '{{ dag_run.conf.get("ticket_id") }}'},
    dag=dag
)

stage_api = SnowflakeOperator(
    task_id='stage_api', 
    snowflake_conn_id='snowflake_load_conn', 
    sql=Variable.get("zendesk_ticket_copy"),
    task_group=api_group,
    dag=dag
)

zendesk_tasks = DbtTaskGenerator(
    dag=dag,
    tag=['zendesk_support', 'zendesk_api']
)

stage_zendesk >> zendesk_sensor
fetch_api >> stage_api
zendesk_tasks.map_tasks(
    upstream={
        'zendesk_support': zendesk_sensor, 
        'zendesk_api': stage_api
    }
)
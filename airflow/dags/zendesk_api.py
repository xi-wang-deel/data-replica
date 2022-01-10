import os
import csv
import logging
from datetime import datetime
from airflow import DAG
from airflow.models import Variable
from airflow.operators.python_operator import PythonOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from slack_utils import slack_alert
from dbt_utils import DbtTaskGenerator
from utils import (
    S3_Interface,
    aws_secret,
    make_request,
    snowflake_connection
)


MAIN_TABLE_NAME = 'zd_ticket_audit'
STAGING_DIR = '/tmp/zendesk_task_audits/'
ENDPINT_URL = 'https://letsdeel.zendesk.com/api/v2/ticket_audits'
ZENDES_USER = aws_secret('DATA_EMAIL')
ZENDES_PSWD = aws_secret('ZENDESK_PASSWORD')


def main():

    s3 = S3_Interface()

    # Clean staging folder
    if os.path.exists(STAGING_DIR):
        [os.remove(os.path.join(STAGING_DIR, filename))
            for filename in os.listdir(STAGING_DIR)]

    for audit_tables in generate_audits():
        csv_files = set(write_csv(name, data) for name, data in audit_tables.items())
    
    [s3.stage(STAGING_DIR, os.path.basename(file)) for file in csv_files]

    # Load into Snowflake
    copy_sql = 'use schema api;'
    for file_path in csv_files:
        file_name = os.path.basename(file_path)
        table_name = file_name.replace('.csv', '')
        headers = get_csv_headers(file_path)

        copy_sql += f"""
            truncate table raw.api.zd_{table_name};

            copy into raw.api.zd_{table_name}({headers})
            from @s3_stage/{file_name}
            file_format = (format_name = csv_format skip_header = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"');
        """

        s3.archive(os.path.realpath(file_path), file_name, 'zendesk')

    Variable.set("zendesk_ticket_copy", copy_sql)

    return


def get_csv_headers(file_path):
    with open(file_path, 'r') as f:
        headers = f.readline()
    return headers


def get_last_audit_date():
    # Query Snowflake to get the max audit date to use as a stopping point
    con = snowflake_connection()
    qry = f"select to_varchar(ifnull(max(created_at), '2010-01-01'),'yyyy-mm-dd hh:mm:ss') from transformation.dbt_zendesk.{MAIN_TABLE_NAME};"
    max_date = con.cursor().execute(qry).fetchone()[0]
    con.close()

    logging.info(f'Using max audit date as: {max_date}')
    return datetime.strptime(max_date, '%Y-%m-%d %H:%M:%S.%f')


def generate_audits():
    global ENDPINT_URL

    stop_date = get_last_audit_date()
    audit_date = datetime.now()

    loops = int(Variable.get("zendesk_test_loops", "3"))
    cnt = 0
    while ENDPINT_URL and cnt < loops: # and audit_date >= stop_date:
        cnt +=1
        logging.info(f'Looking at page: {cnt} from the Zendek API')
         
        audits = make_request(ENDPINT_URL, auth=(ZENDES_USER, ZENDES_PSWD)).json()

        ENDPINT_URL = audits.get('before_url')
        after_url = audits.get('after_url')      

        holder = record_holder() 
        for audit in audits['audits']:
      
            has_history = False
            audit_date = audit['created_at']    
            id_fields = {
                'audit_id': audit['id'],
                'ticket_id': audit['ticket_id'],
            }

            for event in audit['events']:

                event_values = event.get('value')
                if not event_values or 'history' not in event_values:
                    continue
                    
                extra = {
                    **id_fields,
                    'event_id': event['id'],
                    'event_type': event.get('type'),
                    'visitor_id': event_values.get('visitor_id'),
                    'chat_id': event_values.get('chat_id'),
                    'tags': str(event_values.get('tags')),
                }


                events_history = [{**extra, **e} for e in event_values['history']]
                for event in events_history:
                    holder('event_history', event)

                    if not has_history: has_history = True


            # Create other files if the audit has "history"
            if not has_history:
                continue

            if 'metadata' in audit and audit['metadata'].get('system'): # or audit['metadata']['custom']:
                metadata = {**id_fields, **audit['metadata']['system']}
                holder('metadata', metadata)

            audit_keys = ['audit_id', 'ticket_id', 'created_at', 'author_id', 'channel']
            audit_vals = [audit['id'], audit['ticket_id'], audit['created_at'], audit['author_id'], audit['via']['channel']]
            audit_tables = holder('', dict(zip(audit_keys, audit_vals)))

    yield audit_tables


def record_holder():
    records = dict()

    def add_record_holder(key_name:str, data: dict) -> dict:
        records.setdefault(key_name, {'headers': set(), 'rows': []})['headers'].update(data.keys())
        records[key_name]['rows'].append(data)

        return records
    return add_record_holder


def write_csv(filename: str, data: dict) -> os.path:

    file_name = f'{MAIN_TABLE_NAME}_{filename}.csv'.replace('_.', '.')
    file_path = os.path.join(STAGING_DIR, file_name)

    if not os.path.exists(STAGING_DIR):
        os.mkdir(STAGING_DIR) 

    if os.path.exists(file_path): method = 'a+'
    else: method = 'w'

    with open(file_path, method) as f:
        writer = csv.DictWriter(f, fieldnames=data['headers'], quotechar='"', quoting=csv.QUOTE_MINIMAL)
        if method == 'w': writer.writeheader()
        writer.writerows(data['rows'])

    return file_path
    

default_args = {
    'owner':'Leo',
    'depends_on_past': False,
    'start_date': datetime(2021, 10, 4),
    'on_failure_callback': slack_alert 
}

dag = DAG(
    dag_id='zendesk_api_test',
    schedule_interval=None,
    tags=['api', 'zendesk'],
    default_args=default_args,
    description='Fetch and load ticket audit data from the Zendesk API',
    catchup=False,
)

fetch = PythonOperator(
    task_id='fetch_from_api',
    python_callable=main,
    provide_context=True,
    dag=dag
)

stage = SnowflakeOperator(
    task_id='stage_api', 
    dag=dag, 
    snowflake_conn_id='snowflake_load_conn', 
    sql=Variable.get("zendesk_ticket_copy")
)

dbt = DbtTaskGenerator(
    dag=dag,
    tag='zendesk_api'
)

dbt.map_tasks(upstream=[fetch >> stage])
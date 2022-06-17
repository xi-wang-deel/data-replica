import logging
import os
import csv
import ftplib
import paramiko
from typing import Any, Dict
from datetime import datetime, timedelta

from airflow import DAG, AirflowException
from airflow.exceptions import AirflowSkipException
from airflow.sensors.external_task import ExternalTaskSensor
from airflow.operators.python import BranchPythonOperator, PythonOperator
from airflow.utils.email import send_email

from slack_utils import slack_alert
from aws_utils import (
    S3Interface,
    aws_secret
)
from snowflake_utils import snowflake_connection

# TODO: Move dict to an airflow variable
# Note: Frequency can be 'daily', one integer, or a list of not more than 2 integers (last day of the month == -1)

providers = [
    # {
    #     'name': 'Unisure',
    #     'method':'FTP',
    #     'filename_date': True,
    #     'filepath': '/incoming',
    #     'frequency': 'daily',
    #     'send_empty': True,
    # },
    # {
    #     'name': 'Sterling',
    #     'method':'SFTP',
    #     'filename_date': False,
    #     'filepath': '/incoming',
    #     'frequency': 'daily',
    #     'send_empty': True,
    # },
    # {
    #     'name': 'Ben',
    #     'method':'SFTP',
    #     'filename_date': True,
    #     'filepath': '',
    #     'frequency': 'daily',
    #     'send_empty': True,
    # },
    {
        'name': 'Interesse Metlife',
        'method': 'email',
        'filename_date': True,
        'to': ['leonardo.chacin@deel.com', 'anthony@deel.com'],
        # 'to': ['vcervantes@interesse.com.mx', 'benefitreports@deel.com'],
        'frequency': 'daily',
        'send_empty': True,
    },
    {
        'name': 'Philcare',
        'method': 'email',
        'filename_date': True,
        'to': ['leonardo.chacin@deel.com', 'anthony@deel.com'],
        # 'to': ['rachel.collens@deel.com', 'anthony@deel.com'],
        'frequency': 'daily',
        'send_empty': False,
    },
    {
        'name': 'Plum',
        'method': 'email',
        'filename_date': True,
        'to': ['leonardo.chacin@deel.com', 'anthony@deel.com'],
        # 'to': ['monica.treat@deel.com', 'anthony@deel.com'],
        'frequency': 'daily',
        'send_empty': True,
    },
    {
        'name': 'Soderberg Partners',
        'method': 'email',
        'filename_date': True,
        'to': ['leonardo.chacin@deel.com', 'anthony@deel.com'],
        # 'to': ['sia.mahajan@deel.com', 'Per.Lindstrom@soderbergpartners.se', 'titti.backlund@soderbergpartners.se'],
        'frequency': [25, -1],
        'send_empty': True,
    },
    {
        'name': 'Securitas Axa',
        'method': 'email',
        'filename_date': True,
        'to': ['leonardo.chacin@deel.com', 'anthony@deel.com'],
        # 'to': ['jdiaz@sekuritas.com.co',
        #     'bgarcia@sekuritas.com.co',
        #     'sia.mahajan@letsdeel.com',
        #     'tom.inoue@letsdeel.com',
        #     'khushee@letsdeel.com',
        #     'sindy.clavijo@deel.com',
        #     'javier.villalobos@deel.com',
        #     'charlyn.avila@deel.com',
        #     'luis.ramirez@deel.com',
        #     'mariana.escobar@letsdeel.com'],
        'frequency': 'daily',
        'send_empty': True,
    },
]

# Check if catch up is needed

default_args = {
    'start_date': datetime(2022,6,1),
    'on_failure_callback': slack_alert,
}

with DAG(
    dag_id='send_health_care_files',
    schedule_interval='30 3 * * *',
    tags=['files_out'],
    default_args=default_args,
    description='Create and send files to health care providers',
    catchup=False,
) as dag:

    def date_lookup() -> int:
        """Returs today's day. If it is the last day of the month it will return -1"""
        today = datetime.utcnow()
        tomorrow = today + timedelta(days=1)
        today = today.day if tomorrow.day != 1 else -1
        return [provider.get('name').replace(' ', '_') for provider in providers 
            if provider.get('frequency') == 'daily' or today in provider.get('frequency')]


    def get_last_sent_date(frequency: Any) -> str:
        today = datetime.utcnow()
        if type(frequency) == int or (type(frequency) == list and len(frequency) == 1):
            return f"'{today}'::date - interval '1 month'"
        
        qry = ''
        if type(frequency) == list:
            tomorrow = today + timedelta(days=1)
            today_day = today.day if tomorrow.day != 1 else -1
            last_sent = [d for d in frequency if d != today_day][0]

            if today_day == -1 or (today_day > last_sent and last_sent != -1):
                # Last sent was in the current month
                qry =  f"date_from_parts({today.year}, {today.month}, {last_sent})"
            elif last_sent == -1:
                # Last sent was the last day of the prev month
                qry =  f"last_day(current_date - interval '1 month')"
            else:
                # Last sent was in the prev month and not on the last day
                year = today.year if today.month != 1 else today.year -1
                month = today.month -1 if today.month != 1 else 12
                qry =  f"date_from_parts({year}, {month}, {last_sent})"
        if qry == '':
            raise AirflowException(f'Got an invalid frequency: {frequency}')
        return qry


    def create_file(provider: Dict[str, Any], csv_file_name: str, content: str) -> str:
        provider_name: str = provider.get('name')
        dir_path = os.path.dirname(os.path.realpath(__file__))
        sql_file_path = os.path.join(dir_path, 'sql', provider_name.lower().replace(' ', '_') + '.sql')

        if content == 'full':
            delta_filter = "and dbt_valid_to is null"
        if content == 'delta':
            if provider.get('frequency') == 'daily':
                delta_filter = "and dbt_valid_from::date = current_date and dbt_valid_to is null"
            else:
                delta_filter = "and dbt_valid_from::date > {} and dbt_valid_to is null".format(get_last_sent_date(provider.get('frequenncy')))

        db = os.getenv('SNOWFLAKE_ANALYTICS_DB')
        with snowflake_connection(database=db) as con, open(sql_file_path, 'r') as f:
            cur, sql = con.cursor(), f.read()
            sql = sql.replace(';', '') + delta_filter
            cur.execute(f'use database {db};')

            logging.info(sql)
            cur.execute(sql)
            header = [str(col[0]).title() for col in cur.description]
            rows = [[str(val) for val in row] for row in cur.fetchall()]

        if content == 'delta':
            csv_file_name = csv_file_name.replace('.csv', '_changes.csv')

        if not provider.get('send_empty') and len(rows) == 0:
            logging.warning(f'There are no records for the {content} file {csv_file_name}. Skipping')
            return
            
        file_path = os.path.join('/tmp/', csv_file_name)
        with open(file_path, 'w') as f:
            writer = csv.writer(f, quoting=csv.QUOTE_MINIMAL)
            writer.writerow(header)
            writer.writerows(rows)

        return file_path

    
    def send_files(**provider) -> None:
        provider_name = provider['name']

        filename = provider_name + '_deel_members_' + datetime.utcnow().strftime('%Y%m%d')  + '.csv'
        filename_to_load = filename if provider.get('filename_date') else f'{provider_name}_deel_members.csv'

        file_paths = [create_file(provider, filename_to_load, 'full')]
        if provider.get('method') == 'email':
            file_paths.append(create_file(provider, filename_to_load, 'delta'))

        file_paths = [f for f in file_paths if f is not None]
        if not file_paths:
            raise AirflowSkipException('There are no files to send')

        if provider.get('method') in ('FTP', 'SFTP'):
            path = provider.get('filepath')
            host = aws_secret(f'{provider_name}_HOST'.upper())
            username = aws_secret(f'{provider_name}_USERNAME'.upper())
            password = aws_secret(f'{provider_name}_PASSWORD'.upper())

            if provider.get('method') == 'SFTP':
                logging.info(f'SFTP file: {file_paths[0]}')
                sftp_file(file_paths[0], filename_to_load[len(provider_name)+1:], host, username, password, path)
            else:
                logging.info(f'FTP file: {file_paths[0]}')
                ftp_file(file_paths[0], filename_to_load[len(provider_name)+1:], host, username, password, path)

        elif provider.get('method') == 'email':
            logging.info('Emailing files: {}'.format(' - '.join(file_paths)))
            send_email(
                to=provider.get('to'),
                subject='Deel - {} | Member files'.format(provider.get('name')),
                html_content='',
                files=file_paths,
            )

        s3 = S3Interface()
        [s3.archive(path, 'ftp_files') for path in file_paths]
        return


    def ftp_file(target_file:str, filename:str, host:str, username:str, password:str, path:str='/incoming') -> None:
        """Upload to folder in FTP."""
        with ftplib.FTP_TLS(host, username, password) as session, open(target_file, 'rb') as file:
            session.storlines(f'STOR {path}/{filename}', file)
        return


    def sftp_file(target_file:str, filename:str, host:str, username:str, password:str, path:str='/incoming') -> None:
        """Upload to folder in SFTP."""
        transport = paramiko.Transport((host, 22))
        transport.connect(None, username, password)
        try:
            with paramiko.SFTPClient.from_transport(transport) as sftp:
                sftp.put(target_file, f'{path}/{filename}')
        finally:
            transport.close()
        return 


    dbt_sensor = ExternalTaskSensor(
        task_id='dbt_sensor',
        external_dag_id='midnight',
        external_task_id='dbt_daily_group.model.heap_events_monitor_test',
        execution_delta=timedelta(minutes=30),
        timeout=60 * 60,
    )

    master = BranchPythonOperator(
        task_id='date_lookup',
        python_callable=date_lookup
    )

    dbt_sensor >> master
    for provider in providers:
        master >> PythonOperator(
            task_id=provider.get('name').replace(' ', '_'),
            python_callable=send_files,
            op_kwargs=provider
        )
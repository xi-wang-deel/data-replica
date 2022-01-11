import datetime
import ftplib
import paramiko
import looker_sdk

from airflow import DAG
from airflow.models import Variable
from airflow.operators.python import PythonOperator
from airflow.providers.amazon.aws.hooks.s3 import S3Hook
from airflow.sensors.external_task import ExternalTaskSensor

from slack_utils import slack_alert
from utils import (
    S3_Interface,
    aws_secret
)

providers = {
    'Unisure': {
            'type':'FTP',
            'looker_id': 19,
            },
    'Sterling': {
            'type':'SFTP',
            'looker_id': 31,
            },
}

def load_provider_ftp(**kwargs) -> str:
    """Wrapper function to store Looker csv and (S)FTP for provider."""
    s3 = S3_Interface()

    provider = kwargs['provider']
    if provider not in providers:
        return f'Provider "{provider}" is not covered'

    filename = provider + '_deel_members_' + datetime.datetime.utcnow().strftime('%Y%m%d')  + '.csv'
    target_file = '/tmp/' + filename
    looker_id = providers[provider]['looker_id']

    create_looker_csv(looker_id, target_file)
    # s3.archive(target_file, 'ftp_files') # TODO: replace this line for the one below and delete the load_to_s3 function
    load_to_s3(target_file, filename)

    # Need to add these to doppler
    host = aws_secret(f'{provider}_host'.upper())
    username = aws_secret(f'{provider}_username'.upper())
    password = aws_secret(f'{provider}_password'.upper())

    if providers[provider]['type'] == 'FTP':
        ftp_file(target_file, filename[len(provider)+1:], host, username, password)
    
    elif providers[provider]['type'] == 'SFTP':
         sftp_file(target_file, filename[len(provider)+1:], host, username, password)

    return f'Loaded file to {provider}'


def create_looker_csv(look_id:str, target_file:str) -> None:
    """Env variables or looker.ini, then run look."""
    sdk = looker_sdk.init31()
    look = sdk.run_look(look_id=look_id, limit=-1, apply_formatting=True, apply_vis=True, result_format = "csv")
    with open(target_file, 'w') as file:
        file.write(look)
    return


def load_to_s3(target_file:str, filename:str) -> None:
    """Save file to S3."""
    bucket_name = Variable.get('s3_bucket')
    key_folder = Variable.get('s3_ftp_folder')
    s3 = S3Hook(aws_conn_id='s3_conn')

    date_folder = datetime.datetime.utcnow().strftime('%Y%m%d')
    filename = filename.replace('.csv', '_') + datetime.datetime.utcnow().strftime('%Y-%m-%d_%H-%M-%S') + '.csv'

    s3.load_file(
        filename=target_file, 
        key=f'{key_folder}/{date_folder}/{filename}',
        bucket_name=bucket_name, 
        replace=True
    )

    return


def ftp_file(target_file:str, filename:str, host:str, username:str, password:str, path:str='incoming') -> None:
    """Upload to folder in FTP."""
    with ftplib.FTP_TLS(host, username, password) as session, open(target_file, 'rb') as file:
        session.storlines(f'STOR /{path}/{filename}', file)
    return


def sftp_file(target_file:str, filename:str, host:str, username:str, password:str, path:str='incoming') -> None:
    """Upload to folder in SFTP."""
    # Connect
    transport = paramiko.Transport((host, 22))
    transport.connect(None, username, password)
    sftp = paramiko.SFTPClient.from_transport(transport)
    # Upload
    sftp.put(target_file, f'/{path}/{filename}')
    # Close
    sftp.close()
    transport.close()
    return 


default_args = {
    'owner':'Anthony',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 11, 3),
    'email': ['anthony@letsdeel.com'],
    'email_on_failure': False,
    'on_failure_callback': slack_alert,
}

dag = DAG(
    dag_id='eor_ftp',
    schedule_interval='30 03 * * *',  # 03:30 UTC, 11:30pm Canada time
    tags=['ftp', 'operations', 'eor'],
    default_args=default_args,
    description='Send EOR looks via FTP',
    catchup=False,
)

eor_healthcare_unisure = PythonOperator(
    task_id='ftp_unisure', 
    dag=dag,
    python_callable=load_provider_ftp,
    op_kwargs={'provider': 'Unisure'}
)

eor_healthcare_sterling = PythonOperator(
    task_id='sftp_sterling', 
    dag=dag,
    python_callable=load_provider_ftp,
    op_kwargs={'provider': 'Sterling'}
)
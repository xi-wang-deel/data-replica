import os
import json
import requests
import logging
import snowflake.connector
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.backends import default_backend
from requests.adapters import HTTPAdapter
from urllib3.util import Retry

from airflow.models import Variable
from airflow import AirflowException
from airflow.hooks.base import BaseHook
from airflow.providers.amazon.aws.hooks.s3 import S3Hook
from airflow.providers.amazon.aws.hooks.base_aws import AwsBaseHook


logging.basicConfig(level=logging.INFO, format='%(asctime)s %(name)s %(levelname)s: %(message)s')
log = logging.getLogger(__name__)

snowflake_config = BaseHook.get_connection("snowflake_conn")
extra = json.loads(snowflake_config.get_extra())


def make_request(url: str, headers: dict=None, **kwargs) -> requests.models.Response:
    """Helper function for HTTP requests"""
    session = requests.Session()
    retry = Retry(
        total=3,
        status_forcelist=[429, 500, 502, 503, 504],
        method_whitelist=["HEAD", "GET", "OPTIONS"]
    )
    
    adapter = HTTPAdapter(max_retries=retry)

    if headers: session.headers.update(headers)
    session.mount('http://', adapter)
    session.mount('https://', adapter)

    session.auth = kwargs.get('auth')

    try:
        response = session.get(url, timeout=60)
    except Exception as e:
        raise AirflowException(f'Requests failed.. {e}')

    return response


def aws_secret(secret_id: str) -> str:
    """Returns a secrent string from AWS"""
    if Variable.get('is_prod') != 'true':
        return Variable.get(secret_id, default_var='missing')

    secret_name = 'data/prod/doppler'
    hook = AwsBaseHook(client_type='secretsmanager')
    client = hook.get_client_type('secretsmanager', region_name=extra['region'])
    secret_response = client.get_secret_value(SecretId=secret_name)
    
    if 'SecretString' not in secret_response:
        raise AirflowException(f'Oops.. SecretString not found!\nResponse: {secret_response}')

    secrets = json.loads(secret_response['SecretString'])
    return secrets[secret_id]


def snowflake_connection(user: str=None) -> snowflake.connector.connection.SnowflakeConnection:
    """Returns a Snowflake connector"""
    config = {
        'user': snowflake_config.login,
        'password': snowflake_config.password,
        'account': extra['account'] + '.' + extra['region'],
    }

    if user == 'dbt' and Variable.get('is_prod') == 'true':
        with open(aws_secret('SNOWFLAKE_DBT_USER_PRIVATE_KEY_PATH'), "rb") as key:
            p_key= serialization.load_pem_private_key(
                key.read(),
                password=aws_secret('SNOWFLAKE_DBT_USER_PRIVATE_KEY_PASSPHRASE').encode(),
                backend=default_backend()
            )

        pkb = p_key.private_bytes(
            encoding=serialization.Encoding.DER,
            format=serialization.PrivateFormat.PKCS8,
            encryption_algorithm=serialization.NoEncryption())
       
        config = {
            'user': aws_secret('SNOWFLAKE_DBT_USER'),
            'account': aws_secret('SNOWFLAKE_ACCOUNT'),
            'private_key': pkb,
        }

    return snowflake.connector.connect(**config)


class S3_Interface(S3Hook):
    bucket_name = Variable.get('s3_bucket')

    def __init__(self):
        super().__init__(aws_conn_id='s3_conn')

    def read(self, folder_name, file_name):
        """
        Get a file from s3
        """
        key_folder = Variable.get(folder_name, folder_name)

        return self.read_key(
            key=key_folder + '/' + file_name, 
            bucket_name=self.bucket_name
        )

    def stage(self, local_path, file_name, replace=True):
        """
        Write file into the s3 stging folder
        """
        self.load_file(
            filename=local_path + file_name, 
            key='staging/' + file_name, 
            bucket_name=self.bucket_name, 
            replace=replace
        )
        return

    def archive(self, local_path, file_name, s3_folder, replace=True):
        """
        Write file into the s3 archive folder
        """
        s3_folder = Variable.get(s3_folder, s3_folder)

        self.load_file(
            filename=local_path + file_name, 
            key=f'archive/{s3_folder}/{file_name}', 
            bucket_name=self.bucket_name, 
            replace=replace
        )
        return


# Delete these two functions below and replace by class above
def read_s3(folder_name: str, file_name: str) -> str:
    """
    Get a file from s3
    """
    bucket_name = Variable.get('s3_bucket')
    key_folder = Variable.get(folder_name)
    s3 = S3Hook(aws_conn_id='s3_conn')

    return s3.read_key(
        key=key_folder + '/' + file_name, 
        bucket_name=bucket_name
    ) 

def s3_stage(file_path: str, file_name: str) -> str:
    """
    Write file into the s3 stging folder
    """
    log.info(f'Staging file {file_name} in S3')

    s3 = S3Hook(aws_conn_id='s3_conn')
    s3.load_file(
        filename=file_path + file_name, 
        key='staging/' + file_name, 
        bucket_name=Variable.get('s3_bucket'), 
        replace=True
    )
    return 'staging/' + file_name


def s3_stage(file_path: str, file_name: str) -> str:
    """
    Write file into the s3 stging folder
    """
    log.info(f'Staging file {file_name} in S3')

    s3 = S3Hook(aws_conn_id='s3_conn')
    s3.load_file(
        filename=file_path + file_name, 
        key='staging/' + file_name, 
        bucket_name=Variable.get('s3_bucket'), 
        replace=True
    )
    return 'staging/' + file_name


# Looker SDK
os.environ['LOOKERSDK_BASE_URL'] = aws_secret('LOOKER_BASE_URL')
os.environ['LOOKERSDK_CLIENT_ID'] = aws_secret('AIRFLOW_LOOKER_CLIENT_ID')
os.environ['LOOKERSDK_CLIENT_SECRET'] = aws_secret('AIRFLOW_LOOKER_CLIENT_SECRET')
os.environ['LOOKERSDK_VERIFY_SSL'] = aws_secret('LOOKER_VERIFY_SSL')
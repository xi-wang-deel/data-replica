import os
import json
import requests
import datetime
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
snowflake_extra = json.loads(snowflake_config.get_extra())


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
    client = hook.get_client_type('secretsmanager', region_name=snowflake_extra['region'])
    secret_response = client.get_secret_value(SecretId=secret_name)
    
    if 'SecretString' not in secret_response:
        raise AirflowException(f'Oops.. SecretString not found!\nResponse: {secret_response}')

    secrets = json.loads(secret_response['SecretString'])
    return secrets[secret_id]


def snowflake_connection(user: str=None) -> snowflake.connector.connection.SnowflakeConnection:
    """Returns a Snowflake connector"""
    if Variable.get('is_prod', 'false') != 'true':
        key_path = snowflake_extra['private_key']
        passphrase = snowflake_extra['passphrase']
        pk = get_private_key(key_path, passphrase)

        config = {
            'user': snowflake_config.login,
            'account': snowflake_extra['account'] + '.' + snowflake_extra['region'],
            'private_key': pk,
        }

    elif user == 'dbt':
        pk_path = aws_secret('SNOWFLAKE_DBT_USER_PRIVATE_KEY_PATH')
        passphrase = aws_secret('SNOWFLAKE_DBT_USER_PRIVATE_KEY_PASSPHRASE')
        pk = get_private_key(pk_path, passphrase)
    
        config = {
            'user': aws_secret('SNOWFLAKE_DBT_USER'),
            'account': aws_secret('SNOWFLAKE_ACCOUNT'),
            'private_key': pk,
        }

    else:
        config = {
            'user': snowflake_config.login,
            'password': snowflake_config.password,
            'account': snowflake_extra['account'] + '.' + snowflake_extra['region'],
        }

    return snowflake.connector.connect(**config)


def get_private_key(key_path:str, passphrase:str) -> bytes:
    """Get the Snowflake Private Key"""
    with open(key_path, "rb") as key:
        p_key= serialization.load_pem_private_key(
            key.read(),
            password=passphrase.encode(),
            backend=default_backend()
        )

    pk = p_key.private_bytes(
        encoding=serialization.Encoding.DER,
        format=serialization.PrivateFormat.PKCS8,
        encryption_algorithm=serialization.NoEncryption()
    )
    return pk


class S3_Interface(S3Hook):
    bucket_name = Variable.get('s3_bucket')

    def __init__(self):
        super().__init__(aws_conn_id='s3_conn')

    def read(self, folder_name, file_name) -> str:
        """
        Get a file from s3
        """
        key_folder = Variable.get(folder_name, folder_name)

        return self.read_key(
            key=key_folder + '/' + file_name, 
            bucket_name=self.bucket_name
        )

    def write(self, file_path, key_folder, replace=True, s3_file_name=None) -> None:
        """
        Write file into a s3 folder
        """
        if not s3_file_name:
            s3_file_name = os.path.basename(file_path)

        key = key_folder + '/' + s3_file_name
        log.info(f'Writing file "{s3_file_name}" to S3/{key}')

        self.load_file(
            filename=file_path, 
            key=key, 
            bucket_name=self.bucket_name, 
            replace=replace
        )
        return

    def stage(self, file_path, replace=True):
        """
        Write file into the s3 stging folder
        """
        return self.write(file_path, 'staging', replace)

    def archive(self, file_path, s3_folder, file_type='csv', replace=True):
        """
        Write file into the s3 archive folder
        """
        folder_date = datetime.datetime.utcnow().strftime('%Y%m%d')
        file_date = datetime.datetime.utcnow().strftime('%Y-%m-%d_%H-%M-%S')
        archive_file_name = os.path.basename(file_path) \
                .replace(f'.{file_type}', f'_{file_date}.{file_type}')

        return self.write(file_path, f'archives/{s3_folder}/{folder_date}', replace, archive_file_name)


# Looker SDK
os.environ['LOOKERSDK_BASE_URL'] = aws_secret('LOOKER_BASE_URL')
os.environ['LOOKERSDK_CLIENT_ID'] = aws_secret('AIRFLOW_LOOKER_CLIENT_ID')
os.environ['LOOKERSDK_CLIENT_SECRET'] = aws_secret('AIRFLOW_LOOKER_CLIENT_SECRET')
os.environ['LOOKERSDK_VERIFY_SSL'] = aws_secret('LOOKER_VERIFY_SSL')
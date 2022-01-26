import os
import csv
import json
import requests
import logging
import snowflake.connector
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.backends import default_backend
from requests.adapters import HTTPAdapter
from urllib3.util import Retry

from airflow.models import Variable
from airflow.hooks.base import BaseHook

from aws_utils import aws_secret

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
        raise f'Requests failed.. {e}'

    return response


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
    with open(key_path, 'rb') as key:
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


def write_dict_csv(filename: str, data: dict) -> str:
    """
    Writes data from a dic into a csv file and saves it into the /tmp dir
    
    :filename: Name of the file -> my_file.csv
    :data: dict containing the list of unique headers and a list of dicts containing data ->
        {
            'headers': ['a', 'b', 'c'],
            'rows': [
                {'a': 'some val', 'b': 'another val'}, .., {'b': 'some b val', 'c': 'some c val'}
            ]
        }
    """

    file_path = os.path.join('/tmp', filename)

    with open(file_path, 'w') as f:
        writer = csv.DictWriter(f, fieldnames=data['headers'], quotechar='"', quoting=csv.QUOTE_NONNUMERIC)
        writer.writeheader()
        try:
            writer.writerows(data['rows'])
        except Exception as e:
            api_headers = data['headers']
            raise OSError(f'Failed writing file "{filename}".\nIncoming API header: {api_headers}\nError: {e}')

    return file_path
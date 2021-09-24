import json
import requests
import logging
import snowflake.connector
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.backends import default_backend
from airflow.models import Variable
from airflow.hooks.base import BaseHook
from airflow.providers.amazon.aws.hooks.base_aws import AwsBaseHook
from requests.adapters import HTTPAdapter
from urllib3.util import Retry


logging.basicConfig(level=logging.INFO, format='%(asctime)s %(name)s %(levelname)s:%(message)s')
log = logging.getLogger(__name__)


def make_request(url: str, headers: dict=None) -> requests.models.Response:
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

    try:
        response = session.get(url, timeout=5)
    except Exception as e:
        log.error('Requests failed.. ', e.__class__.__name__)
        raise

    return response


def read_aws_secret(secret_id: str):
    """Returns a secrent string from AWS under data/prod/doppler"""
    secret_id_name = 'data/prod/doppler/' + secret_id
    hook = AwsBaseHook(client_type='secretsmanager')
    client = hook.get_client_type('secretsmanager')
    response = client.get_secret_value(SecretId=secret_id_name)

    return response["SecretString"]


def snowflake_connection(role: str, warehouse: str) -> snowflake.connector.connection.SnowflakeConnection:
    snowflake_config = BaseHook.get_connection("snowflake_conn")
    extra = json.loads(snowflake_config.get_extra())

    return snowflake.connector.connect(
        user=snowflake_config.login,
        password=snowflake_config.password,
        account=extra['account'] + '.' + extra['region'],
        role=role,
        warehouse=warehouse,
    )
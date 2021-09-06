import json
from airflow.models import Variable
from airflow.operators.bash import BashOperator
from airflow.providers.amazon.aws.hooks.s3 import S3Hook


DBT_HOME = Variable.get('dbt_home')
DBT_CONFIG = f'--profiles-dir {DBT_HOME} --project-dir {DBT_HOME}'


def get_manifest():
    """
    Get manifest json from s3
    """
    s3 = S3Hook(aws_conn_id='s3_conn')

    manifest_file = s3.read_key(
        key='dbt_docs/manifest.json', 
        bucket_name=Variable.get('s3_bucket')
    )
    return json.loads(manifest_file)
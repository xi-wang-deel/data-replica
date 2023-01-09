import logging
import os
import json
from datetime import datetime,timedelta

from airflow.models import Variable
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from aws_utils import (
    S3Interface,
    prep_copy_file
)
from airflow_utils import (
    write_dict_csv
)
from snowflake_utils import (
    get_table_column_names,
    add_column
)
from slack_utils import slack_alert


def main():
    file_limit = int(Variable.get('DATADOG_FILES_READ_LIMIT', '100'))
    s3_prefix = Variable.get('DATADOG_FILES_S3_PREFIX', 'staging/datadog')
    s3 = S3Interface('deel-data')


    s3_keys_list = s3.get_keys_list(
        prefix=s3_prefix, max_items=file_limit)
    if s3_prefix in s3_keys_list:
        s3_keys_list.remove(s3_prefix)
    if s3_prefix + '/' in s3_keys_list:
        s3_keys_list.remove(s3_prefix + '/')
        
    logging.info('S3 Keys')
    logging.info(s3_keys_list)
    final_dict_list = []
    column_list = set()
    for key in s3_keys_list:
        if len(key.rsplit('/', 1)) > 1:
            folder = key.rsplit('/', 1)[0]
            filename = key.rsplit('/', 1)[1]
            fx = s3.read(folder, filename)
            temp_result, column_list = get_json(fx,column_list)
            final_dict_list.extend(temp_result)

    column_list = list(column_list)
    logging.info('Column List : ')
    logging.info(column_list)
    data = {
        'headers': column_list,
        'rows': final_dict_list
    }

    existing_columns = get_table_column_names(
        os.getenv('SNOWFLAKE_RAW_DB'), 'api', 'RAW_DATADOG_LOGS')

    if existing_columns:
        missing_cols = [col for col in column_list if col.upper()
                        not in existing_columns]
        for col in missing_cols:
            add_column(os.getenv('SNOWFLAKE_RAW_DB'),
                       'api', 'RAW_DATADOG_LOGS', col)

    csv_files = [write_dict_csv(
        f'RAW_DATADOG_LOGS.csv', data)]

    # Save and load into Snowflake

    sql_command = prep_copy_file(
        s3, csv_files, 'datadog_logs', do_truncate=False)
    s3.remove_files(keys=s3_keys_list)

    return sql_command


def get_json(data_str: str, column_list: set):

    final_list = []
    for x in data_str.split('\n'):
        if x:
            fx = json.loads(x)
            final_list.append(fx)
            for key in fx.keys():
                column_list.add(key)

    return final_list, column_list


default_args = {
    'owner': 'Bilal',
    'depends_on_past': True,
    'start_date': datetime(2023, 1, 4),
    'on_failure_callback': slack_alert
}

dag = DAG(
    dag_id='read_datadog_logs',
    schedule_interval='0 */4 * * *',
    tags=['api', 'datadog', 's3'],
    default_args=default_args,
    description='Load datadog logs from s3 location',
    catchup=False,
)

extract = PythonOperator(
    task_id='read_logs',
    dag=dag,
    execution_timeout=timedelta(minutes=90),
    python_callable=main
)

load = SnowflakeOperator(
    task_id='stage_data',
    snowflake_conn_id='snowflake_load_conn',
    execution_timeout=timedelta(minutes=30),
    sql="{{ task_instance.xcom_pull(task_ids='read_logs') }}",
    dag=dag
)

extract >> load

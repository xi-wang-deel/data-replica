import os
import sys
import boto3
import logging

from utils import get_pr_files
from snowflake_utils import (
    snowflake_connection,
    clone_db_for_pull_request
)
from secrets import (
    SCRIPT_PATH,
    AWS_ACCESS_KEY_ID,
    AWS_SECRET_ACCESS_KEY,
    AWS_REGION,
    AWS_BUCKET,
    AWS_BUCKET_KEY_PATH,
    GIT_BUILD_EVENT,
    PR_NUMBER,
    PROD_DBS
)

def main(folder_names: str):

    files = get_pr_files(['dbt'])
    if not files:
        logging.info('No dbt files to run!')
        return

    sql_files = [file['filename'] for file in files['dbt']
                if file['status'] != 'removed' 
                    and file['filename'].split('/')[1] in folder_names
                    and file['filename'][-4:] == '.sql']

    if not sql_files:
        logging.info('No SQL files to run!')
        return

    clone_db_for_pull_request()

    s3 = boto3.resource(
        service_name='s3',
        region_name=AWS_REGION,
        aws_access_key_id=AWS_ACCESS_KEY_ID,
        aws_secret_access_key=AWS_SECRET_ACCESS_KEY
    )

    return [process_file(f, s3) for f in sql_files]
    

def process_file(file_path: str, s3):

    logging.info(f'Processing file {file_path}')

    folder_name = file_path.split('/')[1]

    if folder_name == 'sql':
        
        filename = os.path.basename(file_path)
        try:
            meta = s3.Bucket(AWS_BUCKET).Object(f'{AWS_BUCKET_KEY_PATH}/{filename}').get()
            raise ValueError(f'One or more file names were already used. Please check {filename}')
        except:
            logging.info(f'Found new file {filename}')


    try:
        conn = snowflake_connection()

        full_file_path = os.path.join(os.path.dirname(SCRIPT_PATH), file_path)
        run_sql(conn, full_file_path)
    
        if GIT_BUILD_EVENT == 'push' and folder_name == 'sql':
            filename = os.path.basename(file_path)
            s3.Bucket(AWS_BUCKET).upload_file(Filename=full_file_path, Key=f'{AWS_BUCKET_KEY_PATH}/{filename}')

            logging.info(f'Saved file {filename} in s3')

    except Exception as e:
        raise e
    finally:
        if conn is not None: conn.close()

    return


def run_sql(conn, file_path):
    cur = conn.cursor()
    with open(file_path, 'r', encoding='utf-8') as f:
        sql = f.read()

    # Set QA db
    if GIT_BUILD_EVENT == 'pull_request':
        for db in PROD_DBS:
            if f'_{db}' in sql.lower():
                raise ValueError('Please only refer to production databases in your query. Do not use dev_DBs')

            sql = sql.lower().replace(db.lower(), f'PR{PR_NUMBER}_{db}')

    [cur.execute(qry) for qry in sql.strip().split(';') if qry]

    logging.info('Finish executing {}'.format(os.path.basename(file_path)))
    return


if __name__ == '__main__':
    if len(sys.argv) > 1:
        folder_names = sys.argv[1].split('-')
        main(folder_names)
    else:
        logging.warning('Please pass a folder name')
import os
import sys
import boto3
import logging

from utils import get_pr_files
from snowflake_utils import snowflake_connection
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

    return [check_folder(files['dbt'], f) for f in folder_names]
    

def check_folder(dbt_files, folder_name):

    logging.info(f'Checking files in folder dbt/{folder_name}')

    sql_files = [file['filename'] for file in dbt_files
                    if file['status'] != 'removed' 
                        and file['filename'].split('/')[1] == folder_name
                        and file['filename'][-4:] == '.sql']

    if not sql_files:
        logging.info('No SQL files!')
        return

    if folder_name == 'sql_tests':
        new_files = sql_files
    else:
        s3 = boto3.resource(
            service_name='s3',
            region_name=AWS_REGION,
            aws_access_key_id=AWS_ACCESS_KEY_ID,
            aws_secret_access_key=AWS_SECRET_ACCESS_KEY
        )

        new_files, old_names = [], []
        
        for file_path in sql_files:
            filename = os.path.basename(file_path)

            try:
                meta = s3.Bucket(AWS_BUCKET).Object(f'{AWS_BUCKET_KEY_PATH}/{filename}').get()
                old_names.append(filename)
                logging.warning(f'The filename {filename} was alreasdy used!')
            except:
                new_files.append(file_path)
                logging.info(f'Found new file {filename}')

        if old_names:
            [logging.error(f'Filename {f} was aleady used' for f in old_names)]
            raise ValueError('One or more file names were already used. Please check')

        if not new_files:
            return

    logging.info('Found {} sql files to run'.format(len(new_files)))
    try:
        conn = snowflake_connection()
        for file_path in new_files:

            full_file_path = os.path.join(os.path.dirname(SCRIPT_PATH), file_path)
            run_sql(conn, full_file_path)
        
            if GIT_BUILD_EVENT == 'push':
                filename = os.path.basename(file_path)
                s3.Bucket(AWS_BUCKET).upload_file(Filename=full_file_path, Key=f'{AWS_BUCKET_KEY_PATH}/{filename}')

                logging.info(f'Saved file {filename} in s3')

    except Exception as e:
        raise e
    finally:
        conn.close()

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
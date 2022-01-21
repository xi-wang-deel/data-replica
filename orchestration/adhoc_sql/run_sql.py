import os
import boto3
import logging

from utils import get_pr_files
from snowflake_utils import snowflake_connection
from secrets import (
    AWS_ACCESS_KEY_ID,
    AWS_SECRET_ACCESS_KEY,
    AWS_REGION,
    AWS_BUCKET,
    AWS_BUCKET_KEY_PATH,
    GIT_BUILD_EVENT,
    PR_NUMBER,
    PROD_DBS
)

def main():
    files = get_pr_files(['dbt'])
    if not files:
        logging.info('No dbt files to run!')
        return

    sql_files = [file['filename'] for file in files['dbt']
                    if file['status'] != 'removed' 
                        and file['filename'].split('/')[1] == 'sql'
                        and file['filename'][-4:] == '.sql']

    if not sql_files:
        logging.info('No SQL files to run!')
        return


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
            run_sql(conn, file_path)
        
            if GIT_BUILD_EVENT == 'push':
                filename = os.path.basename(file_path)
                s3.Bucket(AWS_BUCKET).upload_file(Filename=filename, Key=f'{AWS_BUCKET_KEY_PATH}/{filename}')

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

    for qry in sql.split(';'):
        cur.execute(qry)

    logging.info(f'Finished executing the following:\n{sql}')
    return


if __name__ == '__main__':
    main()
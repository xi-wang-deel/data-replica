import os
import requests
import subprocess

from snowflake_utils import snowflake_connection
from dbt_utils import update_dbt_profile, set_dbt_env_variables
from utils import (
    PR_NUMBER,
    SCRIPT_PATH,
    PR_ENDPOINT,
    PROD_DBS
)


def new_dbt_models():  
    """
    Get the dbt files from the pull request 
    """
    file_response = requests.get(PR_ENDPOINT + PR_NUMBER + '/files').json() # need to add header

    dbt_files = []
    for file in file_response:
        if 'dbt/models' in file['filename'] and '.sql' in file['filename']:
            dbt_files.append(file['filename'].split('/')[-1].replace('.sql',''))

    return dbt_files


def create_dbt_command(dbt_files):
    """
    Write a file containig the dbt run and test conmmands
    """
    dbt_models = [model + '+' for model in dbt_files] # + to run downstream deps
    dbt_model_str = ' '.join(dbt_models)
    dbt_command = f"""
    #!/usr/bin/env bash
    set -e
    dbt deps; dbt run -m {dbt_model_str}; dbt test -m {dbt_model_str}
    """

    dbt_script_path = os.path.join(SCRIPT_PATH, 'dbt_commands.sh')
    with open(dbt_script_path, 'w+') as f:
        f.write(dbt_command)

    return dbt_script_path


def clone_db_for_pull_request():
    """
    Cone the production databases to use for the PR
    """
    con = snowflake_connection()
    [con.cursor().execute(f'create or replace database PR_{PR_NUMBER}_{db} clone {db};') for db in PROD_DBS]
    
    return f'PR_{PR_NUMBER}_'


def main():
    dbt_files = new_dbt_models()
    if not dbt_files:
        print('No dbt models to test. Exiting..')
        exit()
    
    dbt_script_path = create_dbt_command(dbt_files)
    db_prefix = clone_db_for_pull_request()
    update_dbt_profile(db_prefix)
    set_dbt_env_variables(db_prefix)
    
    # Execute dbt commands
    subprocess.call(['sh', dbt_script_path])
    return


if __name__ == '__main__':
    main()
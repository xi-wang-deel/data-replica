import os
import subprocess

from snowflake_utils import snowflake_connection
from dbt_utils import update_dbt_profile, set_db_env_variables, PROD_DBS
from utils import log, make_request
from secrets import GITHUB_AUTH_TOKEN, PR_NUMBER


def new_dbt_models() -> list:  
    """
    Get the dbt files from the pull request 
    """
    pr_endpoint = f'https://api.github.com/repos/letsdeel/data/pulls/{PR_NUMBER}/files'
    headers = {
        'Authorization': 'token ' + GITHUB_AUTH_TOKEN,
        'Accept': 'application/vnd.github.v3+json',
    }
    file_response = make_request(pr_endpoint, headers=headers).json()

    dbt_files = []
    for file in file_response:
        print(file)
        if 'dbt/models' in file['filename'] and '.sql' in file['filename']:
            dbt_files.append(file['filename'].split('/')[-1].replace('.sql',''))

    return dbt_files


def create_dbt_command(dbt_files: list) -> str:
    """
    Write a file containig the dbt run and test conmmands
    """
    dbt_models = [model + '+' for model in dbt_files] # + to run downstream deps
    dbt_model_str = ' '.join(dbt_models)
    dbt_command = f"""
    #!/usr/bin/env bash
    set -e
    mkdir /root/.dbt
    mv /dbt/profiles.yml /root/.dbt/profiles.yml
    cd /dbt;
    dbt deps; dbt run -m {dbt_model_str}; dbt test -m {dbt_model_str}
    """    

    dbt_script_path = os.path.join('dbt', 'dbt_commands.sh')
    with open(dbt_script_path, 'w+') as f: f.write(dbt_command)

    return dbt_script_path


def clone_db_for_pull_request() -> str:
    """
    Cone the production databases to use for the PR
    """
    prefix = f'PR{PR_NUMBER}_'
    con = snowflake_connection()
    [con.cursor().execute(f'create or replace database {prefix}{db} clone {db};') for db in PROD_DBS]
    
    return prefix



if __name__ == '__main__':
    dbt_files = new_dbt_models()
    if not dbt_files:
        log.info('No dbt models to test. Exiting..')
        exit()
        
    dbt_script_path = create_dbt_command(dbt_files)
    db_prefix = clone_db_for_pull_request()
    update_dbt_profile('/drone/src/dbt/profiles.yml', db_prefix)
    set_db_env_variables(PROD_DBS, db_prefix)
    
    # Execute dbt commands
    log.info('Running dbt models')
    subprocess.call(['cat', dbt_script_path])
    subprocess.call(['sh', dbt_script_path])
import os
import sys
import subprocess

from snowflake_utils import snowflake_connection
from dbt_utils import update_dbt_profile, set_db_env_variables
from utils import log, make_request
from secrets import GITHUB_AUTH_TOKEN, PR_NUMBER, PROD_DBS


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
        if 'dbt/models' in file['filename'] and '.sql' in file['filename']:
            dbt_files.append(file['filename'].split('/')[-1].replace('.sql',''))

    return dbt_files


def create_dbt_command(dbt_files: list) -> str:
    """
    Write a file containig the dbt run and test conmmands
    """
    # TODO: Check if there are csv files in PR. If so, run dbt seed
    dbt_models = [model + '+' for model in dbt_files] # + to run downstream deps
    dbt_model_str = ' '.join(dbt_models)
    dbt_command = f"""
    #!/usr/bin/env bash
    set -e
    mkdir /root/.dbt
    mv dbt/profiles.yml /root/.dbt/profiles.yml
    cd dbt;
    dbt deps; dbt seed; dbt run -m {dbt_model_str}; dbt test -m {dbt_model_str}
    """    

    dbt_script_path = os.path.join('dbt', 'dbt_commands.sh')
    with open(dbt_script_path, 'w+') as f: f.write(dbt_command)

    return dbt_script_path


def clone_db_for_pull_request() -> str:
    """
    Clone the production databases to use for the PR
    """
    con = snowflake_connection()
    prefix = f'PR{PR_NUMBER}_'
    base_qry = """
    -- Init
    create or replace database {prefix}{db} clone {db};
    grant usage on database {prefix}{db} to {role};

    -- Schemas
    grant ownership on all schemas in database {prefix}{db} to role {role} revoke current grants;
    grant ownership on future schemas in database {prefix}{db} to role {role} revoke current grants;

    -- Tables
    grant ownership on all tables in database {prefix}{db} to role {role} revoke current grants;
    grant ownership on future tables in database {prefix}{db} to role {role} revoke current grants;

    -- Views
    grant ownership on all views in database {prefix}{db} to role {role} revoke current grants;
    grant ownership on future views in database {prefix}{db} to role {role} revoke current grants;
    
    -- Functions
    grant ownership on all functions in database {prefix}{db} to role {role} revoke current grants;
    grant ownership on future functions in database {prefix}{db} to role {role} revoke current grants;

    -- Privileges
    grant all privileges on database {prefix}{db} to role {role};
    """

    for db in PROD_DBS:
        for query in base_qry.split('\n'):
            if '--' not in query and query != '':
                con.cursor().execute(
                    query.format(
                        prefix=prefix,
                        db=db,
                        role='cloner'
                    )
                )
    con.close()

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
    dbt_run = subprocess.Popen(
        ['sh', dbt_script_path], 
        stdout=subprocess.PIPE, 
        stderr=subprocess.PIPE
    )
    dbt_run.wait()
    (stdout, stderr) = dbt_run.communicate()
    
    if dbt_run.returncode != 0:
        sys.exit('***** Oops.. dbt failed: *****\nERROR:\n{}\nOUTPUT:\n{}'.format(
            stderr.decode("utf-8"), stdout.decode("utf-8")))
    else:
        log.info(stdout.decode("utf-8"))
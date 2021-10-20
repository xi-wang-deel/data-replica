import sys
import json
import subprocess

from snowflake_utils import snowflake_connection
from dbt_utils import update_dbt_profile, set_db_env_variables
from utils import log, make_request
from secrets import GITHUB_AUTH_TOKEN, PR_NUMBER, PROD_DBS


def new_dbt_files():  
    """Get the dbt files from the pull request"""
    wanted = ['models', 'snapshots']
    pr_endpoint = f'https://api.github.com/repos/letsdeel/data/pulls/{PR_NUMBER}/files?per_page=100'
    headers = {
        'Authorization': 'token ' + GITHUB_AUTH_TOKEN,
        'Accept': 'application/vnd.github.v3+json',
    }
    res = make_request(pr_endpoint, headers=headers)
    file_response = res.json()
    while 'next' in res.links.keys():
        res = make_request(res.links['next']['url'], headers=headers)
        file_response.extend(res.json())

    seed_file = False
    dbt_models, dbt_snapshots = [], []
    for file in file_response:
        file_parts = file['filename'].split('/')

        if file_parts[0] == 'dbt' and file_parts[1] in wanted and file_parts[-1][-4:] == '.sql':
            if file_parts[1] == 'models':
                dbt_models.append(file_parts[-1][:-4])
            if file_parts[1] == 'snapshots':
                dbt_snapshots.append(file_parts[-1][:-4])

        if file_parts[0] == 'dbt' and file_parts[1] == 'data' and seed_file is False:
            seed_file = True

    return dbt_models, dbt_snapshots, seed_file


def exe_cmd(file_name: str, cmd: str) -> None:
    """Create a .sh file and run it"""
    with open(file_name, 'w+') as f: f.write(cmd)

    cmd_run = subprocess.Popen(
        ['sh', file_name], 
        stdout=subprocess.PIPE, 
        stderr=subprocess.PIPE
    )
    cmd_run.wait()
    (stdout, stderr) = cmd_run.communicate()

    snapshots_not_found = ''
    CRED = '\033[91m'
    CEND = '\033[0m'
    for line in stdout.decode("utf-8").split('\n'):
        if 'selection criterion' in line and 'snapshot' in line:
            snapshots_not_found += line.split("'")[1] + '\n'

    if snapshots_not_found:
        sys.exit(f"""
                ***** Oops.. something failed: *****\n
                {CRED}
                Looks like snapshot names do not follow the *filename_snapshot* format:\n
                {snapshots_not_found}\n
                {CEND}
                ERROR:\n{stderr.decode("utf-8")}\n
                OUTPUT:\n{stdout.decode("utf-8")}
                """)
    elif cmd_run.returncode != 0:
        sys.exit('***** Oops.. something failed: *****\nERROR:\n{}\nOUTPUT:\n{}'.format(
            stderr.decode("utf-8"), stdout.decode("utf-8")))
    else:
        log.info(stdout.decode("utf-8"))

    return


def prep_env(db_prefix: str) -> None:
    """Prep dbt env"""
    log.info('Prepping environment')
    update_dbt_profile('/drone/src/dbt/profiles.yml', db_prefix)
    set_db_env_variables(PROD_DBS, db_prefix)

    env_cmd = """
    #!/usr/bin/env bash
    set -e
    mkdir /root/.dbt
    mv dbt/profiles.yml /root/.dbt/profiles.yml
    cd dbt; dbt deps
    """
    exe_cmd('env.sh', env_cmd)
    return


def snapshot_str(snapshots: list) -> str:
    """Create a str containing the snapshots"""
    if not snapshots:
        return

    dbt_snapshots = [snapshot + '_snapshot+' for snapshot in snapshots] # + to run downstream deps
    return ' '.join(dbt_snapshots)


def model_str(models: list) -> str:
    """
    Write a file containig the dbt run and test conmmands
    """
    if not models:
        return

    dbt_models = [model + '+' for model in models] # + to run downstream deps
    return ' '.join(dbt_models)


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


def main():
    dbt_models, dbt_snapshots, seed = new_dbt_files()
    if not dbt_models and not dbt_snapshots:
        log.info('No dbt models or snapshots to test. Exiting..')
        exit()
    
    db_prefix = clone_db_for_pull_request()
    prep_env(db_prefix)

    snapshots_str = snapshot_str(dbt_snapshots)
    models_str = model_str(dbt_models)

    dbt_cmd = """
    #!/usr/bin/env bash
    set -e
    cd dbt;
    """
    
    if seed:
        dbt_cmd += 'dbt seed;\n'

    if snapshots_str: 
        dbt_cmd += f'dbt snapshot -s {snapshots_str}; dbt test -m {snapshots_str};\n'

    if models_str:
        dbt_cmd += f'dbt run -m {models_str}; dbt test -m {models_str};\n'

    log.info('Testing dbt changes')
    exe_cmd('dbt_test', dbt_cmd)    

    return


if __name__ == '__main__':
    main()
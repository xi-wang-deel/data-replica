import json
import logging

from snowflake_utils import snowflake_connection
from dbt_utils import update_dbt_profile, set_db_env_variables
from utils import get_pr_files, exe_cmd
from secrets import PR_NUMBER, PROD_DBS

logging.basicConfig(level=logging.INFO, format='%(asctime)s %(name)s %(levelname)s: %(message)s')
log = logging.getLogger(__name__)
con = snowflake_connection()


def main():
    new_files = pr_dbt_files()
    if not new_files:
        log.info('No dbt models or snapshots to test. Exiting..')
        exit()

    dbt_models, dbt_snapshots, dbt_deleted, seed = new_files
    
    db_prefix = clone_db_for_pull_request()
    looker_permission(db_prefix)
    drop_deleted_models(dbt_deleted, db_prefix)
    prep_env(db_prefix)

    log.info('Getting models and snapshots to test')
    snapshots_str = snapshot_str(dbt_snapshots)
    models_str = model_str(dbt_models)

    dbt_cmd = """
    #!/usr/bin/env bash
    set -e
    cd dbt;
    """
    
    if seed:
        dbt_cmd += 'dbt seed --full-refresh;\n'

    if snapshots_str: 
        dbt_cmd += f'dbt --use-colors snapshot -s {snapshots_str};\n'
        dbt_cmd += f'dbt --use-colors run -s {snapshots_str};\n'
        dbt_cmd += f'dbt --use-colors test -m {snapshots_str};\n'

    if models_str:
        dbt_cmd += f'dbt --use-colors run -m {models_str};\n'
        dbt_cmd += f'dbt --use-colors test -m {models_str};\n'

    log.info('Testing dbt changes')

    exe_cmd('dbt_test', dbt_cmd)    
    return


def pr_dbt_files():  
    """Get the dbt files from the pull request"""
    wanted = ['models', 'snapshots']
    seed_file = False
    dbt_models, dbt_snapshots, dbt_deleted = [], [], []

    files = get_pr_files(['dbt'])
    if not files: 
        return

    for file in files['dbt']:
        file_parts = file['filename'].split('/')

        if file['status'] == 'removed':
            if file_parts[1] in wanted and file_parts[-1][-4:] == '.sql':
                dbt_deleted.append("'"+ file_parts[-1][:-4].upper() +"'")
        else:
            if file_parts[1] in wanted and file_parts[-1][-4:] == '.sql':
                if file_parts[1] == 'models':
                    dbt_models.append(file_parts[-1][:-4])
                if file_parts[1] == 'snapshots':
                    dbt_snapshots.append(file_parts[-1])

            if file_parts[1] == 'data' and seed_file is False:
                seed_file = True

    return (dbt_models, dbt_snapshots, dbt_deleted, seed_file)


def prep_env(db_prefix: str) -> None:
    """Prep dbt env"""
    log.info('Prepping environment')
    update_dbt_profile('/drone/src/dbt/profiles.yml', db_prefix)
    set_db_env_variables(db_prefix)

    env_cmd = """
    #!/usr/bin/env bash
    set -e
    cd dbt; dbt deps; dbt compile;
    """
    exe_cmd('env.sh', env_cmd)
    return


def snapshot_str(snapshots: list) -> str:
    """Create a str containing the snapshots"""
    if not snapshots:
        return

    snapshots = set(snapshots)
    manifest_path = '/drone/src/dbt/target/manifest.json'
    with open(manifest_path) as json_file:
        manifest = json.load(json_file)

    snapshot_names = []
    for node in manifest['nodes']:
        if 'snapshot.snowflake.' in node and \
            manifest['nodes'][node]['original_file_path'].split('/')[-1] in snapshots:
            snapshot_names.append(node.replace('snapshot.snowflake.','') + '+')

    return ' '.join(snapshot_names)


def model_str(models: list) -> str:
    """
    Write a file containig the dbt run and test conmmands
    """
    if not models:
        return

    dbt_models = [model + '+' for model in models] # + to run downstream deps

    return ' '.join(dbt_models)


def drop_deleted_models(dbt_deleted, db_prefix):
    """Drop removed dbt models"""
    if not dbt_deleted:
        return

    log.info(f'Dropping the following objects:\n{dbt_deleted}')

    names = ', '.join(dbt_deleted)
    sql = """
        select
            concat('drop ',
                replace(table_type, 'BASE', ''),
                ' if exists ',
                table_catalog, '.',
                table_schema, '.',
                table_name
            )
        from {db}.information_schema.tables
        where upper(table_name) in ({names})
    """

    cur = con.cursor()
    drop_qrys = list()
    for db in PROD_DBS:
        cur.execute(sql.format(
            db=db_prefix + db, 
            names=names))
        drop_qrys += cur.fetchall()
    
    [cur.execute(d[0]) for d in drop_qrys]

    return


def clone_db_for_pull_request() -> str:
    """
    Clone the production databases to use for the PR
    """
    prefix = f'PR{PR_NUMBER}_'
    base_qry = """
    create or replace database {prefix}{db} clone {db};
    
    grant ownership on database {prefix}{db} to role cloner;
    grant ownership on all tables in database {prefix}{db} to role cloner revoke current grants;
    grant ownership on all views in database {prefix}{db} to role cloner revoke current grants;
    grant ownership on all schemas in database {prefix}{db} to role cloner revoke current grants;
    grant ownership on all functions in database {prefix}{db} to role cloner revoke current grants;
    """

    for db in PROD_DBS:
        for query in base_qry.split(';'):
            con.cursor().execute(
                query.format(
                    prefix=prefix,
                    db=db,
                )
            )

    return prefix

def looker_permission(prefix):
    """
    Grant permissions to the looker user role
    """
    base_qry = """
    grant usage on database {prefix}analytics to reporter;

    grant usage on all schemas in database {prefix}analytics to role reporter;
    grant select on all tables in database {prefix}analytics to role reporter;
    grant select on all views in database {prefix}analytics to role reporter;

    grant usage on future schemas in database {prefix}analytics to role reporter;
    grant select on future tables in database {prefix}analytics to role reporter;
    grant select on future views in database {prefix}analytics to role reporter;
    """

    for query in base_qry.split(';'):
        con.cursor().execute(
            query.format(
                prefix=prefix,
            )
        )

    return


if __name__ == '__main__':
    main()
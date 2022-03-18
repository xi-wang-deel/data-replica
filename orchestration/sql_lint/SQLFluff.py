import logging

from dbt_utils import set_db_env_variables
from utils import (
    get_pr_files, 
    exe_cmd
)

def main():
    """Run SQLFluf for the desired files"""
    pr_files = get_pr_files(['dbt'])
    if 'dbt' not in pr_files:
        logging.info('No dbt files to lint')
        return

    files = [file['filename'] for file in pr_files['dbt']
        if file['status'] != 'removed'
            and file['filename'].endswith('.sql')
            and not file['filename'].startswith('dbt/sql_tests/')]

    if not files:
        logging.info('No .sql files to lint')
        return
            
    file_str = ' '.join(files).replace('dbt/','')
    fluff_cmd = f"""
    #!/usr/bin/env bash
    set -e
    cd dbt; sqlfluff lint {file_str}
    """

    logging.info('Linting files:\n{}'.format('\n'.join(files)))
    set_db_env_variables()
    exe_cmd('fluff.sh', fluff_cmd)
    return


if __name__ == '__main__':
    main()
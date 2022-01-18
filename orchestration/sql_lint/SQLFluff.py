import logging

from dbt_utils import set_db_env_variables
from utils import (
    get_pr_files, 
    exe_cmd
)

logging.basicConfig(level=logging.INFO, format='%(asctime)s %(name)s %(levelname)s: %(message)s')
log = logging.getLogger(__name__)


def main():
    """Run SQLFluf for the desired files"""
    pr_files = get_pr_files(['dbt'])
    if 'dbt' not in pr_files:
        log.info('No dbt files to lint')
        return

    files = [file['filename'] for file in pr_files['dbt']
        if file['filename'][-4:] == '.sql' and file['status'] != 'removed']

    if not files:
        log.info('No .sql files to lint')
        return

    log.info('Linting files:\n{}'.format('\n'.join(files)))

    file_str = ' '.join(files).replace('dbt/','')
    fluff_cmd = f"""
    #!/usr/bin/env bash
    set -e
    cd dbt; sqlfluff lint --exclude-rules PRS {file_str}
    """

    set_db_env_variables()
    exe_cmd('fluff.sh', fluff_cmd)
    return


if __name__ == '__main__':
    main()
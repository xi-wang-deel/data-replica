import os
import re
import logging

from dbt_utils import set_db_env_variables
from utils import (
    get_pr_files, 
    exe_cmd
)

logging.basicConfig(level=logging.INFO, format='%(asctime)s %(name)s %(levelname)s: %(message)s')
log = logging.getLogger(__name__)

NO_QA_KEYWORDS = ['from', 'order by']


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

    # add_noqa(files)
    file_str = ' '.join(files).replace('dbt/','')
    fluff_cmd = f"""
    #!/usr/bin/env bash
    set -e
    cd dbt; sqlfluff lint {file_str}
    """

    log.info('Linting files:\n{}'.format('\n'.join(files)))
    set_db_env_variables()
    exe_cmd('fluff.sh', fluff_cmd)
    return

def add_noqa(files: list) -> str:
    out_sql = ''

    for file in files:
        with open(file, 'r') as f:
            content = f.read()

        for line in content.split('\n'):
            if not line.strip():
                continue

            line = line.split('--')[0].strip()
            for keyword in NO_QA_KEYWORDS:
                line = re.sub(fr'\b{keyword}\b', f'{keyword} -- noqa: PRS\n', line).strip()

            if len(line.strip()) > 0 and line[-1] == ')': line += '\n'
            line += '\n'
            out_sql += line.replace('\nwith', '\n with')

        log.info(f'Re-writing file {file}')
        with open(os.open(file, os.O_CREAT | os.O_WRONLY, 0o777), 'w') as f:
            f.write(out_sql)

    return

if __name__ == '__main__':
    main()
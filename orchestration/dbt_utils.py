import os
import yaml

from snowflake_utils import snowflake_connection
from secrets import (
    PROD_DBS,
    PR_NUMBER,
    SNOWFLAKE_ACCOUNT,
    SNOWFLAKE_DRONE_USER,
    SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PATH,
    SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE
)


def update_dbt_profile(file_path: str, db_prefix: str='') -> str:
    stream = open(file_path, 'r')
    profiles = yaml.safe_load(stream)

    profiles['snowflake']['outputs']['transformation']['account'] = SNOWFLAKE_ACCOUNT
    profiles['snowflake']['outputs']['transformation']['user'] = SNOWFLAKE_DRONE_USER
    profiles['snowflake']['outputs']['transformation']['private_key_path'] = '/drone/src/' + SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PATH
    profiles['snowflake']['outputs']['transformation']['private_key_passphrase'] = SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE
    profiles['snowflake']['outputs']['transformation']['role'] = 'cloner'
    profiles['snowflake']['outputs']['transformation']['database'] = db_prefix + 'transformation'
    profiles['snowflake']['outputs']['transformation']['warehouse'] = 'DEV'
    profiles['snowflake']['outputs']['transformation']['query_tag'] = 'dbt_CI'
    profiles['snowflake']['outputs']['analitics']['database'] = db_prefix + 'analitics'

    with open(file_path, 'w') as yaml_file:
        yaml_file.write(yaml.dump(profiles, default_flow_style=False))
    return 


def set_db_env_variables(db_prefix: str=''):
    for db in PROD_DBS:
        os.environ['SNOWFLAKE_'+db.upper()+'_DB'] = db_prefix + db.upper()
    return
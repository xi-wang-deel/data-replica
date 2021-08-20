import os
import yaml

from utils import PROD_DBS


def update_dbt_profile(db_prefix):
    file_path = '../dbt/profiles.yml'
    stream = open(file_path, 'r')
    profiles = yaml.safe_load(stream)

    profiles['snowflake']['outputs']['transformation']['account'] = os.getenv('SNOWFLAKE_ACCOUNT')
    profiles['snowflake']['outputs']['transformation']['user'] = os.getenv('SNOWFLAKE_DRONE_USER')
    profiles['snowflake']['outputs']['transformation']['private_key_path'] = os.getenv('SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PATH')
    profiles['snowflake']['outputs']['transformation']['private_key_passphrase'] = os.getenv('SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE')
    profiles['snowflake']['outputs']['transformation']['role'] = 'cloner'
    profiles['snowflake']['outputs']['transformation']['database'] = db_prefix + 'transformation'
    profiles['snowflake']['outputs']['transformation']['warehouse'] = 'DEV'
    profiles['snowflake']['outputs']['transformation']['query_tag'] = 'dbt_CI'
    profiles['snowflake']['outputs']['analitics']['database'] = db_prefix + 'analitics'

    with open(file_path, 'w') as yaml_file:
        yaml_file.write( yaml.dump(profiles, default_flow_style=False))

    return


def set_dbt_env_variables(db_prefix):
    for db in PROD_DBS:
        os.environ['SNOWFLAKE_'+db.upper()+'_DB'] = db_prefix + db.upper()
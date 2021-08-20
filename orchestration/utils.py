import os


SCRIPT_PATH = os.path.dirname(os.path.realpath(__file__))
PROD_DBS = ['transformation', 'analytics']

# Github
PR_ENDPOINT = 'https://api.github.com/repos/letsdeel/data/pulls/'
PR_NUMBER = os.getenv('DRONE_PULL_REQUEST')
# GITHUB_HEADER = {'Authentication': 'token ' + github_auth_token}

# Snowflake
SNOWFLAKE_ACCOUNT = os.environ['SNOWFLAKE_ACCOUNT']
SNOWFLAKE_DRONE_USER = os.environ['SNOWFLAKE_DRONE_USER']
SNOWFLAKE_DRONE_USER_PRIVATE_KEY = os.environ['SNOWFLAKE_DRONE_USER_PRIVATE_KEY']
SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE = os.environ['SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE']

SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PATH = 'dbt/rsa_key.p8'
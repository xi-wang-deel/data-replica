import os

PR_NUMBER = os.getenv('DRONE_PULL_REQUEST')
SCRIPT_PATH = os.path.dirname(os.path.realpath(__file__))
PR_ENDPOINT = 'https://api.github.com/repos/letsdeel/data/pulls/'
# GITHUB_HEADER = {'Authentication': 'token ' + github_auth_token}
PROD_DBS = ['transformation', 'analytics']


# Snowflake
SNOWFLAKE_ACCOUNT = os.environ['SNOWFLAKE_ACCOUNT']
SNOWFLAKE_DRONE_USER = os.environ['SNOWFLAKE_DRONE_USER']
SNOWFLAKE_DRONE_USER_PRIVATE_KEY = os.environ['SNOWFLAKE_DRONE_USER_PRIVATE_KEY']
SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE = os.environ['SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE']

import os

SCRIPT_PATH = os.path.dirname(os.path.realpath(__file__))

# Snowflake
SNOWFLAKE_ACCOUNT = os.environ['SNOWFLAKE_ACCOUNT']
SNOWFLAKE_DRONE_USER = os.environ['SNOWFLAKE_DRONE_USER']
SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PATH = os.environ['PRIVATE_KEY_PATH']
SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE = os.environ['SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE']
PROD_DBS = ['transformation', 'analytics', 'outbound_integrations']

#GitHub
GITHUB_AUTH_TOKEN = os.environ['GITHUB_AUTH_TOKEN']
PR_NUMBER = os.getenv('DRONE_PULL_REQUEST')
COMMIT_SHA = os.getenv('DRONE_COMMIT_SHA')
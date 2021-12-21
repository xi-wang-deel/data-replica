import os

SCRIPT_PATH = os.path.dirname(os.path.realpath(__file__))

# Snowflake
SNOWFLAKE_ACCOUNT = os.environ['SNOWFLAKE_ACCOUNT']
SNOWFLAKE_DRONE_USER = os.environ['SNOWFLAKE_DRONE_USER']
SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PATH = os.environ['PRIVATE_KEY_PATH']
SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE = os.environ['SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE']
PROD_DBS = ['transformation', 'analytics', 'outbound_integrations']

# GitHub
GITHUB_AUTH_TOKEN = os.getenv('GITHUB_AUTH_TOKEN')
PR_NUMBER = os.getenv('DRONE_PULL_REQUEST')
COMMIT_SHA = os.getenv('DRONE_COMMIT_SHA')
SOURCE_BRANCH = os.getenv('DRONE_SOURCE_BRANCH')
GIT_BUILD_EVENT = os.getenv('DRONE_BUILD_EVENT')

# Looker/Spectacles
LOOKER_USERS = {
    'Drone': {
        'client_id': os.getenv('LOOKERSDK_CLIENT_ID'),
        'client_secret': os.getenv('LOOKERSDK_CLIENT_SECRET'),
    },
    'Drone II': {
        'client_id': os.getenv('LOOKERSDK_CLIENT_ID_2'),
        'client_secret': os.getenv('LOOKERSDK_CLIENT_SECRET_2'),
    },
}
os.environ['LOOKER_BASE_URL'] = os.getenv('LOOKERSDK_BASE_URL', 'missing')

# dbt
DBT_PROFILES_DIR = os.getenv('DBT_PROFILES_DIR')
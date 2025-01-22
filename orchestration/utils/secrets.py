import os

SCRIPT_PATH = os.path.dirname(os.path.realpath(__file__))

# Snowflake
SNOWFLAKE_ACCOUNT = os.getenv("DATA_PROD_DOPPLER_SNOWFLAKE_ACCOUNT")
SNOWFLAKE_DRONE_USER = os.getenv("DATA_PROD_DOPPLER_SNOWFLAKE_DRONE_USER")
SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PATH = os.getenv("PRIVATE_KEY_PATH")
SNOWFLAKE_DRONE_USER_PRIVATE_KEY = os.getenv("DATA_PROD_DOPPLER_SNOWFLAKE_DRONE_USER_PRIVATE_KEY")
SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE = os.getenv("DATA_PROD_DOPPLER_SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE")
PROD_DBS = os.getenv(
    "DATA_PROD_DOPPLER_SNOWFLAKE_DBS",
    "transformation,analytics,outbound_integrations,people_analytics,data_science,customer_analytics_reporting"
).split(",")

# GitHub
GITHUB_AUTH_TOKEN = os.getenv("DATA_PROD_DOPPLER_GITHUB_AUTH_TOKEN")
PR_NUMBER = os.getenv("GITHUB_PULL_REQUEST")
COMMIT_SHA = os.getenv("GITHUB_SHA")
SOURCE_BRANCH = os.getenv("GITHUB_HEAD_REF")
GIT_BUILD_EVENT = os.getenv("GITHUB_EVENT_NAME")
WORKFLOW_RUN_ID = os.getenv("GITHUB_RUN_ID")

# Looker/Spectacles
LOOKER_USERS = {
    "Drone": {
        "client_id": os.getenv("LOOKERSDK_CLIENT_ID"),
        "client_secret": os.getenv("LOOKERSDK_CLIENT_SECRET"),
    },
    "Drone II": {
        "client_id": os.getenv("LOOKERSDK_CLIENT_ID_2"),
        "client_secret": os.getenv("LOOKERSDK_CLIENT_SECRET_2"),
    },
    "Drone III": {
        "client_id": os.getenv("LOOKERSDK_CLIENT_ID_3"),
        "client_secret": os.getenv("LOOKERSDK_CLIENT_SECRET_3"),
    },
}
os.environ["LOOKER_BASE_URL"] = os.getenv("LOOKERSDK_BASE_URL", "missing")

# dbt
DBT_PROFILES_DIR = os.getenv("DBT_PROFILES_DIR")

# S3
AWS_ACCESS_KEY_ID = os.getenv("DATA_PROD_DOPPLER_AWS_ACCESS_KEY_ID")
AWS_SECRET_ACCESS_KEY = os.getenv("DATA_PROD_DOPPLER_AWS_SECRET_ACCESS_KEY")
AWS_REGION = os.getenv("DATA_PROD_DOPPLER_AWS_REGION")
AWS_BUCKET = os.getenv("DATA_PROD_DOPPLER_AWS_BUCKET")
AWS_BUCKET_KEY_PATH = os.getenv("DATA_PROD_DOPPLER_AWS_BUCKET_KEY_PATH")

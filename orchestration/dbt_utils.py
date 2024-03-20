import os
import yaml

from secrets import (
    PROD_DBS,
    SNOWFLAKE_ACCOUNT,
    SNOWFLAKE_DRONE_USER,
    SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PATH,
    SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE,
)


def update_dbt_profile(file_path: str, db_prefix: str = "") -> str:
    with open(file_path, "r") as f:
        profiles = yaml.safe_load(f)

    if (
        profiles["snowflake"]["outputs"]["transformation"]["account"]
        != "SNOWFLAKE_ACCOUNT"
    ):
        return

    profiles["snowflake"]["outputs"]["transformation"]["account"] = SNOWFLAKE_ACCOUNT
    profiles["snowflake"]["outputs"]["transformation"]["user"] = SNOWFLAKE_DRONE_USER
    profiles["snowflake"]["outputs"]["transformation"]["private_key_path"] = SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PATH
    profiles["snowflake"]["outputs"]["transformation"][
        "private_key_passphrase"
    ] = SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE
    profiles["snowflake"]["outputs"]["transformation"]["role"] = "cloner"
    profiles["snowflake"]["outputs"]["transformation"]["database"] = (
        db_prefix + "transformation"
    )
    profiles["snowflake"]["outputs"]["transformation"]["warehouse"] = "CI_TESTING"
    profiles["snowflake"]["outputs"]["transformation"]["query_tag"] = (
        db_prefix + "dbt_CI"
    )
    profiles["snowflake"]["outputs"]["analitics"]["database"] = db_prefix + "analitics"

    with open(file_path, "w") as f:
        f.write(yaml.dump(profiles, default_flow_style=False))

    return


def set_db_env_variables(db_prefix: str = ""):
    for db in PROD_DBS:
        os.environ["SNOWFLAKE_" + db.upper() + "_DB"] = db_prefix + db.upper()
    # TODO: REMOVE THE BELOW AFTER FIXING CI FOR PEOPLE ANALYTICS
    os.environ["SNOWFLAKE_PEOPLE_ANALYTICS_DB"] = "SAND_ELIJAHE_ANALYTICS"
    return

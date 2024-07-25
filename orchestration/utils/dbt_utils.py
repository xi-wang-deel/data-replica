import os
import yaml

from orchestration.utils.secrets import (
    PROD_DBS,
    SNOWFLAKE_ACCOUNT,
    SNOWFLAKE_DRONE_USER,
    SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PATH,
    SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE,
)


def update_dbt_profile(file_path: str, db_prefix: str = "") -> None:

    with open(file_path, "r") as f:
        profiles = yaml.safe_load(f)

    profile_target_path = profiles["snowflake"]["outputs"]

    transformation_profile = profile_target_path["transformation"]
    analytics_profile = profile_target_path["analytics"]

    if transformation_profile["account"] != "SNOWFLAKE_ACCOUNT":
        transformation_profile["account"] = SNOWFLAKE_ACCOUNT
        transformation_profile["user"] = SNOWFLAKE_DRONE_USER
        transformation_profile["private_key_path"] = SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PATH
        transformation_profile["private_key_passphrase"] = SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE
        transformation_profile["role"] = "cloner"
        transformation_profile["database"] = db_prefix + "transformation"
        transformation_profile["warehouse"] = "CI_TESTING"
        transformation_profile["query_tag"] = db_prefix + "dbt_CI"
        analytics_profile["database"] = db_prefix + "analytics"

        yaml_content = yaml.dump(profiles, default_flow_style=False)

        with open(file_path, "w") as f:
            f.write(yaml_content)


def set_db_env_variables(db_prefix: str = ""):
    for db in PROD_DBS:
        os.environ["SNOWFLAKE_" + db.upper() + "_DB"] = db_prefix + db.upper()
    return

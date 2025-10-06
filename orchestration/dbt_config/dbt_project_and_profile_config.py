import yaml
import os
import logging


def updated_dbt_profiles():
    abs_config_path = "dbt/profiles.yml"
    with open(abs_config_path, "r") as file:
        profiles = yaml.safe_load(file)

    db_prefix_check = os.environ.get("DB_PREFIX")
    db_prefix = f"{db_prefix_check}_" if db_prefix_check else ""
    environment = os.environ.get("ENVIRONMENT").lower()
    role = None
    warehouse = None
    query_tag = None
    if environment == "ci":
        role = "cloner"
        warehouse = "CI_TESTING"
        query_tag = f"{db_prefix}DBT_CI"
    elif environment == "dev":
        role = "DEV_AIRFLOW_ROLE"
        warehouse = "DEV_AIRFLOW"
        query_tag = f"{db_prefix}AIRFLOW_DBT"
    elif environment == "prod":
        role = "TRANSFORMER"
        warehouse = "TRANSFORMING"
        query_tag = "dbt_airflow"

    else:
        raise ValueError(f"Unknown environment: {environment}")

    logging.info(f"Updating profiles.yml with environment: {environment} and db_prefix: {db_prefix}")

    commons = {
        "account": "{{ env_var('SNOWFLAKE_ACCOUNT') }}",
        "user": "{{ env_var('SNOWFLAKE_DBT_USER') }}",
        "private_key": "{{ env_var('SNOWFLAKE_DBT_USER_PRIVATE_KEY') }}",
        "private_key_passphrase": "{{ env_var('SNOWFLAKE_DBT_USER_PRIVATE_KEY_PASSPHRASE') }}",
        "role": role,
        "warehouse": warehouse,
        "query_tag": query_tag,
        "threads": 12,
    }
    outputs = profiles["snowflake"]["outputs"].keys()
    for output in outputs:
        profiles["snowflake"]["outputs"][output].update(commons)
        if output in ("transformation", "analytics", "people_analytics"):
            profiles["snowflake"]["outputs"][output]["database"] = f"{db_prefix}{output}"

    with open(abs_config_path, "w") as file:
        yaml.dump(profiles, file)


def updated_dbt_project():
    abs_config_path = "dbt/dbt_project.yml"
    with open(abs_config_path, "r") as file:
        dbt_project = yaml.safe_load(file)

    raw_db = os.environ.get("RAW_DB")

    dbt_project["vars"]["raw_db"] = raw_db

    with open(abs_config_path, "w") as file:
        yaml.dump(dbt_project, file)


if __name__ == "__main__":
    updated_dbt_profiles()
    updated_dbt_project()

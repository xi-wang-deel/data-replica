import os
from airflow.plugins_manager import AirflowPlugin
from airflow.models import Variable
from airflow.utils.log.secrets_masker import mask_secret


def mask_secrets():
    """
    Mask secrets in the environment variables for logging purposes.
    """

    secret_keys = [
        "SNOWFLAKE_ACCOUNT",
        "SNOWFLAKE_DBT_USER",
        "SNOWFLAKE_DBT_USER_PRIVATE_KEY",
        "SNOWFLAKE_DBT_USER_PRIVATE_KEY_PASSPHRASE",
    ]
    for key in secret_keys:
        if "\n" in os.getenv(key):
            for line in os.getenv(key).splitlines():
                mask_secret(secret=line)
        else:
            mask_secret(secret=os.getenv(key))

    return


class EnvVarPlugin(AirflowPlugin):
    name = "env_var_plugin"

    def on_load(*args, **kwargs):
        # perform Plugin boot actions
        os.environ["PATH"] = (
            os.getenv("PATH")
            + ":/usr/local/airflow/.local/lib/python3.7/site-packages:/usr/local/airflow/plugins/"
        )
        airflow_env = Variable.get("airflow_env", "local")

        if airflow_env == "local":
            from dotenv import load_dotenv

            load_dotenv()
            # The Bellow Vars must be set on the .env file locally!
            mandatory_vars = [
                "SNOWFLAKE_ACCOUNT",
                "SNOWFLAKE_DBT_USER",
                "SNOWFLAKE_DBT_USER_PRIVATE_KEY",
                "SNOWFLAKE_DBT_USER_PRIVATE_KEY_PASSPHRASE",
            ]
            for var in mandatory_vars:
                if not os.getenv(var):
                    raise Exception(
                        f"Missing env var: {var}. Make sure that the following vars are set on the "
                        f".env file: {','.join(mandatory_vars)}"
                    )

        else:
            doppler_secrets = Variable.get("doppler", deserialize_json=True)
            os.environ["SNOWFLAKE_ACCOUNT"] = doppler_secrets.get("SNOWFLAKE_ACCOUNT")

        # Set dbt profile vars for Staging and Prod environments
        if airflow_env == "dev":
            os.environ["SNOWFLAKE_DBT_USER"] = doppler_secrets.get("SNOWFLAKE_DEV_AIRFLOW_USER")
            os.environ["SNOWFLAKE_DBT_USER_PRIVATE_KEY"] = doppler_secrets.get(
                "SNOWFLAKE_DEV_AIRFLOW_USER_PRIVATE_KEY"
            )
            os.environ["SNOWFLAKE_DBT_USER_PRIVATE_KEY_PASSPHRASE"] = (
                doppler_secrets.get("SNOWFLAKE_DEV_AIRFLOW_USER_PRIVATE_KEY_PASSPHRASE")
            )
        if airflow_env == "prod":
            os.environ["SNOWFLAKE_DBT_USER"] = doppler_secrets.get("SNOWFLAKE_DBT_USER")
            os.environ["SNOWFLAKE_DBT_USER_PRIVATE_KEY"] = doppler_secrets.get(
                "SNOWFLAKE_DBT_USER_PRIVATE_KEY"
            )
            os.environ["SNOWFLAKE_DBT_USER_PRIVATE_KEY_PASSPHRASE"] = (
                doppler_secrets.get("SNOWFLAKE_DBT_USER_PRIVATE_KEY_PASSPHRASE")
            )

        # New dbt vars, we can remove the flags on the dbt commands
        if airflow_env == "prod":
            db_prefix = ""
            os.environ["IS_PROD_AIRFLOW"] = "true"
        else:
            db_prefix = "DEV_"
            os.environ["IS_PROD_AIRFLOW"] = "false"

        # set up DBs, Warehouses and roles
        if airflow_env == "prod":
            os.environ["SNOWFLAKE_LOADING_WAREHOUSE"] = "LOADING"

        else:
            os.environ["SNOWFLAKE_LOADING_WAREHOUSE"] = "DEV"

        # common vars
        DBT_HOME = Variable.get("dbt_home")
        os.environ["DBT_PROJECT_DIR"] = DBT_HOME
        os.environ["DBT_PROFILES_DIR"] = DBT_HOME
        os.environ["DBT_TARGET_PATH"] = "/tmp/dbt_target"
        os.environ["DBT_LOG_PATH"] = "/tmp/dbt_log"
        os.environ["SNOWFLAKE_ANALYTICS_DB"] = f"{db_prefix}ANALYTICS"
        os.environ["SNOWFLAKE_TRANSFORMATION_DB"] = f"{db_prefix}TRANSFORMATION"
        os.environ["SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB"] = (
            f"{db_prefix}OUTBOUND_INTEGRATIONS"
        )
        os.environ["SNOWFLAKE_RAW_DB"] = f"{db_prefix}RAW"
        os.environ["SNOWFLAKE_PEOPLE_ANALYTICS_DB"] = f"{db_prefix}PEOPLE_ANALYTICS"
        os.environ["SNOWFLAKE_DATA_SCIENCE_DB"] = f"{db_prefix}DATA_SCIENCE"
        os.environ["SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB"] = (
            f"{db_prefix}CUSTOMER_ANALYTICS_REPORTING"
        )
        mask_secrets()

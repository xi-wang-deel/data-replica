import os
import logging
from enum import Enum
from airflow.plugins_manager import AirflowPlugin
from airflow.models import Variable
from airflow.utils.log.secrets_masker import mask_secret


class EnvironmentEnum(Enum):
    """
    Enum class to define the different environments.
    """

    LOCAL = "local"
    DEV = "dev"
    PROD = "prod"


class EnvVarPlugin(AirflowPlugin):
    name = "env_var_plugin"

    def on_load(self, *args, **kwargs):
        self.log = logging.getLogger("airflow.task")

        # Set the Airflow environment
        airflow_env_name = os.getenv("AIRFLOW_ENV_NAME", "").lower()
        airflow_env = self._determine_airflow_env(airflow_env_name)
        os.environ["AIRFLOW_ENV"] = airflow_env.value

        # Load environment-specific settings
        if airflow_env == EnvironmentEnum.LOCAL:
            self._setup_local_env()
        else:
            self._setup_remote_env(airflow_env)

        # Set common environment variables
        self._set_common_env_vars(airflow_env)

        self._mask_secrets()
        self.log.info("ENV_VARS plugin loaded successfully!")

    def _mask_secrets(self):
        """
        Mask secrets in the environment variables for logging purposes.
        """
        secret_keys = [
            "SNOWFLAKE_ACCOUNT",
            "SNOWFLAKE_DBT_USER",
            "SNOWFLAKE_DBT_USER_PRIVATE_KEY",
            "SNOWFLAKE_DBT_USER_PRIVATE_KEY_PASSPHRASE",
            "FLOW_AUTH_TOKEN"
        ]
        for key in secret_keys:
            secret_value = os.getenv(key)
            if secret_value:
                if "\n" in secret_value:
                    for line in secret_value.splitlines():
                        mask_secret(secret=line)
                else:
                    mask_secret(secret=secret_value)

        self.log.info("Secrets have been masked.")

    def _determine_airflow_env(self, airflow_env_name: str) -> EnvironmentEnum:
        """Determine the Airflow environment based on the environment name."""
        if not airflow_env_name:
            return EnvironmentEnum.LOCAL
        elif "airflow-prod" in airflow_env_name:
            return EnvironmentEnum.PROD
        else:
            return EnvironmentEnum.DEV

    def _setup_local_env(self):
        """Set up environment variables for the local environment."""
        from dotenv import load_dotenv

        self.log.info("Loading local environment variables from .env file.")
        load_dotenv()

        # Mandatory variables for local environment
        mandatory_vars = [
            "SNOWFLAKE_ACCOUNT",
            "SNOWFLAKE_DBT_USER",
            "SNOWFLAKE_DBT_USER_PRIVATE_KEY",
            "SNOWFLAKE_DBT_USER_PRIVATE_KEY_PASSPHRASE",
            "FLOW_AUTH_TOKEN"
        ]
        for var in mandatory_vars:
            if not os.getenv(var):
                raise ValueError(
                    f"Missing environment variable: {var}. Ensure it is set in the .env file."
                )

        os.environ["AIRFLOW_PUBLIC_URL"] = os.getenv(
            "AIRFLOW_PUBLIC_URL", "http://localhost:8080"
        )

    def _setup_remote_env(self, airflow_env: EnvironmentEnum):
        """Set up environment variables for remote environments (dev/prod)."""
        self.log.info(
            f"Setting up environment variables for {airflow_env.value} environment."
        )
        doppler_secrets = Variable.get("doppler", deserialize_json=True)

        # Common Snowflake variables
        os.environ["SNOWFLAKE_ACCOUNT"] = doppler_secrets.get("SNOWFLAKE_ACCOUNT")

        if airflow_env == EnvironmentEnum.DEV:
            os.environ["SNOWFLAKE_DBT_USER"] = doppler_secrets.get(
                "SNOWFLAKE_DEV_AIRFLOW_USER"
            )
            os.environ["SNOWFLAKE_DBT_USER_PRIVATE_KEY"] = doppler_secrets.get(
                "SNOWFLAKE_DEV_AIRFLOW_USER_PRIVATE_KEY"
            )
            os.environ["SNOWFLAKE_DBT_USER_PRIVATE_KEY_PASSPHRASE"] = (
                doppler_secrets.get("SNOWFLAKE_DEV_AIRFLOW_USER_PRIVATE_KEY_PASSPHRASE")
            )
            os.environ["AIRFLOW_PUBLIC_URL"] = os.getenv(
                "AIRFLOW_DEV_PUBLIC_URL", "https://airflow-webserver-staging.prod.deel"
            )
            os.environ["FLOW_AUTH_TOKEN"] = (
                doppler_secrets.get("FLOW_AUTH_TOKEN")
            )

        elif airflow_env == EnvironmentEnum.PROD:
            os.environ["SNOWFLAKE_DBT_USER"] = doppler_secrets.get("SNOWFLAKE_DBT_USER")
            os.environ["SNOWFLAKE_DBT_USER_PRIVATE_KEY"] = doppler_secrets.get(
                "SNOWFLAKE_DBT_USER_PRIVATE_KEY"
            )
            os.environ["SNOWFLAKE_DBT_USER_PRIVATE_KEY_PASSPHRASE"] = (
                doppler_secrets.get("SNOWFLAKE_DBT_USER_PRIVATE_KEY_PASSPHRASE")
            )
            os.environ["AIRFLOW_PUBLIC_URL"] = os.getenv(
                "AIRFLOW_PROD_PUBLIC_URL", "https://airflow-webserver.prod.deel"
            )
            os.environ["FLOW_AUTH_TOKEN"] = (
                doppler_secrets.get("FLOW_AUTH_TOKEN")
            )

    def _set_common_env_vars(self, airflow_env: EnvironmentEnum):
        """Set common environment variables for all environments."""
        self.log.info("Setting common environment variables.")
        db_prefix = "" if airflow_env == EnvironmentEnum.PROD else "DEV_"
        os.environ["IS_PROD_AIRFLOW"] = (
            "true" if airflow_env == EnvironmentEnum.PROD else "false"
        )

        # Snowflake variables
        os.environ["SNOWFLAKE_LOADING_WAREHOUSE"] = (
            "LOADING" if airflow_env == EnvironmentEnum.PROD else "DEV"
        )
        os.environ["SNOWFLAKE_ANALYTICS_DB"] = f"{db_prefix}ANALYTICS"
        os.environ["SNOWFLAKE_TRANSFORMATION_DB"] = f"{db_prefix}TRANSFORMATION"
        os.environ["SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB"] = (
            f"{db_prefix}OUTBOUND_INTEGRATIONS"
        )
        os.environ["SNOWFLAKE_RAW_DB"] = f"{db_prefix}RAW"
        os.environ["SNOWFLAKE_LANDING_DB"] = f"{db_prefix}LANDING"
        os.environ["SNOWFLAKE_PEOPLE_ANALYTICS_DB"] = f"{db_prefix}PEOPLE_ANALYTICS"
        os.environ["SNOWFLAKE_DATA_SCIENCE_DB"] = f"{db_prefix}DATA_SCIENCE"
        os.environ["SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB"] = (
            f"{db_prefix}CUSTOMER_ANALYTICS_REPORTING"
        )

        # DBT variables
        dbt_home = os.path.join(os.getenv("AIRFLOW_HOME"), "dags", "dbt")
        os.environ["DBT_HOME"] = dbt_home
        os.environ["DBT_PROJECT_DIR"] = dbt_home
        os.environ["DBT_PROFILES_DIR"] = dbt_home
        os.environ["DBT_TARGET_PATH"] = "/tmp/dbt_target"
        os.environ["DBT_LOG_PATH"] = "/tmp/dbt_log"

        self.log.info("ENV_VARS plugin loaded!!!")
        # self._mask_secrets()

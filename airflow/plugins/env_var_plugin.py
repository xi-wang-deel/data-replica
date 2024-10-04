import os
from airflow.plugins_manager import AirflowPlugin
from airflow.models import Variable

os.environ["PATH"] = (
    os.getenv("PATH")
    + ":/usr/local/airflow/.local/lib/python3.7/site-packages:/usr/local/airflow/plugins/"
)

# New dbt vars, we can remove the flags on the dbt commands
if Variable.get("is_prod", "false") != "true":  # dev env
    DBT_HOME = Variable.get("dbt_home")
    db_prefix = "DEV_"
    os.environ["DBT_PROJECT_DIR"] = DBT_HOME
    # os.environ["DBT_PROFILES_DIR"] = "/usr/local/deel_user_files"
    os.environ["DBT_PROFILES_DIR"] = DBT_HOME
    os.environ["DBT_TARGET_PATH"] = "/tmp/dbt_target"
    os.environ["DBT_LOG_PATH"] = "/tmp/dbt_log"
    os.environ["IS_PROD_AIRFLOW"] = "false"
else:
    DBT_HOME = Variable.get("dbt_home")
    db_prefix = ""
    os.environ["DBT_PROJECT_DIR"] = DBT_HOME
    os.environ["DBT_PROFILES_DIR"] = DBT_HOME
    os.environ["DBT_TARGET_PATH"] = "/tmp/dbt_target"
    os.environ["DBT_LOG_PATH"] = "/tmp/dbt_log"
    os.environ["IS_PROD_AIRFLOW"] = "true"

os.environ["SNOWFLAKE_ANALYTICS_DB"] = f"{db_prefix}ANALYTICS"
os.environ["SNOWFLAKE_TRANSFORMATION_DB"] = f"{db_prefix}TRANSFORMATION"
os.environ["SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB"] = f"{db_prefix}OUTBOUND_INTEGRATIONS"
os.environ["SNOWFLAKE_RAW_DB"] = f"{db_prefix}RAW"
os.environ["SNOWFLAKE_PEOPLE_ANALYTICS_DB"] = f"{db_prefix}PEOPLE_ANALYTICS"
os.environ["SNOWFLAKE_DATA_SCIENCE_DB"] = f"{db_prefix}DATA_SCIENCE"
os.environ["SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB"] = f"{db_prefix}CUSTOMER_ANALYTICS_REPORTING"


class EnvVarPlugin(AirflowPlugin):
    name = "env_var_plugin"

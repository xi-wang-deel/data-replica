import os
from airflow.plugins_manager import AirflowPlugin
from airflow.models import Variable

os.environ["PATH"] = (
    os.getenv("PATH")
    + ":/usr/local/airflow/.local/lib/python3.7/site-packages:/usr/local/airflow/plugins/"
)
os.environ["SNOWFLAKE_ANALYTICS_DB"] = "ANALYTICS"
os.environ["SNOWFLAKE_TRANSFORMATION_DB"] = "TRANSFORMATION"
os.environ["SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB"] = "OUTBOUND_INTEGRATIONS"
os.environ["SNOWFLAKE_RAW_DB"] = "RAW"
os.environ["SNOWFLAKE_PEOPLE_ANALYTICS_DB"] = "PEOPLE_ANALYTICS"

# New dbt vars, we can remove the flags on the dbt commands
if Variable.get("is_prod", "false") != "true":  # dev env
    DBT_HOME = Variable.get("dbt_home")
    os.environ["DBT_PROJECT_DIR"] = DBT_HOME
    os.environ["DBT_PROFILES_DIR"] = "/usr/local/deel_user_files"
    os.environ["DBT_TARGET_PATH"] = "/tmp/dbt_target"
    os.environ["DBT_LOG_PATH"] = "/tmp/dbt_log"
else:
    DBT_HOME = Variable.get("dbt_home")
    os.environ["DBT_PROJECT_DIR"] = DBT_HOME
    os.environ["DBT_PROFILES_DIR"] = DBT_HOME
    os.environ["DBT_TARGET_PATH"] = "/tmp/dbt_target"
    os.environ["DBT_LOG_PATH"] = "/tmp/dbt_log"


class EnvVarPlugin(AirflowPlugin):
    name = "env_var_plugin"

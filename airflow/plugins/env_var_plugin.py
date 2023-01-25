import os
from airflow.plugins_manager import AirflowPlugin

os.environ["PATH"] = (
    os.getenv("PATH")
    + ":/usr/local/airflow/.local/lib/python3.7/site-packages:/usr/local/airflow/plugins/"
)
os.environ["SNOWFLAKE_ANALYTICS_DB"] = "ANALYTICS"
os.environ["SNOWFLAKE_TRANSFORMATION_DB"] = "TRANSFORMATION"
os.environ["SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB"] = "OUTBOUND_INTEGRATIONS"
os.environ["SNOWFLAKE_RAW_DB"] = "RAW"


class EnvVarPlugin(AirflowPlugin):
    name = "env_var_plugin"

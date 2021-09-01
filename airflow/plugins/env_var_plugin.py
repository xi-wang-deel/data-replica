from airflow.plugins_manager import AirflowPlugin
import os

os.environ["PATH"] = os.getenv("PATH") + ":/usr/local/airflow/.local/lib/python3.7/site-packages:/usr/local/airflow/plugins/:/usr/local/airflow/dags/dags"
os.environ["SNOWFLAKE_ANALYTICS_DB"] = "analytics"
os.environ["SNOWFLAKE_TRANSFORMATION_DB"] = "transformation"
os.environ["PYTHONPATH"] = "/usr/local/airflow/dags"

class EnvVarPlugin(AirflowPlugin):
    name = 'env_var_plugin'
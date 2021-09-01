import os
import sys
from airflow.plugins_manager import AirflowPlugin

os.environ["PATH"] = os.getenv("PATH") + ":/usr/local/airflow/.local/lib/python3.7/site-packages:/usr/local/airflow/plugins/"
os.environ["PATH"] = os.getenv("PATH") + ":/usr/local/airflow"
os.environ["PATH"] = os.getenv("PATH") + ":/usr/local/airflow/dags"
os.environ["PATH"] = os.getenv("PATH") + ":/usr/local/airflow/dags/dags"

os.environ["PYTHONPATH"] = os.getenv("PYTHONPATH") + ":/usr/local/airflow"
os.environ["PYTHONPATH"] = os.getenv("PYTHONPATH") + ":/usr/local/airflow/dags"
os.environ["PYTHONPATH"] = os.getenv("PYTHONPATH") + ":/usr/local/airflow/dags/dags"

os.environ["SNOWFLAKE_ANALYTICS_DB"] = "analytics"
os.environ["SNOWFLAKE_TRANSFORMATION_DB"] = "transformation"

class EnvVarPlugin(AirflowPlugin):
    name = 'env_var_plugin'
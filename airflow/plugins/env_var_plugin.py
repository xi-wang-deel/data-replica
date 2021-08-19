from airflow.plugins_manager import AirflowPlugin
import os

os.environ["PATH"] = os.getenv("PATH") + ":/usr/local/airflow/.local/lib/python3.7/site-packages:/usr/local/airflow/plugins/"
os.environ["SF_ANA_DB"] = "analytics"
os.environ["SF_TRA_DB"] = "transformation"

class EnvVarPlugin(AirflowPlugin):
    name = 'env_var_plugin'
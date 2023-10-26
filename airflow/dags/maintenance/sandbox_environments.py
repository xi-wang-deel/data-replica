import datetime
import logging
import time
import json
from airflow import DAG
from airflow.models import Variable
from airflow.utils.task_group import TaskGroup
from airflow.operators.python import PythonOperator
from deel_custom_packages.utils.slack_utils import slack_alert
from deel_custom_packages.utils.snowflake_utils import snowflake_connection

DB_LIST = ["TRANSFORMATION", "ANALYTICS", "OUTBOUND_INTEGRATIONS"]


def get_individual_dev_environment_prefixes(**ti):
    """
    fetches a list of prefixes for each user
    who need an individual dev env.
    """
    var = {"prefixes": [], "databases": []}
    config = ti["dag_run"].conf
    if config:
        var["prefixes"] = config["prefixes"]
        var["databases"] = config["databases"]
    else:
        raw_db = "RAW"
        is_prod = Variable.get("is_prod", "true")
        if is_prod.lower() == "false":
            raw_db = "DEV_RAW"
        logging.info("DB: " + raw_db)
        logging.info("is_prod? " + is_prod)
        change_role = "use role developer;"
        sql = f"""
                    select coalesce(env.preferred_db_prefix, env.first_name||left(env.last_name,1)) as prefix
                   from {raw_db}.DATA_TEAM.SANDBOX_ENVIRONMENTS as env
                   where env.refresh_overnight
               """
        with snowflake_connection() as con:
            cursor = con.cursor()
            cursor.execute(change_role)
            res = cursor.execute(sql)
        logging.info(f"DB_LIST: {DB_LIST}")
        var["prefixes"] = [prefix[0].strip() for prefix in res.fetchall()]
        var["databases"] = DB_LIST

    Variable.set("sandbox_env_config", var, serialize_json=True)
    logging.info(f"New Variable value: {json.dumps(var)}")
    # added this to allow some time for the dag to refresh and take the new variable value.
    logging.info("sleeping for 45 seconds to allow the DAG to refresh...")
    time.sleep(45)


def generate_individual_dev_environment(prefix: str, db: str):
    """
    generates an individual dev environment aka sandbox env
    """
    sandbox_prefix = f"sand_{prefix}_{db}"
    logging.info(f"Generating {sandbox_prefix}...")
    base_qry = f"""
        create database if not exists {sandbox_prefix};
        grant ownership on database {sandbox_prefix} to role cloner revoke current grants;
        create or replace database {sandbox_prefix} clone {db};
        grant ownership on database {sandbox_prefix} to role ACCOUNTADMIN revoke current grants;
        grant ownership on all schemas in database {sandbox_prefix} to role ACCOUNTADMIN revoke current grants;
        grant all on database {sandbox_prefix} to role cloner;
        grant all on all schemas in database {sandbox_prefix} to role cloner;
        grant ownership on all tables in database {sandbox_prefix} to role cloner revoke current grants;
        grant ownership on all views in database {sandbox_prefix} to role cloner revoke current grants;
        grant ownership on all functions in database {sandbox_prefix} to role cloner revoke current grants;
        """
    # Grant permissions to the looker user role
    looker_perms = f"""
    grant usage on database {sandbox_prefix} to reporter;

    grant usage on all schemas in database {sandbox_prefix} to role reporter;
    grant select on all tables in database {sandbox_prefix} to role reporter;
    grant select on all views in database {sandbox_prefix} to role reporter;

    grant usage on future schemas in database {sandbox_prefix} to role reporter;
    grant select on future tables in database {sandbox_prefix} to role reporter;
    grant select on future views in database {sandbox_prefix} to role reporter;
    """
    if db.lower() == "analytics":
        base_qry += looker_perms

    with snowflake_connection() as con:
        cursor = con.cursor()
        cursor.execute("use role cloner;")
        for statement in base_qry.split(";"):
            cursor.execute(statement)


default_args = {
    "owner": "Leo Henriques",
    "depends_on_past": False,
    "on_failure_callback": slack_alert,
    "start_date": datetime.datetime(2023, 2, 22),
}

dag = DAG(
    dag_id="sandbox_environments",
    schedule_interval="30 0 * * 1-5",
    description="Generates individual dev environments for users with a row in raw.data_team.individual_environments",
    catchup=False,
    tags=["dev", "daily"],
    default_args=default_args,
    render_template_as_native_obj=True,
)

get_prefixes = PythonOperator(
    dag=dag,
    task_id="get_db_prefixes",
    python_callable=get_individual_dev_environment_prefixes,
)
dbs = Variable.get(
    "snowflake_dev_dbs", "transformation,analytics,outbound_integrations"
)

var_default = {"prefixes": [], "databases": []}
configs = Variable.get("sandbox_env_config", var_default, deserialize_json=True)

for prefix in configs.get("prefixes", []):
    logging.info(configs)
    group_name = f"{prefix}_dbs"
    with TaskGroup(dag=dag, group_id=group_name) as tg:
        for db in configs.get("databases", []):
            task_name = f"generate_{prefix}_{db}"
            PythonOperator(
                dag=dag,
                python_callable=generate_individual_dev_environment,
                op_kwargs={"prefix": prefix, "db": db},
                task_id=task_name,
            )
    get_prefixes >> tg

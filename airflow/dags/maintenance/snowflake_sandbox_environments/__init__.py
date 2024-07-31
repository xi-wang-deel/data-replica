import datetime
import logging
import time
import json
from airflow import DAG
from airflow.models import Variable
from airflow.utils.task_group import TaskGroup
from airflow.operators.python import PythonOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import execute_query

DB_LIST = ["TRANSFORMATION", "ANALYTICS", "OUTBOUND_INTEGRATIONS", "PEOPLE_ANALYTICS"]


def get_individual_dev_environment_prefixes(**ti):
    """
    fetches a list of prefixes for each user
    who need an individual dev env.
    """
    var = {"prefixes": [], "databases": []}
    config = ti["params"]
    if config["prefixes"] and config["databases"]:
        var["prefixes"] = config["prefixes"]
        var["databases"] = config["databases"]
        print(f'I got the configs, {config["prefixes"]}, {config["databases"]}')
    else:
        raw_db = "RAW"
        is_prod = Variable.get("is_prod", "true")
        if is_prod.lower() == "false":
            raw_db = "DEV_RAW"
        logging.info("DB: " + raw_db)
        logging.info("is_prod? " + is_prod)
        sql = f"""
                   select coalesce(env.preferred_db_prefix, env.first_name||left(env.last_name,1)) as prefix
                   from {raw_db}.DATA_TEAM.SANDBOX_ENVIRONMENTS as env
                   where env.refresh_overnight
               """
        res = execute_query(query=sql, returns_results=True)
        logging.info(f"DB_LIST: {DB_LIST}")
        print(res)
        var["prefixes"] = [row["PREFIX"].strip() for row in res]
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
    # TODO: Merge this with the DEV_ env scripts.
    if not prefix.lower().startswith("sand_"):
        prefix = "sand_" + prefix
    if not prefix.lower().endswith("_"):
        prefix += "_"
    role = (
        "people_analytics_developer"
        if db.lower() == "people_analytics"
        else "developer"
    )
    logging.info(f"Generating {prefix + db}...")

    main_query = f"""
        set db = '{db}';
        set prefix = '{prefix}';
        set dev_env = $prefix || $db;
        use role cloner;
        use warehouse dev;
        create or replace database IDENTIFIER($dev_env) clone IDENTIFIER($db);

        grant usage on database IDENTIFIER($dev_env) to role {role};
        grant create schema on database IDENTIFIER($dev_env) to role {role};
        grant ownership on all schemas in database IDENTIFIER($dev_env) to role {role} revoke current grants;
        grant ownership on all tables in database IDENTIFIER($dev_env) to role {role} revoke current grants;
        grant ownership on all views in database IDENTIFIER($dev_env) to role {role} revoke current grants;
        grant ownership on all functions in database IDENTIFIER($dev_env) to role {role} revoke current grants;
    """

    reporter_grants = """
        grant usage on database IDENTIFIER($dev_env) to role reporter;

        grant usage on all schemas in database IDENTIFIER($dev_env) to role reporter;
        grant select on all tables in database IDENTIFIER($dev_env) to role reporter;
        grant select on all views in database IDENTIFIER($dev_env) to role reporter;

        -- future grants
        grant usage on future schemas in database IDENTIFIER($dev_env) to role reporter;
        grant select on future tables in database IDENTIFIER($dev_env) to role reporter;
        grant select on future views in database IDENTIFIER($dev_env) to role reporter;
    """
    # TODO: Review this, Reporter has permisisons on all DEV_ dbs. Should this happen?
    if db.lower() == "analytics":
        main_query += reporter_grants
    query_list = [query for query in main_query.split(";") if query]
    execute_query(query=query_list)


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "on_failure_callback": slack.send_dag_failure_alert,
    "start_date": datetime.datetime(2023, 2, 22),
    "params": {
        "prefixes": [],
        "databases": DB_LIST,
    },
}

dag = DAG(
    dag_id=get_current_folder_name(),  # snowflake_sandbox_environments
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

            # TODO: Rework this DAG and take this info from the snowflake.account_usage.grants_to_users view.
            if prefix.lower() != "elijahe" and db == "people_analytics":
                continue

            task_name = f"generate_{prefix}_{db}"
            PythonOperator(
                dag=dag,
                python_callable=generate_individual_dev_environment,
                op_kwargs={"prefix": prefix, "db": db},
                task_id=task_name,
            )
    get_prefixes >> tg

import re
import logging
import datetime
from airflow import DAG
from airflow.models import Variable
from airflow.operators.python import PythonOperator

from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from dag_owners.owners import get_owner
from deel_custom_packages.operators.sql_test import SQLTestOperator
from deel_custom_packages.utils.dbt_utils import get_manifest
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.aws_utils import aws_secret
from deel_custom_packages.utils.snowflake_utils import (
    snowflake_connection,
    execute_query,
)
from deel_custom_packages.utils.airflow_utils import make_request

EXTERNAL_TABLES = ["EXT_INVOICE_SUMMARY_REPORTS", "ext_manual_margins_fintech"]

DBS = Variable.get("snowflake_dev_dbs")
DB_EXCEPTIONS = Variable.get("snowflake_drop_db_exceptions", "")
default_args = {
    "owner": get_owner("data_platform"),
    "on_failure_callback": slack.send_dag_failure_alert,
    "start_date": datetime.datetime(2021, 9, 22),
}

dag = DAG(
    dag_id="snowflake",
    default_args=default_args,
    schedule_interval="@daily",
    tags=["maintenance", "snowflake", "db"],
    description="Drop old Snowflake objects",
    catchup=False,
)


def refresh_external_tables(table_name):

    full_table_name = f"RAW.EXTERNAL_TABLES.{table_name}"
    sql = f"alter external table {full_table_name} refresh;"
    execute_query(sql, role="LOADER", warehouse="LOADING")


def dbt_models() -> set:
    """Returns a set of the current dbt models in prod"""
    data = get_manifest()
    wanted = set(["model", "seed", "snapshot"])
    model_list = []
    for node, value in data["nodes"].items():
        if node.split(".")[0] in wanted:
            table = node.split(".")[-1].lower()
            schema = value["schema"].lower()
            database = value["database"].lower()
            model_list.append(database + "." + schema + "." + table)

    return set(model_list)


def snowflake_objs(cur) -> list:
    """Returns a list of the current Snowflake objects in prod"""
    sql = """
        select
            lower(concat('{db}.',TABLE_SCHEMA,'.',table_name)) as full_table_name, table_type,
            table_catalog, table_schema, table_name
        from
            {db}.information_schema.tables
        where
            table_owner = 'TRANSFORMER'
            and table_schema like 'DBT%'
    """
    all_objs = list()
    for db in Variable.get("snowflake_dev_dbs").split(","):
        cur.execute(sql.format(db=db))
        objs = cur.fetchall()
        all_objs += objs

    return all_objs


def db_generator(cur):
    """Yields the current pull-request-dbs"""
    sql = """
        select
            database_name
        from
            util_db.information_schema.databases
        where
            database_owner = 'CLONER'
            and database_name like 'PR%'
    """
    cur.execute(sql)
    pr_dbs = cur.fetchall()
    for db in pr_dbs:
        yield db[0]


# def clone_db_generator():
#     """creates the current pull-request-db as clone db"""
#     for db in DBS.split(","):
#         clone_db_for_drone(db=db, prefix="CLONE_", months_range="3")


def open_pr_numbers() -> set:
    """Returns a list containing the open pull-request numbers"""
    pr_endpoint = "https://api.github.com/repos/letsdeel/data/pulls"
    headers = {
        "Authorization": "token " + aws_secret("GITHUB_AUTH_TOKEN"),
        "Accept": "application/vnd.github.v3+json",
    }
    pr_response = make_request(pr_endpoint, headers=headers).json()
    pr_nums = set()
    for pr in pr_response:
        pr_nums.add(pr["number"])

    return pr_nums


def drop_obsolete_models() -> str:
    """Returns a sql command to drop obsolete objects"""
    con = snowflake_connection("dbt")
    cur = con.cursor()

    try:
        model_exceptions = set(
            Variable.get("OBSOLETE_MODELS_EXCEPTIONS", "").split(",")
        )
        # remove potential spaces from the obsolete models
        model_exceptions = set(map(lambda f: f.strip(), model_exceptions))
        models = dbt_models()
        objs = snowflake_objs(cur)

        old_models = [
            obj
            for obj in objs
            if obj[0].lower() not in models and obj[4].lower() not in model_exceptions
        ]
        if not old_models:
            return "No obsolete objects!"

        msg = "Dropped:\n"
        for model in old_models:
            msg += f"{model[0]}\n"

            cur.execute(
                "drop {obj} if exists {db}.{schema}.{tbl};".format(
                    tbl=model[4],
                    obj=model[1].replace("BASE", ""),
                    db=model[2],
                    schema=model[3],
                )
            )
    finally:
        con.close()

    return msg


def drop_obsolete_pr_dbs() -> str:
    """Drop PR-dbs if they do not have an open PR"""
    open_prs = open_pr_numbers()
    con = snowflake_connection()
    cur = con.cursor()
    dropped = list()

    try:
        for db in db_generator(cur):
            if not re.match(r"PR[0-9]+_", db):
                continue

            for exceptions in DB_EXCEPTIONS.split(","):
                if exceptions.lower() in db.lower() or db.lower() in exceptions.lower():
                    continue

            db_pr = db.split("_")[0]
            if int(db_pr.replace("PR", "")) not in open_prs:
                try:
                    con.cursor().execute(
                        f"grant ownership on database {db} "
                        f"to role cloner revoke current grants "
                    )
                except Exception as e:
                    logging.info(e)
                    continue
                cur.execute(f"drop database {db};")
                dropped.append(db)
    finally:
        con.close()

    return "Dropped dbs:\n" + "\n".join(dropped)


drop_obsolete_tables = PythonOperator(
    task_id="drop_obsolete_objects", dag=dag, python_callable=drop_obsolete_models
)

drop_obsolete_databases = PythonOperator(
    task_id="drop_obsolete_databases", dag=dag, python_callable=drop_obsolete_pr_dbs
)

# create_clone_databases = PythonOperator(
#     task_id="create_clone_databases", dag=dag, python_callable=clone_db_generator
# )

set_vars = """
    set db = '{db}';
    set prefix = '{prefix}';
    set dev_env = $prefix || $db;
"""

dev_sql = """
    use role cloner;
    use warehouse dev;
    create or replace database IDENTIFIER($dev_env) clone IDENTIFIER($db);
"""

dev_stage = """
    set api_schema = $dev_env || '.api';
    use role cloner;
    use warehouse dev;
    create database if not exists IDENTIFIER($dev_env);
    grant ownership on database IDENTIFIER($dev_env) to role cloner revoke current grants;
    grant ownership on all schemas in database IDENTIFIER($dev_env) to role cloner revoke current grants;
    create schema if not exists IDENTIFIER($api_schema) clone {db}.api;
"""

developer_grants = """
    grant usage on database IDENTIFIER($dev_env) to role {role};
    grant create schema on database IDENTIFIER($dev_env) to role {role};
    grant ownership on all schemas in database IDENTIFIER($dev_env) to role {role} revoke current grants;
    grant ownership on all tables in database IDENTIFIER($dev_env) to role {role} revoke current grants;
    grant ownership on all views in database IDENTIFIER($dev_env) to role {role} revoke current grants;
    grant ownership on all functions in database IDENTIFIER($dev_env) to role {role} revoke current grants;

    --future grants (to avoid PLATFORM_DEVELOPER conflicts)
    revoke ownership on future schemas in database IDENTIFIER($dev_env) from role {role};
    revoke ownership on future tables in database IDENTIFIER($dev_env) from role {role};
    revoke ownership on future functions in database IDENTIFIER($dev_env) from role {role};
    revoke ownership on future views in database IDENTIFIER($dev_env) from role {role};

    grant ownership on future schemas in database IDENTIFIER($dev_env) to role {role};
    grant ownership on future tables in database IDENTIFIER($dev_env) to role {role};
    grant ownership on future functions in database IDENTIFIER($dev_env) to role {role};
    grant ownership on future views in database IDENTIFIER($dev_env) to role {role};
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
# TODO: Remove these permissions once the sales commissions on Deel admin panel integration is done.
deel_admin_panel_role_grants = """
    grant usage on database dev_analytics to role deel_admin_panel_integration;
    grant usage on schema DEV_ANALYTICS.dbt_commissions to role deel_admin_panel_integration;
    grant select, delete, update, insert on all tables in schema DEV_ANALYTICS.dbt_commissions
    to role deel_admin_panel_integration;

    grant select, delete, update, insert on future tables in schema DEV_ANALYTICS.dbt_commissions
    to role deel_admin_panel_integration
"""
db_tasks = []
drop_obsolete_tables
for db in DBS.split(","):
    role = "developer"
    if db.lower() == "raw":
        sql = set_vars + dev_stage + developer_grants + reporter_grants
    elif db.lower() == "people_analytics":
        role = "people_analytics_developer"
        sql = set_vars + dev_sql + developer_grants
    else:
        sql = set_vars + dev_sql + developer_grants + reporter_grants
    db_tasks.append(
        SnowflakeOperator(
            task_id="refresh_dev_" + db,
            dag=dag,
            snowflake_conn_id="snowflake_conn",
            sql=sql.format(db=db, prefix="dev_", role=role),
        )
    )


grant_admin_panel = SnowflakeOperator(
    task_id="deel_admin_panel_role_grants",
    dag=dag,
    sql=deel_admin_panel_role_grants,
    snowflake_conn_id="snowflake_conn",
)
drop_obsolete_tables >> db_tasks >> grant_admin_panel

refresh_ext_tables = PythonOperator.partial(
    dag=dag,
    task_id="refresh_external_tables",
    python_callable=refresh_external_tables,
).expand(
    op_args=[[table] for table in EXTERNAL_TABLES]
)  # The input has to be a list of lists.

refresh_ext_tables
SQLTestOperator(dag=dag, task_id="data_quality_tests", test_folders="daily")

# SQLTestOperator(
#     dag=dag,
#     task_id="growth_campaign_tests",
#     test_folders="growth",
#     message_type="text",
#     msg_header="Campaigns which {filename}\n As of {date}",
#     slack_conn="slack_growth_campaign_notifications_conn",
# )

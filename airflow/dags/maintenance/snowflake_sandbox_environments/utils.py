from airflow.models import Variable
from deel_custom_packages.utils.snowflake_utils import execute_query
import logging
import json
import time
import os


log = logging.getLogger("airflow.task")


def get_individual_dev_environment_prefixes(db_list: list, **ti):
    """
    fetches a list of prefixes for each user
    who need an individual dev env.
    """
    var = {"prefixes": [], "databases": [], "manual_config": False}
    config = ti["params"]
    if config["prefixes"] and config["databases"]:
        var["prefixes"] = config["prefixes"]
        var["databases"] = config["databases"]
        var["manual_config"] = True
        log.info(
            f'I got the manually  passed configs, {config["prefixes"]}, {config["databases"]}'
        )
    else:
        raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
        log.info("DB: " + raw_db)
        sql = f"""
                select coalesce(env.preferred_db_prefix, env.first_name||left(env.last_name,1)) as prefix
                from {raw_db}.DATA_TEAM.SANDBOX_ENVIRONMENTS as env
                where env.refresh_overnight
               """
        res = execute_query(query=sql, returns_results=True)
        log.info(f"DB_LIST: {db_list}")
        var["prefixes"] = [row["PREFIX"].strip() for row in res]
        var["databases"] = db_list

    Variable.set("sandbox_env_config", var, serialize_json=True)
    log.info(f"New Variable value: {json.dumps(var)}")
    log.info("sleeping for 45 seconds to allow the DAG to refresh...")
    time.sleep(45)


def generate_dev_environment(prefix: str, db: str, manual_config: bool = False):
    """
    generates an individual dev environment aka sandbox env
    """
    original_prefix = prefix.lower()
    prefix = original_prefix.removeprefix("sand_").rstrip("_")
    prefix = "dev_" if prefix == "dev" else f"sand_{prefix}_"
    role = (
        "people_analytics_developer"
        if db.lower() == "people_analytics"
        else "developer"
    )
    # Setting the name of the sandbox db to be 'SAND_<developer_name>_<DB>'.
    dev_env_name = f"{prefix}{db}"
    log.info(f"Generating {dev_env_name} by cloning {db} DB...")

    set_vars = f"""
        set db = '{db}';
        set dev_env = '{dev_env_name}';
    """

    clone_sql = """
        use role cloner;
        use warehouse dev;
        drop database if exists IDENTIFIER($dev_env);
        create database if not exists IDENTIFIER($dev_env) clone IDENTIFIER($db);
    """

    developer_grants = f"""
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
        grant usage on database IDENTIFIER($dev_env) to role {role};

        grant usage on all schemas in database IDENTIFIER($dev_env) to role {role};
        grant select on all tables in database IDENTIFIER($dev_env) to role {role};
        grant select on all views in database IDENTIFIER($dev_env) to role {role};

        -- future grants
        grant usage on future schemas in database IDENTIFIER($dev_env) to role {role};
        grant select on future tables in database IDENTIFIER($dev_env) to role {role};
        grant select on future views in database IDENTIFIER($dev_env) to role {role};
    """

    dev_stage = f"""
        set api_schema = $dev_env || '.api';
        use role cloner;
        use warehouse dev;
        create database if not exists IDENTIFIER($dev_env);
        grant ownership on database IDENTIFIER($dev_env) to role cloner revoke current grants;
        grant ownership on all schemas in database IDENTIFIER($dev_env) to role cloner revoke current grants;
        create schema if not exists IDENTIFIER($api_schema) clone {db}.api;
    """

    # TODO: Remove these permissions once the sales commissions on Deel admin panel integration is done.
    deel_admin_panel_role_grants = """
        grant usage on database dev_analytics to role deel_admin_panel_integration;
        grant usage on schema DEV_ANALYTICS.dbt_commissions to role deel_admin_panel_integration;
        grant select, delete, update, insert on all tables in schema DEV_ANALYTICS.dbt_commissions
        to role deel_admin_panel_integration;

        grant select, delete, update, insert on future tables in schema DEV_ANALYTICS.dbt_commissions
        to role deel_admin_panel_integration;

        -- future grants at schema level take precedence over future grants at DB level
        grant select  on future tables in schema DEV_ANALYTICS.dbt_commissions
        to role REPORTER;
    """

    people_analytics_qry = """
        select distinct lower(coalesce(env.preferred_db_prefix, env.first_name||left(env.last_name,1))) as prefix
        from snowflake.account_usage.grants_to_users as grt
            inner join snowflake.account_usage.users as u on u.name = grt.grantee_name
            inner join raw.data_team.sandbox_environments as env on lower(u.login_name) = env.email
        where grt.deleted_on is null
        and not u.disabled
        and u.deleted_on is null
        and role ilike 'people_analytics%'
        and env.refresh_overnight
    """
    people_analytics_qry_res = execute_query(
        query=people_analytics_qry, returns_results=True
    )
    people_analytics_devs = [
        row["PREFIX"].strip().lower() for row in people_analytics_qry_res
    ]

    # TODO: Review this, Reporter has permisisons on all DEV_ dbs. Should this happen?
    sql = set_vars
    if db.lower() == "raw" and original_prefix == "dev":
        sql += dev_stage + developer_grants
    elif db.lower() in ("transformation", "outbound_integrations", "data_science", "customer_analytics_reporting"):
        sql += clone_sql + developer_grants
    # granting select on all tables for the people_analytics_reader for access from Looker.
    elif db.lower() == "people_analytics":
        sql += (
            clone_sql
            + developer_grants
            + reporter_grants.format(role="PEOPLE_ANALYTICS_READER")
        )
    elif db.lower() == "analytics":
        sql += (
            clone_sql
            + developer_grants
            + reporter_grants.format(role="REPORTER")
            + deel_admin_panel_role_grants
        )

    query_list = [query for query in sql.split(";") if query]

    if manual_config and original_prefix == "dev":
        log.info("Config passed manually, skipping recreating DEV environment")
    elif (
        original_prefix != "dev"
        and original_prefix not in people_analytics_devs
        and db.lower() == "people_analytics"
    ):
        log.info(
            f"{original_prefix} is not a people analytics developer. Skipping people analytics dev environment..."
        )
    else:
        return execute_query(query=query_list)

    return

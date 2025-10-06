import json
import logging
import os
import time
import yaml
from airflow.models import Variable
from urllib.parse import urlparse
from deel_custom_packages.utils.snowflake_utils import execute_query


log = logging.getLogger("airflow.task")


def read_yaml_file(file_path):
    with open(file_path, "r") as file:
        data = yaml.safe_load(file)
    return data


def generate_grant_sql(object_name, role, privilege="SELECT", object_type="TABLE"):

    sql = f"GRANT {privilege} ON {object_type} {object_name} TO ROLE {role};"
    return sql


def generate_sql_grants_from_config(dev_env_name, yaml_config):
    """
    Generates SQL statements to grant roles on tables defined in a YAML configuration file.
    Args:
        yaml_config (str): Path to the YAML configuration file.
    Returns:
        list: A list of SQL statements for granting roles.
    """
    log.info(f"Generating SQL grants from config: {yaml_config}")
    data = read_yaml_file(yaml_config)
    sql_statements = []
    for schema in data.get("schemas", []):
        schema_name = schema.get("schema_name")
        for table in schema.get("tables", []):
            table_name = table.get("table_name")
            roles = table.get("roles", [])

            if table_name and roles:
                for role in roles:
                    object_name = f"{dev_env_name}.{schema_name}.{table_name}"
                    sql_statements.append(generate_grant_sql(object_name, role))
            else:
                log.info(f"Skipping table {table_name} due to missing name or roles.")

    return sql_statements


def re_create_stages(destination_db, all_stages):
    """
    Generate SQL statements to re-create Prod stages in the development db and update the stages
    to point to its corresponding url, in the dev s3 buckets.

    Parameters:
        destination_db (str): The destination database to create the stages in.
        all_stages (List[Dict[str, str]]): List of dictionaries containing information about the stages to be re-created
            Each dictionary should have the following keys:
                - STAGE_CATALOG
                - STAGE_SCHEMA
                - STAGE_NAME
                - STAGE_URL

    Returns:
        List[str]: List of SQL statements to re-create the stages in the destination db.
    """
    log.info("Generating Stage re-creation scripts.")
    clone_sql = "CREATE OR REPLACE STAGE {dev_stage_name} CLONE {source_stage};"
    alter_stage_sql = "alter stage {dev_stage_name} set storage_integration = S3_DEEL_DATA_INTEG_DEV, url = '{url}';"
    all_sql = []
    for stage in all_stages:
        source_stage = ".".join(
            [stage["STAGE_CATALOG"], stage["STAGE_SCHEMA"], stage["STAGE_NAME"]]
        )
        dev_stage_name = ".".join(
            [destination_db, stage["STAGE_SCHEMA"], stage["STAGE_NAME"]]
        )
        url = stage["STAGE_URL"].replace(
            urlparse(stage["STAGE_URL"]).netloc,
            urlparse(stage["STAGE_URL"]).netloc + "-dev",
        )
        all_sql.append(
            clone_sql.format(dev_stage_name=dev_stage_name, source_stage=source_stage)
        )
        all_sql.append(alter_stage_sql.format(dev_stage_name=dev_stage_name, url=url))

    return all_sql


def get_revoke_statement(schema_name: str, object_type: str, role_name: str) -> str:
    """
    Generate a revoke statement for future grants on a specific schema and object type.
    """
    if object_type.lower() not in ["table", "view"]:
        raise ValueError(f"Unsupported object type: {object_type}. Supported types are 'table' and 'view'.")

    object_type_plural = object_type.upper() + "S"
    return f"""REVOKE ALL PRIVILEGES ON FUTURE {object_type_plural} IN SCHEMA {schema_name} FROM ROLE {role_name};"""


def get_all_schemas_in_db(db_name: str) -> list:
    """
    Retrieve all schemas in a given database.
    """
    sql = f"""
    SELECT CONCAT_WS('.', catalog_name, schema_name) AS full_schema_name
    FROM {db_name}.information_schema.schemata
    WHERE catalog_name = '{db_name}'
    """
    return [
        schema["FULL_SCHEMA_NAME"]
        for schema in execute_query(sql, returns_results=True)
    ]


def get_revoke_future_grants_on_schemas_sql(db_name: str):
    """
    Generate revoke statements for all schemas in a given database.
    """
    prod_db = db_name.upper().replace("DEV_", "")
    schemas = get_all_schemas_in_db(prod_db)
    revoke_statements = []

    for schema in schemas:
        # we get the schemas from prod db, but we revoke on the dev db.
        dev_schema = schema.upper().replace(prod_db, db_name)
        future_grants = execute_query(
            f"SHOW FUTURE GRANTS IN SCHEMA {schema}", returns_results=True
        )
        if future_grants:
            revoke_statements += [
                get_revoke_statement(
                    dev_schema, grant["grant_on"], grant["grantee_name"]
                )
                for grant in future_grants
                if grant["grant_on"] in ["TABLE", "VIEW"]
            ]

    return revoke_statements


def create_dev_stages(db, destination_db=None):
    """
    Generate the necessary SQL statements to create the Prod stages in the specified dev database.

    Parameters:
        db (str): The source database to create the stages in.
        destination_db (str, optional): The destination database to create the stages in.
            If not specified, will be 'dev_' + db.

    Returns:
        str: The SQL statements to create the stages in the destination db.
    """
    if not destination_db:
        destination_db = "dev_" + db

    # dev_db = "dev_raw"
    sql = f"""select STAGE_CATALOG, STAGE_SCHEMA,STAGE_NAME,STAGE_URL, STORAGE_INTEGRATION
    from snowflake.account_usage.stages
    where deleted is null
    and storage_integration = 'S3_DEEL_DATA_INTEG'
    and lower(stage_catalog) = '{db}'
    """
    all_stages = execute_query(sql, returns_results=True)
    if not all_stages:
        log.info("No stages to re-create.")
        return ""

    schemas = {
        f"CREATE SCHEMA IF NOT EXISTS {destination_db}.{schema['STAGE_SCHEMA']};"
        for schema in all_stages
    }
    final_sql = "\n".join(schemas)
    stages_sql = re_create_stages(
        destination_db=destination_db,
        all_stages=all_stages,
    )
    return final_sql + "\n" + "\n".join(stages_sql)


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

    revoke_future_grants_on_schemas_sql = ""

    if not dev_env_name.lower().startswith("sand_"):
        revoke_future_grants_on_schemas_sql = "\n".join(get_revoke_future_grants_on_schemas_sql(dev_env_name))

    clone_sql = f"""
        use role cloner;
        use warehouse dev;
        drop database if exists IDENTIFIER($dev_env);
        create database if not exists IDENTIFIER($dev_env) clone IDENTIFIER($db);
        {revoke_future_grants_on_schemas_sql}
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

    # Platform developer should be the owner of every stage.
    # No need to add create stage for now as it developer owns the schemas.
    stage_grants = """
        grant ownership on all stages in database IDENTIFIER($dev_env) to role PLATFORM_DEVELOPER revoke current grants;
        grant usage on all stages in database IDENTIFIER($dev_env) to role DEV_AIRFLOW_ROLE;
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
        grant ownership on all stages in database IDENTIFIER($dev_env) to role cloner revoke current grants;
        create schema if not exists IDENTIFIER($api_schema) clone {db}.api;
    """

    # TODO: Remove these permissions once the sales commissions on Deel admin panel integration is done.
    deel_admin_panel_role_grants = """
        grant usage on database dev_analytics to role deel_admin_panel_integration;
        grant usage on schema DEV_ANALYTICS.rpt_commissions to role deel_admin_panel_integration;
        grant select, delete, update, insert on all tables in schema DEV_ANALYTICS.rpt_commissions
        to role deel_admin_panel_integration;

        grant select, delete, update, insert on future tables in schema DEV_ANALYTICS.rpt_commissions
        to role deel_admin_panel_integration;

        -- future grants at schema level take precedence over future grants at DB level
        grant select  on future tables in schema DEV_ANALYTICS.rpt_commissions
        to role REPORTER;
    """

    schema_developer_grants = """
        -- grants to a developer role for a specific schema
        GRANT USAGE ON DATABASE {database} TO ROLE {role};
        GRANT OWNERSHIP ON SCHEMA {database}.{schema} TO ROLE {role} REVOKE CURRENT GRANTS;
        GRANT OWNERSHIP ON ALL TABLES IN SCHEMA {database}.{schema} TO ROLE {role} REVOKE CURRENT GRANTS;
        GRANT OWNERSHIP ON ALL VIEWS IN SCHEMA {database}.{schema} TO ROLE {role} REVOKE CURRENT GRANTS;
        GRANT OWNERSHIP ON ALL FUNCTIONS IN SCHEMA {database}.{schema} TO ROLE {role} REVOKE CURRENT GRANTS;
        GRANT OWNERSHIP ON FUTURE TABLES IN SCHEMA {database}.{schema} TO ROLE {role} REVOKE CURRENT GRANTS;
        GRANT OWNERSHIP ON FUTURE VIEWS IN SCHEMA {database}.{schema} TO ROLE {role} REVOKE CURRENT GRANTS;
        GRANT OWNERSHIP ON FUTURE FUNCTIONS IN SCHEMA {database}.{schema} TO ROLE {role} REVOKE CURRENT GRANTS;
    """

    schema_developer_grants_no_ownership = """
        -- grants to a developer role for a specific schema
        GRANT USAGE ON DATABASE {database} TO ROLE {role};
        GRANT USAGE ON SCHEMA {database}.{schema} TO ROLE {role};
        GRANT ALL ON ALL TABLES IN SCHEMA {database}.{schema} TO ROLE {role};
        GRANT ALL ON ALL VIEWS IN SCHEMA {database}.{schema} TO ROLE {role};
        GRANT ALL ON ALL FUNCTIONS IN SCHEMA {database}.{schema} TO ROLE {role};
        GRANT ALL ON FUTURE TABLES IN SCHEMA {database}.{schema} TO ROLE {role};
        GRANT ALL ON FUTURE VIEWS IN SCHEMA {database}.{schema} TO ROLE {role};
        GRANT ALL ON FUTURE FUNCTIONS IN SCHEMA {database}.{schema} TO ROLE {role};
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
        and role not ilike 'PEOPLE_ANALYTICS_SHARED_DATA_TEAM'
        and env.refresh_overnight
    """
    people_analytics_qry_res = execute_query(
        query=people_analytics_qry, returns_results=True
    )
    people_analytics_devs = [
        row["PREFIX"].strip().lower() for row in people_analytics_qry_res
    ]

    sql = set_vars
    if db.lower() == "raw" and original_prefix == "dev":
        stages_creation_script = create_dev_stages(db, destination_db=dev_env_name)
        sql += dev_stage + stages_creation_script + developer_grants + stage_grants
    elif db.lower() in (
        "transformation",
        "outbound_integrations",
        "data_science",
        "customer_analytics_reporting",
    ):
        sql += clone_sql + developer_grants

        # TODO: Remove the below privileges once the sales commissions on Deel admin panel integration is done.
        # temp fix remove once we remove future grants for deel_admin_panel. This role has permissions at
        # the schema level, which will take precedence over future grants at DB level.

        if db.lower() == "outbound_integrations" and original_prefix == "dev":
            sql += """
               grant ownership on all tables in schema dev_outbound_integrations.dbt_deel_admin_panel to role developer;
               grant ownership on future tables in schema dev_outbound_integrations.dbt_deel_admin_panel
               to role developer;
            """

        if db.lower() == "customer_analytics_reporting" and original_prefix == "dev":
            analytics_reader_roles = [
                "dev_deel_analytics_application_reader",
                "customer_analytics_developer",
            ]

            role_grants = []
            for role in analytics_reader_roles:
                role_grants.append(
                    f"""
                grant usage on database dev_customer_analytics_reporting to role {role};
                grant usage on all schemas in database dev_customer_analytics_reporting to role {role};
                grant select on all tables in database dev_customer_analytics_reporting to role {role};
                grant select on all dynamic tables in database dev_customer_analytics_reporting to role {role};
                grant select on all views in database dev_customer_analytics_reporting to role {role};
                grant select on future tables in database dev_customer_analytics_reporting to role {role};
                grant select on future dynamic tables in database dev_customer_analytics_reporting to role {role};
                grant select on future views in database dev_customer_analytics_reporting to role {role};
                grant usage on future schemas in database dev_customer_analytics_reporting to role {role};
                """
                )

            sql += "".join(role_grants)

    # granting select on all tables for the people_analytics_reader for access from Looker.
    elif db.lower() == "people_analytics":
        people_analytics_yaml = os.path.join(
            os.path.dirname(os.path.abspath(__file__)),
            "people_analytics_shared_schema_map.yaml",
        )
        sql_shared_schema = "\n".join(
            generate_sql_grants_from_config(dev_env_name, people_analytics_yaml)
        )

        sql += (
            clone_sql
            + developer_grants
            + schema_developer_grants.format(
                database=dev_env_name,
                schema="DBT_SALES_COMMISSIONS",
                role="PEOPLE_ANALYTICS_SALES_DEVELOPER",
            )
            + schema_developer_grants.format(
                database=dev_env_name,
                schema="DBT_SHARED",
                role="PEOPLE_ANALYTICS_SALES_DEVELOPER",
            )
            + schema_developer_grants.format(
                database=dev_env_name,
                schema="DBT_OPS",
                role="PEOPLE_ANALYTICS_SHARED_DATA_TEAM",
            )
            + schema_developer_grants_no_ownership.format(
                database=dev_env_name,
                schema="DBT_SHARED",
                role="PEOPLE_ANALYTICS_SHARED_DATA_TEAM",
            )
            + sql_shared_schema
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

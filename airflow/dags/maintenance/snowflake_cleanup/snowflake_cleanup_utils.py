import logging
import json
from copy import deepcopy
from datetime import date, timedelta, datetime
import re
import os
from snowflake.connector import DictCursor
from snowflake.connector.errors import ProgrammingError
from deel_custom_packages.utils.aws_utils import S3Interface
from airflow.providers.amazon.aws.hooks.s3 import S3Hook
from deel_custom_packages.utils.snowflake_utils import snowflake_connection
from deel_custom_packages.utils.slack_utils import slack

from airflow.models import Variable

TABLES_CONFIG = {
    "metadata": False,
    "nodes": True,
    "sources": True,
    "macros": True,
    "docs": True,
    "exposures": True,
    "groups": True,
    "selectors": True,
    "disabled": False,
    "parent_map": True,
    "child_map": True,
    "group_map": True,
}

RAW_DB = os.getenv("SNOWFLAKE_RAW_DB", "DEV_RAW")
ANALYTICS_DB = os.getenv("SNOWFLAKE_ANALYTICS_DB", "DEV_ANALYTICS")

OBSOLETE_TABLES = """
with cte_latest_invocation as (select distinct invocation_id
                               from {raw_db}.dbt_manifest.metadata
                               where run_timestamp = (select max(run_timestamp)
                                                      from {raw_db}.dbt_manifest.metadata)),
     cte_disabled as (select distinct *
                      from {raw_db}.dbt_manifest.disabled
                      where invocation_id = (select invocation_id
                                             from cte_latest_invocation)),
     cte_dbt_nodes as (select *
                       from {raw_db}.dbt_manifest.nodes a
                       where lower(a.DATABASE) in (
                                            {databases}
                           )
                         and a.RESOURCE_TYPE in ('model', 'snapshot', 'seed')
                         and invocation_id = (select invocation_id
                                              from cte_latest_invocation)),
     cte_db_snapshot as (select *
                         from {raw_db}.snowflake_monitoring.snowflake_tables
                         where lower(TABLE_CATALOG) in (
                                                 {databases}
                             )
                           and TABLE_OWNER = 'TRANSFORMER')
select a.*, b.NAME as dbt_model_name
from cte_db_snapshot a
         left join cte_dbt_nodes b on a.TABLE_CATALOG ilike b.DATABASE
    and a.TABLE_SCHEMA ilike b.SCHEMA
    and (a.TABLE_NAME ilike concat(b.NAME, '_SNAPSHOT') or a.TABLE_NAME ilike b.NAME)

         left join cte_disabled c on a.TABLE_NAME ilike c.NAME
where b.NAME is null
  and c.NAME is null
  ;
"""

create_schema = """
create schema if not exists {archive_db}.{target_schema};
"""

backup_table = """
create {transient} table if not exists {archive_db}.{target_schema}.{table_name}_{current_date}_{expirydate}
clone {database}.{schema}.{table_name};
"""

role_selection = """
use role monitoring;
use warehouse monitoring;
"""

drop_table = """drop table if exists {database}.{schema}.{table_name};"""
drop_view = """drop view if exists {database}.{schema}.{view_name};"""

DROPPED_OBJ_SLACK_ALERT_TEMPLATE = """
:fire: *{total_dropped} Obsolete Objects Dropped from Snowflake* :fire:
*Object List:*
```{dropped_objects}```
"""


def read_sql_file(file_name: str):
    """
    Reads a SQL file and returns its content as a string.
    """
    filepath = os.path.join(os.path.dirname(__file__), "sql", file_name)
    with open(filepath, "r") as file:
        return file.read()


def get_columns_list(data: dict):
    columns = set()
    for table, value in data.items():
        for column in value.keys():
            columns.add(column)
    return columns


def parse_json_file(data: dict, table_name: str, invocation_id: str):
    parsed_json = []
    if table_name in ["parent_map", "child_map", "group_map"]:
        for key, value in data.items():
            for val in value:
                temp_dict = {}
                temp_dict["json_key"] = deepcopy(key)
                temp_dict["value"] = deepcopy(val)
                temp_dict["invocation_id"] = invocation_id
                parsed_json.append(deepcopy(temp_dict))
    elif table_name in ["disabled"]:
        for key, value in data.items():
            for val in value:
                temp_dict = {}
                temp_dict["json_key"] = deepcopy(key)
                for k2, v2 in val.items():
                    temp_dict[k2] = deepcopy(v2)
                    temp_dict["invocation_id"] = invocation_id
                parsed_json.append(deepcopy(temp_dict))

    elif TABLES_CONFIG[table_name] is True:
        for key, value in data.items():
            temp_dict = {}
            for k2, v2 in value.items():
                temp_dict[k2] = deepcopy(v2)
            temp_dict["json_key"] = deepcopy(key)
            temp_dict["invocation_id"] = invocation_id
            parsed_json.append(deepcopy(temp_dict))

    else:
        parsed_json = [data]
    jsonl_data = "\n".join(json.dumps(obj) for obj in parsed_json)

    return jsonl_data


log = logging.getLogger("airflow.task")


def parse_manifest():
    s3_hook = S3Interface()
    s3_path = "airflow/dags/dbt/target"
    target_path = "staging/manifest/"
    file_name = "manifest.json"
    bucket_name = Variable.get("s3_bucket", None)

    file_content = s3_hook.read(folder_name=s3_path, file_name=file_name)
    json_data = json.loads(file_content)
    log.info("Manifest Downloaded")
    invocation_id = json_data["metadata"]["invocation_id"]
    hook = S3Hook()
    jsonl_dict = {}
    for key, value in json_data.items():
        if key in TABLES_CONFIG:
            log.info(f"Processing Table: {key}")
            jsonl_dict[key] = parse_json_file(value, key, invocation_id)
            log.info(f"Uploading File: {key}")
            hook.load_string(
                jsonl_dict[key], target_path + key + ".json", bucket_name, True
            )


def run_multiple_queries(conn, queries):
    for query in queries.split(";"):
        conn.cursor().execute(query)


def obsolete_objects_cleanup(
    databases="'TRANSFORMATION', 'ANALYTICS', 'OUTBOUND_INTEGRATIONS'",
    obsolete_models_exceptions=None,
    obsolete_snowflake_tables_exceptions=None,
    context=None,
    ttl=30,
    make_permanent_backup=False,
    max_objects_removal=20,
):
    model_exceptions = set(map(lambda f: f.strip().lower(), obsolete_models_exceptions))

    sql_query = OBSOLETE_TABLES.format(databases=databases.lower(), raw_db=RAW_DB)
    archive_db = "snowflake_archive"
    results = []
    objects_to_drop = []
    with snowflake_connection() as conn:
        cursor = conn.cursor()
        log.info(role_selection)
        run_multiple_queries(conn, role_selection)
        log.info(sql_query)
        results = cursor.execute(sql_query).fetchall()

        removed_objects = 0

        for row in results:
            drop_table_sql = ""
            database, schema, table, table_type, transient = (
                row[0],
                row[1],
                row[2],
                row[4],
                row[5],
            )
            if (
                table.lower() in model_exceptions
            ):  # skip if dbt model name is in exceptions
                continue
            if (
                database.lower() in obsolete_snowflake_tables_exceptions
                and schema.lower() in obsolete_snowflake_tables_exceptions[database]
                and table.lower()
                in obsolete_snowflake_tables_exceptions[database][schema]
            ):  # skip if complete table name is in exceptions
                continue
            sql_query = create_schema.format(
                archive_db=archive_db, target_schema=database + "_" + schema
            )
            logging.info(sql_query)
            cursor.execute(sql_query)
            current_date = date.today()
            expiry_date = current_date + timedelta(days=ttl)
            formatted_date = current_date.strftime("%Y%m%d")
            formatted_expiry_date = (
                "BACKUP" if make_permanent_backup else expiry_date.strftime("%Y%m%d")
            )

            if table_type == "VIEW":
                drop_table_sql = drop_view.format(
                    database=database,
                    schema=schema,
                    view_name=table,
                )
            else:
                backup_sql = backup_table.format(
                    archive_db=archive_db,
                    target_schema=database + "_" + schema,
                    table_name=table,
                    database=database,
                    schema=schema,
                    current_date=formatted_date,
                    expirydate=formatted_expiry_date,
                    transient="transient" if transient == "YES" else "",
                )

                logging.info(backup_sql)
                cursor.execute(backup_sql)
                drop_table_sql = drop_table.format(
                    database=database,
                    schema=schema,
                    table_name=table,
                )

            objects_to_drop.append(
                {"object": database + "." + schema + "." + table, "type": table_type}
            )
            logging.info(drop_table_sql)
            cursor.execute(drop_table_sql)
            removed_objects += 1
            if removed_objects > max_objects_removal:
                break
        logging.info(objects_to_drop)
        slack_message = DROPPED_OBJ_SLACK_ALERT_TEMPLATE.format(
            total_dropped=removed_objects,
            dropped_objects="\n".join(
                [f"{obj['object']} - {obj['type']}" for obj in objects_to_drop]
            ),
        )

        slack.send_message(
            message=slack_message,
            context=context,
        )

        tables_obj = [obj for obj in objects_to_drop if obj["type"] == "BASE TABLE"]
        logging.info(tables_obj)
        return objects_to_drop


def find_broken_views_across_databases(role, warehouse, databases):
    """
    Function to find broken views in multiple Snowflake databases.

    Parameters:
    - role: Role to use on sf
    - warehouse: warehouse to use on sf
    - databases: List of Snowflake databases to search for broken views

    Returns:
    - Dictionary containing the database names and the corresponding list of broken views
    """

    broken_views = {}
    # Establish a Snowflake connection
    with snowflake_connection() as conn:
        cursor = conn.cursor()
        try:
            conn.cursor().execute(f"USE ROLE {role}")
            conn.cursor().execute(f"USE warehouse {warehouse}")
            for database in databases:
                # Step 1: Switch to the database

                conn.cursor().execute(f"USE DATABASE {database}")

                print(f"Checking views in database: {database}")

                # Step 2: Retrieve all views in the specified schema for the current database
                cursor.execute(
                    """
                    SELECT table_name , table_schema
                    FROM information_schema.views
                    WHERE upper(table_schema) not in ('INFORMATION_SCHEMA')
                """
                )

                views = cursor.fetchall()

                # Step 3: Try to run a simple query on each view to check for validity
                broken_views_in_database = []
                for view in views:
                    view_name = view[0]
                    schema_name = view[1]

                    try:
                        # Attempt to run a simple query on the view to check if it's working
                        cursor.execute(
                            f"SELECT 1 FROM {schema_name}.{view_name} LIMIT 1"
                        )
                    except ProgrammingError as e:
                        # If there is a programming error, the view is likely broken
                        print(
                            f"Broken view: {view_name} in database {database} - Error: {e}"
                        )
                        broken_views_in_database.append(
                            database + "." + schema_name + "." + view_name
                        )

                # Step 4: Add broken views from this database to the dictionary
                if broken_views_in_database:
                    broken_views[database] = broken_views_in_database

        except ProgrammingError as e:
            print(f"Failed to retrieve views in database {database}. Error: {e}")

        finally:
            # Close the cursor and connection
            cursor.close()
            conn.close()

    return broken_views


def find_empty_schemas_across_databases(role, warehouse, databases):
    """
    Function to find empty schemas across multiple Snowflake databases.

    Parameters:
    - role: Snowflake role to use
    - warehouse: Snowflake warehouse to use
    - databases: List of Snowflake databases to search for empty schemas

    Returns:
    - Dictionary containing the database names and the corresponding list of empty schemas
    """

    empty_schemas = []

    # Generate string of databases for SQL query
    clean_up_databases = "'" + "','".join(databases).upper() + "'"

    #  Create a temp table to hold all schema objects
    all_objects_query = read_sql_file("create_all_schema_objects_temp_tbl.sql").format(
        analytics_db=ANALYTICS_DB,
        clean_up_databases=clean_up_databases
    )
    find_empty_schemas_sql = read_sql_file(
        "find_empty_schemas.sql"
    )
    # Establish a Snowflake connection
    with snowflake_connection() as conn:

        cursor = conn.cursor(DictCursor)

        conn.cursor().execute(f"USE ROLE {role}")
        conn.cursor().execute(f"USE warehouse {warehouse}")
        conn.cursor().execute(all_objects_query)

        try:
            for database in databases:
                # Step 1: Switch to the database
                conn.cursor().execute(f"USE DATABASE {database}")

                log.info(f"Checking schemas in database: {database}...")

                # Step 2: Get all empty schemas in the current database
                db_empty_schemas = cursor.execute(find_empty_schemas_sql.format(
                    db=database,
                    analytics_db=ANALYTICS_DB
                )).fetchall()
                empty_schemas += [f"{row['FULL_SCHEMA_NAME']}" for row in db_empty_schemas]

                log.info(f"Found {len(db_empty_schemas)} empty schemas in database {database}.")

        except ProgrammingError as e:
            log.info(f"Failed to retrieve schemas in database {database}.")
            raise e

        finally:
            # Close the cursor and connection
            cursor.close()
            conn.close()

    return empty_schemas


def get_expired_schemas(role, warehouse, databases):
    """
    Function to get expired schemas in Snowflake where the schema name contains an expiry date
    and the expiry date has passed.

    Parameters:
    - role: Snowflake role to use
    - warehouse: Snowflake warehouse to use
    - databases: List of Snowflake databases to query schemas
    """
    expired_schemas = []
    # Establish a Snowflake connection
    with snowflake_connection() as conn:
        cursor = conn.cursor(DictCursor)

        conn.cursor().execute(f"USE ROLE {role}")
        conn.cursor().execute(f"USE warehouse {warehouse}")

        try:
            for database in databases:
                # Retrieve all expired empty schemas in the specified database.
                db_expired_schemas = cursor.execute(
                    f"""
                    SELECT concat_ws('.', catalog_name, schema_name) as full_schema_name
                    FROM {database}.information_schema.schemata
                    WHERE schema_name ilike '%__empty_drop_on_%'
                    AND regexp_substr(schema_name, '\\\\d{{8}}$') <= TO_CHAR(CURRENT_DATE(), 'YYYYMMDD')
                """
                ).fetchall()

                expired_schemas += [schema["FULL_SCHEMA_NAME"] for schema in db_expired_schemas]

        except ProgrammingError as e:
            log.info("Error while querying schemas:")
            raise e

        finally:
            cursor.close()
            conn.close()

    return expired_schemas


def rename_empty_schemas(role, warehouse, empty_schemas):
    """Function to rename empty schemas in Snowflake.
    Parameters:
    - role: Snowflake role to use
    - warehouse: Snowflake warehouse to use
    - empty_schemas: List of empty schemas to rename
    """
    # Establish a Snowflake connection
    with snowflake_connection() as conn:
        cursor = conn.cursor()

        conn.cursor().execute(f"USE ROLE {role}")
        conn.cursor().execute(f"USE warehouse {warehouse}")

        try:
            for schema in empty_schemas:
                # Step 1: Rename the empty schema
                expiry_date = (date.today() + timedelta(days=7)).strftime('%Y%m%d')
                new_schema_name = f"{schema}__empty_drop_on_{expiry_date}"
                rename_schema_sql = f"ALTER SCHEMA {schema} RENAME TO {new_schema_name}"
                log.info(f"Renaming schema: {schema} to {new_schema_name}")
                cursor.execute(rename_schema_sql)

        except ProgrammingError as e:
            log.info("Error while renaming schemas:")
            raise e

        finally:
            # Close the cursor and connection
            cursor.close()
            conn.close()


def drop_expired_schemas(role, warehouse, databases):
    """
    Function to drop empty schemas in Snowflake where the schema name contains an expiry date
    and the expiry date has passed.

    Parameters:
    - role: Snowflake role to use
    - warehouse: Snowflake warehouse to use
    """
    expired_schemas = get_expired_schemas(role, warehouse, databases)

    with snowflake_connection() as conn:
        cursor = conn.cursor(DictCursor)

        conn.cursor().execute(f"USE ROLE {role}")
        conn.cursor().execute(f"USE warehouse {warehouse}")

        try:
            if len(expired_schemas) == 0:
                log.info("No expired schemas found.")
                return

            # Retrieve all schemas in all databases except INFORMATION_SCHEMA
            for schema in expired_schemas:
                log.info(f"Dropping expired schema: {schema}")
                cursor.execute(f"DROP SCHEMA IF EXISTS {schema}")

            log.info(f"Dropped {len(expired_schemas)} expired schemas.")
            log.info("In case of issues restore it with UNDROP SCHEMA <schema_name> command.")

        except ProgrammingError as e:
            log.info("Error while querying schemas:")
            raise e

        finally:
            cursor.close()
            conn.close()


def drop_expired_tables(role, warehouse, database):
    """
    Function to drop tables in Snowflake where the suffix of the table name contains a date
    and number of days. If the sum of the date and number of days is greater than the current date,
    the table is dropped.

    Parameters:
    - role: Snowflake role to use
    - warehouse: Snowflake warehouse to use
    - database: Snowflake database to query tables
    """
    # Establish a Snowflake connection
    with snowflake_connection() as conn:

        cursor = conn.cursor()

        conn.cursor().execute(f"USE ROLE {role}")
        conn.cursor().execute(f"USE warehouse {warehouse}")
        conn.cursor().execute(f"USE DATABASE {database}")

        # Get current date
        current_date = datetime.now().date()

        # Regular expression to match table suffix pattern (YYYYMMDD)
        table_name_pattern = re.compile(
            r"(\d{8})$"
        )  # Expecting the date to be at the end of the table name

        try:
            # Retrieve all table names in the specified schema
            cursor.execute(
                f"""
                SELECT table_name, table_schema
                FROM {database}.information_schema.tables
                WHERE upper(table_schema) not in ('INFORMATION_SCHEMA')
            """
            )

            tables = cursor.fetchall()

            for table in tables:
                table_name = table[0]
                schema_name = table[1]

                # Match the table name against the pattern for the date suffix (YYYYMMDD)
                match = table_name_pattern.search(table_name)
                if match:
                    date_str = match.group(1)  # Extract the date (YYYYMMDD)

                    table_date = datetime.strptime(date_str, "%Y%m%d").date()

                    # If the table date is less than the current date, drop the table
                    if table_date <= current_date:
                        log.info(f"Dropping table: {table_name}, Table Date: {table_date}")
                        cursor.execute(
                            f"DROP TABLE {database}.{schema_name}.{table_name}"
                        )
                    else:
                        log.info(
                            f"Table {table_name} is not expired. Table Expiry Date: {table_date}"
                        )
                else:
                    log.info(f"Table {table_name} does not match the naming convention.")

        except ProgrammingError as e:
            log.info(f"Error while querying tables: {e}")

        finally:
            # Close the cursor and connection
            cursor.close()
            conn.close()

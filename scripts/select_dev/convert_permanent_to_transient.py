"""
This script modifies Snowflake tables and schemas to set a specific data retention period.
It is designed to convert permanent tables to transient by re-setting the retention time.
"""

import argparse
import logging
import sys
from collections import defaultdict
from orchestration.utils.snowflake_utils import execute_query

logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    stream=sys.stdout
)

GET_TABLES_QUERY = """
SELECT
    table_catalog,
    table_schema,
    table_name,
    table_owner,
    is_transient
FROM {database}.INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA IN ({schemas})
  AND TABLE_TYPE = 'BASE TABLE';
"""


def generate_ddl_statements(schema_list: list[str], retention_time: int) -> tuple[dict, dict]:
    """
    Generates DDL statements for tables and schemas based on the desired retention time.

    Args:
        schema_list: A list of schemas in 'DATABASE.SCHEMA' format.
        retention_time: The target data retention time in days.

    Returns:
        A tuple containing two dictionaries:
        1. DDL statements for tables.
        2. DDL statements for schemas.
    """
    tables_to_modify = defaultdict(dict)
    schemas_by_db = defaultdict(list)
    for fq_schema_name in schema_list:
        try:
            db, schema = fq_schema_name.split('.')
            schemas_by_db[db].append(f"'{schema}'")
        except ValueError:
            logging.warning(f"Skipping invalid schema format: '{fq_schema_name}'. Expected 'DATABASE.SCHEMA'.")
            continue

    for db, schemas in schemas_by_db.items():
        schema_in_clause = ', '.join(schemas)
        query = GET_TABLES_QUERY.format(
            database=db,
            schemas=schema_in_clause,
        )
        logging.info(f"Querying tables for database '{db}' with schemas: {schema_in_clause}")
        tables_list = execute_query(query=query, returns_results=True)

        for table in tables_list:
            if table['IS_TRANSIENT'] == 'YES':
                logging.info(f"Skipping table {table['TABLE_CATALOG']}.{table['TABLE_SCHEMA']}.{table['TABLE_NAME']} "
                             f"as it is already transient.")
                continue

            full_table_name = f"{table['TABLE_CATALOG']}.{table['TABLE_SCHEMA']}.{table['TABLE_NAME']}"
            tmp_table_name = f"{table['TABLE_CATALOG']}.{table['TABLE_SCHEMA']}.TMP_{table['TABLE_NAME']}"
            owner = table['TABLE_OWNER']
            ddl_statements = [f"use role {owner}; ",
                              f"create or replace transient table {tmp_table_name} copy grants as "
                              f"select * from {table['TABLE_CATALOG']}.{table['TABLE_SCHEMA']}."
                              f"\"{table['TABLE_NAME']}\"; ",
                              f"alter table {table['TABLE_CATALOG']}.{table['TABLE_SCHEMA']}.\"{table['TABLE_NAME']}\" "
                              f"swap with {tmp_table_name}; ",
                              f"drop table {tmp_table_name}; "]

            tables_to_modify[full_table_name] = {'owner': owner,
                                                 'ddl_statements': ddl_statements
                                                 }

    schemas_to_modify = {
        schema: f"ALTER SCHEMA {schema} SET DATA_RETENTION_TIME_IN_DAYS = {retention_time};"
        for schema in schema_list if '.' in schema
    }

    return dict(tables_to_modify), schemas_to_modify


def apply_ddl_statements(tables_ddl: dict, schemas_ddl: dict, dry_run: bool, output_file: str):
    """
    Applies the generated DDL statements to Snowflake.

    Args:
        tables_ddl: A dictionary of table DDL statements.
        schemas_ddl: A dictionary of schema DDL statements.
    """
    table_statements = [
        stmt for info in tables_ddl.values() for stmt in info['ddl_statements']
    ]
    schema_statements = list(schemas_ddl.values())

    if dry_run:
        with open(output_file, 'w') as file:
            if table_statements:
                file.write("-- Table DDL Statements --\n")
                file.writelines(f"{stmt}\n" for stmt in table_statements)
            if schema_statements:
                file.write("\n-- Schema DDL Statements --\n")
                file.writelines(f"{stmt}\n" for stmt in schema_statements)
        logging.info(f"DDL statements written to {output_file} for validation.")
    else:
        if table_statements:
            logging.info(
                f"Applying {len(table_statements)} DDL statements to tables. "
                f"Check Snowflake query history for progress.")
            execute_query(table_statements, returns_results=False)

        if schema_statements:
            logging.info(f"Applying {len(schema_statements)} DDL statements to schemas.")
            execute_query(schema_statements, returns_results=False)


def main():
    parser = argparse.ArgumentParser(
        description="Convert tables in schemas to a specified retention time (e.g., transient)."
    )
    parser.add_argument(
        "--schema-list",
        required=True,
        nargs="+",
        help="List of schemas in 'DATABASE.SCHEMA' format. Separate with spaces."
    )
    parser.add_argument(
        "--retention-days",
        type=int,
        default=0,
        help="Retention time in days. Default is 0."
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="If set, outputs the DDL statements to a file instead of executing them."
    )
    parser.add_argument(
        "--output-file",
        type=str,
        default="ddl_statements.sql",
        help="File to write the DDL statements when using --dry-run. Default is 'ddl_statements.sql'."
    )
    parser.add_argument(
        "--dev",
        action="store_true",
        help="If set, execute commands on DEV_ prefixed Snowflake data warehouses."
    )
    args = parser.parse_args()
    schema_list = [schema.upper() for schema in args.schema_list]

    if args.dev:
        schema_list = [f"DEV_{schema.split('.')[0]}.{schema.split('.')[1]}" for schema in schema_list]

    tables_ddl, schemas_ddl = generate_ddl_statements(
        schema_list=schema_list,
        retention_time=args.retention_days
    )

    if not tables_ddl and not schemas_ddl:
        logging.info("No tables or schemas found that require changes. Exiting.")
        return

    apply_ddl_statements(
        tables_ddl=tables_ddl,
        schemas_ddl=schemas_ddl,
        dry_run=args.dry_run,
        output_file=args.output_file
    )
    logging.info("✅ Done.")


if __name__ == "__main__":
    main()

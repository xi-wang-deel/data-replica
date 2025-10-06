"""
This script grants select privileges on all tables and views in a schema to a role.
It was initially used to grant permissions on the
PR_####_OUTBOUND_INTEGRATIONS.CLIENT_INTELLIGENCE_HUB schema to the admin_panel_role.

"""

import sys
import logging
from orchestration.utils.snowflake_utils import execute_query

FORMAT = "[ %(levelname)s  ] %(asctime)s [%(filename)s] - %(message)s"
logging.basicConfig(format=FORMAT, datefmt="%H:%M:%S")
log = logging.getLogger(__file__)


def check_database_exists(database_name):
    query = f"SHOW DATABASES LIKE '{database_name}'"
    result = execute_query(query, returns_results=True)
    return len(result) > 0


def check_schema_exists(schema_name):
    split_schema = schema_name.split(".")
    db = split_schema[0]
    if check_database_exists(db):
        schema = split_schema[1]
        query = f"SHOW SCHEMAS LIKE '{schema}' IN DATABASE {db}"
        result = execute_query(query, returns_results=True)
        return len(result) > 0
    else:
        log.info(f"Database {db} does not exist.")
        return False


def grant_privileges(schema_name, role_name):
    # Set the log level to ERROR to prevent snowflake logs from polluting the GH Output
    log.setLevel(logging.ERROR)
    db = schema_name.split(".")[0]
    queries = [
        f"GRANT USAGE ON DATABASE {db} TO ROLE {role_name}",
        f"GRANT USAGE ON SCHEMA {schema_name} TO ROLE {role_name}",
        f"GRANT SELECT ON ALL TABLES IN SCHEMA {schema_name} TO ROLE {role_name}",
        f"GRANT SELECT ON ALL VIEWS IN SCHEMA {schema_name} TO ROLE {role_name}",
    ]
    execute_query(queries)
    # set it back to info
    log.setLevel(logging.INFO)


def main():
    if len(sys.argv) != 3:
        log.info("Usage: python grant_permissions_prdb.py <schema_name> <role_name>")
        sys.exit(1)
    log.setLevel(logging.INFO)
    schema_name = sys.argv[1]
    role_name = sys.argv[2]

    if check_schema_exists(schema_name):
        grant_privileges(schema_name, role_name)
        log.info(
            f"Granted SELECT privileges on schema {schema_name} to role {role_name}"
        )
    else:
        log.info(f"Schema {schema_name} does not exist. No privileges granted.")


if __name__ == "__main__":
    main()

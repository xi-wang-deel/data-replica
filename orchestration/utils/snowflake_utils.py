import logging
import snowflake.connector
from concurrent.futures import ThreadPoolExecutor
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.backends import default_backend
from dotenv import load_dotenv
from orchestration.utils.secrets import (
    PR_NUMBER,
    PROD_DBS,
    SNOWFLAKE_ACCOUNT,
    SNOWFLAKE_DRONE_USER,
    SNOWFLAKE_DRONE_USER_PRIVATE_KEY,
    SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE,
)
import os

load_dotenv()
DB_PREFIX = f"PR{PR_NUMBER}_"


def snowflake_connection():
    """
    Create a connection to Snowflake
    """
    is_ci = os.environ.get("CI", "false").lower() == "true"
    if is_ci:
        user = SNOWFLAKE_DRONE_USER
        account = SNOWFLAKE_ACCOUNT
        private_key = get_private_key(
            passphrase=SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE,
            key_content=SNOWFLAKE_DRONE_USER_PRIVATE_KEY
        )
        config = {
            "user": user,
            "account": account,
            "private_key": private_key,
        }

    else:
        config = {
            "user": os.getenv("EMAIL"),
            "account": os.getenv("SNOWFLAKE_ACCOUNT"),
            "role": os.getenv("ROLE"),
            "warehouse": os.getenv("WAREHOUSE"),
            "authenticator": "externalbrowser",
        }
    return snowflake.connector.connect(**config)


def get_private_key(key_path: str = "", passphrase: str = "", key_content: str = "") -> bytes:
    """Get the Snowflake Private Key"""
    if key_path and key_content:
        raise ValueError("Cannot set key_path and key_content.")
    elif not key_path and not key_content:
        raise ValueError("Must set either key_path or key_content.")
    p_key = ""
    if key_path:
        with open(key_path, "rb") as key:
            p_key = serialization.load_pem_private_key(
                key.read(), password=passphrase.encode(), backend=default_backend()
            )
    else:
        p_key = serialization.load_pem_private_key(
            key_content.encode(),
            password=passphrase.encode(),
            backend=default_backend(),
        )

    pk = p_key.private_bytes(
        encoding=serialization.Encoding.DER,
        format=serialization.PrivateFormat.PKCS8,
        encryption_algorithm=serialization.NoEncryption(),
    )
    return pk


def execute_query(
    query, returns_results: bool = False, log: str = "Query successfully executed"
):
    """
    Executes the given query/queries. If query is a str, the query will be executed and can return results.
    If the query is a list of strings, all the queries will be executed in one session and cannot return results.
    Returns a list of dictionaries if returns_results = True
    """
    try:
        with snowflake_connection() as con:
            if isinstance(query, str):
                cursor = con.cursor()
                results = cursor.execute(query)
                if returns_results:
                    rows = results.fetchall()
                    # Get column names from the cursor description
                    column_names = [desc[0] for desc in results.description]
                    # Create a list of dictionaries
                    result_list = [dict(zip(column_names, row)) for row in rows]

                    return result_list

            elif isinstance(query, list):
                cursor = con.cursor()
                for idx, qry in enumerate(query):
                    cursor.execute(qry)
                    logging.info(f"executed query {idx+1}/{len(query)} successfully")
            else:
                raise ValueError("query is neither a string or a list of strings")

            logging.info(log)

    except snowflake.connector.errors.ProgrammingError as e:
        error = f"An error occurred while executing the query: {e}"
        raise Exception(error)


def clone_db_for_pull_request() -> str:
    """
    Clone the production databases to use for the PR
    """

    prefix = f"PR{PR_NUMBER}_"
    base_qry = """
    create or replace database {prefix}{db} clone {db};
    grant all on database {prefix}{db} to role cloner;
    grant all on all schemas in database {prefix}{db} to role cloner;
    grant ownership on all tables in database {prefix}{db} to role cloner revoke current grants;
    grant ownership on all views in database {prefix}{db} to role cloner revoke current grants;
    grant ownership on all functions in database {prefix}{db} to role cloner revoke current grants;
    """

    def execute_sql(db):
        for query in base_qry.split(";"):
            con.cursor().execute(
                query.format(
                    prefix=prefix,
                    db=db,
                )
            )

    with snowflake_connection() as con:
        #  Make it run in parallel
        with ThreadPoolExecutor() as executor:
            executor.map(execute_sql, PROD_DBS)

        # Grant permissions to the looker user role
        base_qry = """
        grant usage on database {prefix}analytics to reporter;
        grant usage on all schemas in database {prefix}analytics to role reporter;
        grant select on all tables in database {prefix}analytics to role reporter;
        grant select on all views in database {prefix}analytics to role reporter;
        grant usage on future schemas in database {prefix}analytics to role reporter;
        grant select on future tables in database {prefix}analytics to role reporter;
        grant select on future views in database {prefix}analytics to role reporter;
        """

        for query in base_qry.split(";"):
            con.cursor().execute(
                query.format(
                    prefix=prefix,
                )
            )
    return prefix


def create_empty_dbs():
    """Creates empty dbs from the prod databases"""

    # grant future grants for allowing developer to
    future_grant_sql = (
        "grant {privilege} on future {object_type} in database {db} to role {role};"
    )

    grants_dict = [
        {
            "object_type": "schemas",
            "privilege": "usage",
        },
        {
            "object_type": "tables",
            "privilege": "select",
        },
        {
            "object_type": "views",
            "privilege": "select",
        },
    ]

    for db in PROD_DBS:
        pr_db = DB_PREFIX + db
        role = "developer" if db != "people_analytics" else "people_analytics_developer"
        future_grants = [
            future_grant_sql.format(db=pr_db, role=role, **grant)
            for grant in grants_dict
        ]
        qry = [
            f"create or replace database {pr_db};",
            f"grant usage on database {pr_db} to role {role};",
        ] + future_grants
        qry.append("create schema dbt;")
        execute_query(qry)

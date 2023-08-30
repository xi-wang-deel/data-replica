import snowflake.connector
from concurrent.futures import ThreadPoolExecutor
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.backends import default_backend

from secrets import (
    PR_NUMBER,
    PROD_DBS,
    SNOWFLAKE_ACCOUNT,
    SNOWFLAKE_DRONE_USER,
    SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PATH,
    SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE,
)


def snowflake_connection():
    """
    Create a connection to Snowflake
    """
    with open(SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PATH, "rb") as key:
        p_key = serialization.load_pem_private_key(
            key.read(),
            password=SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE.encode(),
            backend=default_backend(),
        )

    pkb = p_key.private_bytes(
        encoding=serialization.Encoding.DER,
        format=serialization.PrivateFormat.PKCS8,
        encryption_algorithm=serialization.NoEncryption(),
    )

    return snowflake.connector.connect(
        user=SNOWFLAKE_DRONE_USER, account=SNOWFLAKE_ACCOUNT, private_key=pkb
    )


def clone_db_for_pull_request() -> str:
    """
    Clone the production databases to use for the PR
    """

    prefix = f"PR{PR_NUMBER}_"
    base_qry = """
    create database if not exists {prefix}{db};


    grant ownership on database {prefix}{db} to role cloner revoke current grants;
    create or replace database {prefix}{db} clone {db};
    grant ownership on database {prefix}{db} to role ACCOUNTADMIN revoke current grants;
    grant ownership on all schemas in database {prefix}{db} to role ACCOUNTADMIN revoke current grants;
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

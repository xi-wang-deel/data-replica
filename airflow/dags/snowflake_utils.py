import os
import re
import json
import logging
import snowflake.connector
from typing import Set
from datetime import datetime, timezone
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.backends import default_backend
from dbt_utils import get_snapshot_tables_from_manifest
from airflow.models import Variable
from airflow.hooks.base import BaseHook

from aws_utils import aws_secret

snowflake_config = BaseHook.get_connection("snowflake_conn")
snowflake_extra = json.loads(snowflake_config.get_extra())


def snowflake_connection(
    user: str = None, database: str = None, warehouse: str = "AIRFLOW"
) -> snowflake.connector.connection.SnowflakeConnection:
    """
    Returns a Snowflake connector
    There are two user types dbt and airflow. airflow is the default user and it belogns to the cloner role by default.
    """
    if Variable.get("is_prod", "false") != "true":
        key_path = snowflake_extra["private_key"]
        passphrase = snowflake_extra["passphrase"]
        pk = get_private_key(key_path, passphrase)

        config = {
            "user": snowflake_config.login,
            "account": snowflake_extra["account"] + "." + snowflake_extra["region"],
            "private_key": pk,
            "warehouse": warehouse,
        }

    elif user == "dbt":
        pk_path = aws_secret("SNOWFLAKE_DBT_USER_PRIVATE_KEY_PATH")
        passphrase = aws_secret("SNOWFLAKE_DBT_USER_PRIVATE_KEY_PASSPHRASE")
        pk = get_private_key(pk_path, passphrase)

        config = {
            "user": aws_secret("SNOWFLAKE_DBT_USER"),
            "account": aws_secret("SNOWFLAKE_ACCOUNT"),
            "private_key": pk,
            "database": database,
            "warehouse": warehouse,
        }

    else:
        config = {
            "user": snowflake_config.login,
            "password": snowflake_config.password,
            "account": snowflake_extra["account"] + "." + snowflake_extra["region"],
            "database": database,
            "warehouse": warehouse,
        }

    return snowflake.connector.connect(**config)


def get_private_key(key_path: str, passphrase: str) -> bytes:
    """Get the Snowflake Private Key"""
    with open(key_path, "rb") as key:
        p_key = serialization.load_pem_private_key(
            key.read(), password=passphrase.encode(), backend=default_backend()
        )

    pk = p_key.private_bytes(
        encoding=serialization.Encoding.DER,
        format=serialization.PrivateFormat.PKCS8,
        encryption_algorithm=serialization.NoEncryption(),
    )
    return pk


def get_last_updated_at(database: str, schema_name: str, table_name: str) -> datetime:
    qry = f"select max(updated_at) from {database}.{schema_name}.{table_name}"

    with snowflake_connection() as con:
        try:
            last_updated_at = con.cursor().execute(qry).fetchone()[0]
        except snowflake.connector.errors.ProgrammingError as e:
            logging.error(
                f"Table {table_name} was not found. Using dummy updated date.\n{e}"
            )
            last_updated_at = datetime.strptime(
                "2000-01-01T00:00:00.000Z", "%Y-%m-%dT%H:%M:%S.%fZ"
            ).replace(tzinfo=timezone.utc)

    return last_updated_at


def get_table_column_names(
    database: str, schema_name: str, table_name: str
) -> Set[str]:
    qry = f"""
    select upper(column_name)
    from {database}.information_schema.columns
    where table_schema = upper('{schema_name}') and table_name = upper('{table_name}')
    """
    with snowflake_connection() as con:
        try:
            cols = con.cursor().execute(qry).fetchall()
            cols = {c[0] for c in cols}
        except snowflake.connector.errors.ProgrammingError as e:
            logging.error(f"Returnning no columns for table {table_name}.\n{e}")
            cols = set()

    return cols


def add_column(database: str, schema_name: str, table_name: str, col_name: str):
    """
    Add missing column in table
    """
    qry = f"""
    ALTER TABLE {database}.{schema_name}.{table_name} ADD COLUMN {col_name} VARCHAR
    """
    with snowflake_connection() as con:
        logging.info("Adding Column : ")
        logging.info(qry)
        con.cursor().execute(qry)


def get_snapshot_tables():
    target_db = os.getenv("SNOWFLAKE_TRANSFORMATION_DB")
    qry = f"""
    select table_schema, table_name
    from {target_db}.information_schema.tables
    where table_schema like 'DEEL_%' and table_name like '%_SNAPSHOT'
    """
    with snowflake_connection() as con:
        results = con.cursor().execute(qry).fetchall()

    tbls = {}
    for r in results:
        if r[0] not in tbls:
            tbls[r[0]] = []
        tbls[r[0]].append(r[1])

    return tbls


def check_snapshot_duplicates() -> object:
    """
    takes all snapshot tables found on manifest.json
    and check for duplicates.
    """
    logging.info("Checking for snapshot duplicates")
    manifest = get_snapshot_tables_from_manifest()
    con = snowflake_connection()
    dup_query = """
        select 1
        from {db}.{schema}.{table}
        where dbt_valid_to is null
        group by {pk}
        having count(*) > 1
        limit 1;
    """
    delete_dups = []
    cnt = 0
    logging.info(f"NUMBER OF SNAPSHOT TABLES: {str(len(manifest.keys()))}")

    for table, info in manifest.items():
        schema = info["schema"]
        target_db = info["database"]
        pk = re.sub(r"\W+", ",", info["unique_key"].strip())
        cnt += 1
        try:
            results = (
                con.cursor()
                .execute(
                    dup_query.format(db=target_db, schema=schema, table=table, pk=pk)
                )
                .fetchall()
            )
            if results:
                sql = delete_sql(target_db, schema, table, pk)
                delete_dups.append(sql)

        except snowflake.connector.errors.ProgrammingError as e:
            logging.error("ERROR!!")
            logging.error(e.msg)
            continue
    con.close()

    logging.info(f"Processed {str(cnt)} Snapshot tables.")
    if delete_dups:
        return f"use schema {target_db}.public;" + "\n".join(delete_dups)

    return


def delete_sql(target_db, schema, table, pks):
    join_pks = " and ".join([f"i.{k} = t.{k}" for k in pks.split(",")])
    pk_nums = ", ".join([str(i) for i in range(1, len(pks.split(",")) + 1)])

    return f"""
    begin transaction;

        create or replace temp table dup_ids as
        select {pks}
        from {target_db}.{schema}.{table}
        where dbt_valid_to is null
        group by {pk_nums}
        having count(*) > 1;

        create or replace temp table distinct_records as
        select *
        from {target_db}.{schema}.{table} t
        where
            t.dbt_valid_to is null
            and exists (select 1 from dup_ids i where {join_pks})
        qualify row_number() over (partition by {pks} order by t.dbt_valid_from) = 1
        order by {pk_nums};

        delete from {target_db}.{schema}.{table} t
        where
            t.dbt_valid_to is null
            and exists (select 1 from dup_ids i where {join_pks});

        insert into {target_db}.{schema}.{table}
        select * from distinct_records;

        drop table if exists dup_ids;
        drop table if exists distinct_records;

    commit;
    """


def check_table_duplicates(
    con: snowflake_connection(), table_name: str, unique_key: str
) -> snowflake.connector.cursor:
    """
    takes a table name and its unique key and returns a cursor object.
    """
    cur = con.cursor()
    logging.info(f"Checking for duplicates on {table_name}")
    sql = f"""
               select {unique_key}
               from {table_name}
               group by {unique_key}
               having count(1) > 1
           """
    logging.debug(sql)
    res = cur.execute(sql)
    return res


def remove_table_duplicates(
    con: snowflake_connection(), table_name: str, unique_key: str
) -> snowflake_connection().cursor():
    """
    removes duplicates from table
    """
    sql = f"select {unique_key}, count(1) as cnt\nfrom {table_name}\ngroup by {unique_key}"
    cur = con.cursor()
    join_key = ""
    key_list = unique_key.split(",")

    for key_col in key_list:
        if key_col == key_list[-1]:
            join_key += f"cte.{key_col} = t.{key_col}"
        else:
            join_key += f"cte.{key_col} = t.{key_col} and "
    tmp_table = f"""
                create or replace temp table {table_name}_temp
                as
                with cte as (
                {sql}
                )
                select distinct t.*
                from {table_name} as t
                    inner join cte on {join_key};
                """
    delete_dupes = f"""
                    delete from {table_name} as t using {table_name}_temp as cte where {join_key};
                """
    insert_distinct = f"""
                insert into {table_name}
                select *
                from {table_name}_temp
                """
    logging.debug(tmp_table)
    logging.debug(delete_dupes)
    logging.debug(insert_distinct)
    cur.execute("begin transaction;")

    try:
        cur.execute(tmp_table)
        cur.execute(delete_dupes)
        cur.execute(insert_distinct)
        con.commit()
    except snowflake.connector.ProgrammingError:
        con.rollback()

    # check if all duplicates were removed, if not prompt for manual action
    res = check_table_duplicates(con, table_name, unique_key)
    if res.rowcount > 0:
        con.close()
        raise Exception(
            f"\nError processing {table_name}.\nDe-duplication didn't work."
            f"\nProbably you have duplicate rows with different non-key values."
            f"\nPerform de-duplication manually."
            f"\n {sql}"
        )
    else:
        logging.info("Duplicates successfully removed!")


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
        for statement in base_qry.split(";"):
            cursor.execute(statement)


def get_individual_dev_environment_prefixes():
    """
    fetches a list of prefixes for each user
    that need an individual dev env.
    """
    target_db = os.getenv("SNOWFLAKE_RAW_DB")
    sql = f"""
        select coalesce(env.preferred_db_prefix, u.first_name||left(u.last_name,1)) as prefix
        from {target_db}.DATA_TEAM.INDIVIDUAL_ENVIRONMENTS as env
        inner join SNOWFLAKE.ACCOUNT_USAGE.USERS as u on u.user_id = env.user_id
    """
    with snowflake_connection() as con:
        cursor = con.cursor()
        res = cursor.execute(sql)
    return res.fetchall()

import os
import json
import logging
import snowflake.connector
from typing import Set
from datetime import datetime, timezone
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.backends import default_backend
from deel_custom_packages.utils.dbt_utils import get_snapshot_tables_from_manifest
from airflow.exceptions import AirflowNotFoundException
from airflow.models import Variable
from airflow.hooks.base import BaseHook
from snowflake.connector.pandas_tools import write_pandas
from deel_custom_packages.utils.aws_utils import Secrets
from deel_custom_packages.utils.airflow_utils import is_prod, log
from jinja2 import Template
from typing import List, Tuple, Any


class SnowflakeConnection:
    """
    Class to establish a connection to Snowflake.
    """
    def __init__(self, account: str):
        self.account = account

    def _get_snowflake_config(self, get_extras: bool = False) -> Any:
        """
        Only local airflow should connect to Snowflake using the Airflow Connections.
        The connection name in Airflow connections should be sf_<account>_conn where account is prod or dev.
        """
        try:
            config = BaseHook.get_connection(f"sf_{self.account}_conn")
        except AirflowNotFoundException:
            config = None

        if get_extras and config:
            return json.loads(config.get_extra())

        return config

    def _get_private_key(
        self, key_path: str, passphrase: str, key_content: str = ""
    ) -> bytes:
        """Get the Snowflake Private Key"""
        p_key = ""
        if passphrase:
            passphrase_encoded = passphrase.encode()
        else:
            passphrase_encoded = None
        if key_path:
            with open(key_path, "rb") as key:
                p_key = serialization.load_pem_private_key(
                    key.read(), password=passphrase_encoded, backend=default_backend()
                )
        elif key_content:
            p_key = serialization.load_pem_private_key(
                key_content.encode(),
                password=passphrase_encoded,
                backend=default_backend(),
            )

        else:
            log.info("No private key found")
            return None

        pk = p_key.private_bytes(
            encoding=serialization.Encoding.DER,
            format=serialization.PrivateFormat.PKCS8,
            encryption_algorithm=serialization.NoEncryption(),
        )
        return pk

    def connect(
        self, user: str = None, database: str = None, warehouse: str = "AIRFLOW"
    ) -> snowflake.connector.connection.SnowflakeConnection:
        """
        Connect from Airflow to Snowflake.
        If connecting from local Airflow, use the Airflow Connections, the connection name should be sf_<account>_conn.
        If connecting from dev or prod Airflow, use the secrets manager to get the credentials.
        The name of the secret should be SF_<account>_AIRFLOW_<airflow_env>_<user>. e.g SF_PROD_AIRFLOW_PROD_DBT_USER.
        The secret should be a JSON string with the following keys.\n
        Compulsory:
        - account: Snowflake account name
        - user: Snowflake user name\n
        If using user and password to authenticate
            - password: Snowflake password\n
        If using private key to authenticate
        - private_key: Snowflake private key
        - passphrase: Snowflake private key passphrase\n
        Optional:
        - role: Snowflake role
        - database: Snowflake database name
        - warehouse: Snowflake warehouse name

        """
        airflow_env = Variable.get("airflow_env", "local")
        credentials = {}
        if airflow_env == "local":
            """
            Local Airflow connection to SF is set up using the Airflow Connections.
            """
            snowflake_config = self._get_snowflake_config()
            snowflake_extra = self._get_snowflake_config(get_extras=True)
            key_path = snowflake_extra.get("private_key_file")
            passphrase = snowflake_config.password
            pk = self._get_private_key(key_path=key_path, passphrase=passphrase)
            config = {
                "user": snowflake_config.login,
                "account": snowflake_extra["account"] + "." + snowflake_extra["region"],
                "password": snowflake_config.password,
                "private_key": pk,
                "role": snowflake_extra.get("role"),
                "warehouse": snowflake_extra.get("warehouse"),
            }
        elif airflow_env == "dev":
            log.info(f"Connecting to Snowflake {self.account} from the Airflow dev env using DEV_AIRFLOW_USER")
            credentials = Secrets.get_secret(f"SF_{self.account}_AIRFLOW_DEV_DEV_AIRFLOW_USER".upper())

        elif airflow_env == "prod" and user == "dbt":
            log.info(f"Connecting to Snowflake {self.account} from the Airflow prod env using DBT_USER")
            credentials = Secrets.get_secret(f"SF_{self.account}_AIRFLOW_PROD_DBT_USER".upper())

        elif airflow_env == "prod":
            log.info(f"Connecting to Snowflake {self.account} from the Airflow prod env using AIRFLOW_UPGRADE_USER")
            credentials = Secrets.get_secret(f"SF_{self.account}_AIRFLOW_PROD_AIRFLOW_UPGRADE_USER".upper())

        else:
            log.error("Could not set the airflow user config!")

        if credentials:
            credential_json = json.loads(credentials)
            credential_database = credential_json.get("database")
            credential_warehouse = credential_json.get("warehouse")
            config = {
                "account": credential_json.get("account"),
                "user": credential_json.get("user"),
                "password": credential_json.get("password"),
                "private_key": self._get_private_key(
                    key_content=credential_json.get("private_key"),
                    passphrase=credential_json.get("passphrase"),
                    key_path=None,
                ),
                "role": credential_json.get("role"),
                "database": credential_database or database,
                "warehouse": credential_warehouse or warehouse,
            }

        if config:
            return snowflake.connector.connect(**config)

        return None


class Snowflake:
    """
    Utility class to interact with Snowflake.
    """
    def __init__(self, account: str):
        self.file_type_map = {
            "JSON": "RAW.API.json_format_strip_array",
            "CSV": "RAW.API.csv_format_parse_header",
            "CSV_PIPE_SEPARATED": "RAW.API.csv_pipe_separated",
        }
        self.account = account

    def _snowflake_connection(self) -> snowflake.connector.connection.SnowflakeConnection:
        """
        Returns a Snowflake connection object.
        """
        snowflake_conn = SnowflakeConnection(account=self.account)
        return snowflake_conn.connect()

    def get_last_updated_at(
        self,
        database: str,
        schema_name: str,
        table_name: str,
        date_col: str = "updated_at",
        date_from: str = None,
        default: str = datetime.strptime(
            "2000-01-01T00:00:00.000Z", "%Y-%m-%dT%H:%M:%S.%fZ"
        ).replace(tzinfo=timezone.utc),
    ) -> datetime:
        qry = f"select max({date_col}) from {database}.{schema_name}.{table_name}"

        if date_from:
            qry += f" where {date_col} >= '{date_from}'"
        with self._snowflake_connection() as con:
            try:
                last_updated_at = con.cursor().execute(qry).fetchone()[0]
            except snowflake.connector.errors.ProgrammingError as e:
                logging.error(
                    f"Table {table_name} was not found. Using dummy updated date.\n{e}"
                )
                last_updated_at = default

        return last_updated_at or default

    def check_and_add_columns(
        self,
        database: str,
        schema: str,
        table_name: str,
        headers: set,
        role: str = None,
    ):
        """
        Check for new columns in the provided set and add them to the Snowflake table if they don't exist.

        Args:
            database (str): The Snowflake database name.
            schema (str): The Snowflake schema name.
            table_name (str): The Snowflake table name.
            headers (set): A set of column names to check and add if missing. Make sure the columns are upper case.
            role (str, optional): The Snowflake role to use for the connection. Defaults to None.
        """
        existing_columns = self.get_table_column_names(database, schema, table_name)
        missing_columns = headers - existing_columns

        if missing_columns:
            log.warning(f"New columns detected in {table_name}: {missing_columns}")
            for column in missing_columns:
                self.add_column(database, schema, table_name, column, role)
        else:
            log.info(f"No new columns detected for {table_name}.")

    def get_table_column_names(
        self,
        database: str,
        schema_name: str,
        table_name: str,
        role: str = None,
        warehouse: str = None,
    ) -> Set[str]:
        qry = f"""
        select upper(column_name)
        from {database}.information_schema.columns
        where table_schema = upper('{schema_name}') and table_name = upper('{table_name}')
        """
        with self._snowflake_connection() as con:
            try:
                cursor = con.cursor()
                if role:
                    cursor.execute(f"USE ROLE {role}")
                if warehouse:
                    cursor.execute(f"USE WAREHOUSE {warehouse}")
                cols = cursor.execute(qry).fetchall()
                cols = {c[0] for c in cols}
            except snowflake.connector.errors.ProgrammingError as e:
                logging.error(f"Returnning no columns for table {table_name}.\n{e}")
                cols = set()

        return cols

    def add_column(
        self,
        database: str,
        schema_name: str,
        table_name: str,
        col_name: str,
        role: str = None,
        data_type: str = "VARCHAR",
    ):
        """
        Add missing column in table
        """
        qry = f"""
        ALTER TABLE {database}.{schema_name}.{table_name} ADD COLUMN IF NOT EXISTS {col_name} {data_type}
        """
        with self._snowflake_connection() as con:
            logging.info("Adding Column : ")
            logging.info(qry)
            if role:
                con.cursor().execute(f"USE ROLE {role}")
            con.cursor().execute(qry)

    def get_snapshot_tables(self):
        target_db = os.getenv("SNOWFLAKE_TRANSFORMATION_DB")
        qry = f"""
        select table_schema, table_name
        from {target_db}.information_schema.tables
        where table_schema like 'DEEL_%' and table_name like '%_SNAPSHOT'
        """
        with self._snowflake_connection() as con:
            results = con.cursor().execute(qry).fetchall()

        tbls = {}
        for r in results:
            if r[0] not in tbls:
                tbls[r[0]] = []
            tbls[r[0]].append(r[1])

        return tbls

    def check_snapshot_duplicates(self) -> object:
        """
        takes all snapshot tables found on manifest.json
        and check for duplicates.
        """
        # to avoid SF connector to pollute the log unnecessary info
        log.info("Checking for snapshot duplicates")
        manifest = get_snapshot_tables_from_manifest()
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
        log.info(f"NUMBER OF SNAPSHOT TABLES: {str(len(manifest.keys()))}")
        # logging.getLogger("snowflake.connector").setLevel(logging.WARNING)

        for table, info in manifest.items():
            schema = info["schema"]
            target_db = info["database"]
            pk = info["unique_key"].strip()
            cnt += 1
            try:
                results = self.execute_query(
                    dup_query.format(db=target_db, schema=schema, table=table, pk=pk),
                    returns_results=True,
                    warehouse="TRANSFORMING",
                    role="TRANSFORMER",
                )

                if results:
                    sql = self.delete_sql(target_db, schema, table, pk)
                    delete_dups.append(sql)

            except snowflake.connector.errors.ProgrammingError as e:
                log.error("ERROR!!")
                log.error(e.msg)
                continue

        log.info(f"Processed {str(cnt)} Snapshot tables.")
        if delete_dups:
            return f"use schema {target_db}.public;" + "\n".join(delete_dups)

        return

    def delete_sql(self, target_db, schema, table, pks):
        """Builds the delete duplicates query"""
        return f"""
            begin transaction;

                create or replace temp table dup_ids as
                select {pks} as unique_key
                from {target_db}.{schema}.{table}
                where dbt_valid_to is null
                group by {pks}
                having count(*) > 1;

                create or replace temp table distinct_records as
                select *
                from {target_db}.{schema}.{table} t
                where
                    t.dbt_valid_to is null
                    and exists (select 1 from dup_ids i where i.unique_key = {pks})
                qualify row_number() over (partition by {pks} order by t.dbt_valid_from) = 1;


                delete from {target_db}.{schema}.{table} t
                where
                    t.dbt_valid_to is null
                    and exists (select 1 from dup_ids i where i.unique_key = {pks});

                insert into {target_db}.{schema}.{table}
                select * from distinct_records;

                drop table if exists dup_ids;
                drop table if exists distinct_records;

            commit;
            """

    def check_table_duplicates(
        con: snowflake.connector.connection.SnowflakeConnection,
        table_name: str,
        unique_key: str,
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
        self,
        con: snowflake.connector.connection.SnowflakeConnection,
        table_name: str,
        unique_key: str,
    ):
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
        res = self.check_table_duplicates(con, table_name, unique_key)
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

    def clone_db_for_drone(
        self, db="TRANSFORMATION", prefix="CLONE_", months_range="3"
    ):
        """
        Clone the production databases to use for the Drone
        """
        with self._snowflake_connection() as con:
            base_qry = """
            create or replace database {prefix}{db} clone {db};
            grant ownership on database {prefix}{db} to role cloner revoke current grants;
            grant ownership on all schemas in database {prefix}{db} to role cloner revoke current grants;
            grant all on database {prefix}{db} to role cloner;
            grant all on all schemas in database {prefix}{db} to role cloner;
            grant ownership on all tables in database {prefix}{db} to role cloner revoke current grants;
            grant ownership on all views in database {prefix}{db} to role cloner revoke current grants;
            grant ownership on all functions in database {prefix}{db} to role cloner revoke current grants;
            """

            for query in base_qry.split(";"):
                con.cursor().execute(
                    query.format(
                        prefix=prefix,
                        db=db,
                    )
                )

        self._delete_historical_data(db=prefix + db, months_range=months_range)

    def _delete_historical_data(self, db="CLONE_TRANSFORMATION", months_range="3"):
        with self._snowflake_connection() as con:
            query = """
            select CONCAT(A.TABLE_CATALOG,'.',A.TABLE_SCHEMA,'.',A.TABLE_NAME) AS TABLE_NM, A.COLUMN_NAME
            from {db}.INFORMATION_SCHEMA.COLUMNS A
            JOIN {db}.INFORMATION_SCHEMA.TABLES B ON (A.TABLE_SCHEMA,A.TABLE_NAME) = (B.TABLE_SCHEMA,B.TABLE_NAME)
            where B.TABLE_TYPE = 'BASE TABLE'
            AND DATA_TYPE IN ('TIMESTAMP_TZ','DATE','TIMESTAMP_NTZ', 'TIMESTAMP_LTZ')
            AND COLUMN_NAME IN ('UPDATED_AT','UPDATEDAT','CREATEDAT','CREATED_AT','DB_UPDATED_AT','CREATED')
            QUALIFY ROW_NUMBER() OVER (PARTITION BY A.TABLE_SCHEMA ,A.TABLE_NAME ORDER BY COLUMN_NAME DESC) = 1;
            """
            results = (
                con.cursor()
                .execute(
                    query.format(
                        db=db,
                    )
                )
                .fetchall()
            )

            tbls = {}
            for r in results:
                tbls[r[0]] = r[1]

            del_query = self._generate_delete_query_for_clone_db(
                tables_dict=tbls, months_range=months_range
            )

            logging.info("Deletion query : ")
            logging.info(del_query)

            for query in del_query.split(";"):
                con.cursor().execute(query)

    def _generate_delete_query_for_clone_db(tables_dict={}, months_range="3"):
        final_query = """"""
        if tables_dict:
            for table, column in tables_dict.items():
                del_query = """
                delete from {table_name}
                where {column_name} < DATEADD('MONTH',- {range}, DATE_TRUNC('MONTH',CURRENT_DATE))
                ;
                """
                final_query = final_query + del_query.format(
                    table_name=table, column_name=column, range=months_range
                )

        return final_query

    def write_dbt_build_log_parser_snowflake(self, data, context):
        """
        data: Pandas DF generated by the DBTLogParser class
        context: Airflow context
        """
        # need to make the column names uppercase because of snowflake.
        data.columns = [col.upper() for col in data.columns]
        raw_db = "RAW" if Variable.get("is_prod") == "true" else "DEV_RAW"
        warehouse = "LOADING" if Variable.get("is_prod") == "true" else "DEV"
        role = "LOADER" if Variable.get("is_prod") == "true" else "DEVELOPER"
        schema = "AIRFLOW"
        table_name = "DBT_LOG_PARSER"
        logging.info(f"Preparing to insert on: {raw_db}.{schema}.{table_name}...")
        data["DAG_ID"] = context["task_instance"].dag_id
        data["TASK_ID"] = context["task_instance"].task_id
        data["RUN_ID"] = context["task_instance"].run_id
        data["DURATION"] = context["task_instance"].duration
        data["START_DATE"] = context["task_instance"].start_date
        data["END_DATE"] = context["task_instance"].end_date
        data["RUN_TYPE"] = context["dag_run"].run_type
        data["DAG_EXECUTION_AT"] = context["dag_run"].execution_date

        with self._snowflake_connection() as conn:
            conn.cursor().execute(f"use warehouse {warehouse};")
            conn.cursor().execute(f"use schema {raw_db}.{schema};")
            conn.cursor().execute(f"use ROLE {role};")
            res = conn.cursor().execute("select current_role();")
            res2 = conn.cursor().execute("select current_database();")
            logging.info(f"CURRENT ROLE: {res.fetchone()}")
            logging.info(f"CURRENT DB: {res2.fetchone()}")
            write_pandas(
                conn=conn,
                df=data,
                database=raw_db,
                schema=schema,
                table_name=table_name,
                auto_create_table=True,
                use_logical_type=True,
            )

    def execute_query(
        self,
        query,
        returns_results: bool = False,
        log: str = "Query successfully executed",
        database: str = None,
        role: str = None,
        warehouse: str = None,
        data: list[tuple] = None,
    ):
        """
        Executes the given query/queries. If query is a str, the query will be executed and can return results.
        If the query is a list of strings, all the queries will be executed in one session and cannot return results.
        The role parameter sets the session role to execute the query.
        If the role is provided, make sure to also provide the warehouse.
        Make sure the role has privileges on the warehouse.
        If the data parameter is set, the query string will be executed with executemany().
        Returns a list of dictionaries if returns_results = True
        """
        try:
            with self._snowflake_connection() as con:
                cursor = con.cursor()
                if role:
                    cursor.execute(f"USE ROLE {role}")
                if warehouse:
                    cursor.execute(f"USE WAREHOUSE {warehouse}")
                if database:
                    cursor.execute(f"USE DATABASE {database}")
                if isinstance(query, str):
                    logging.info(query)
                    if data:
                        results = cursor.executemany(query, data)
                    else:
                        results = cursor.execute(query)
                    if returns_results:
                        rows = results.fetchall()
                        # Get column names from the cursor description
                        column_names = [desc[0] for desc in results.description]
                        # Create a list of dictionaries
                        result_list = [dict(zip(column_names, row)) for row in rows]

                        return result_list

                elif isinstance(query, list):
                    result_list = [] if returns_results else None
                    for idx, qry in enumerate(query):
                        results = cursor.execute(qry)
                        if returns_results:
                            rows = results.fetchall()
                            # Get column names from the cursor description
                            column_names = [desc[0] for desc in results.description]
                            result_list.append(
                                [dict(zip(column_names, row)) for row in rows]
                            )
                        logging.info(
                            f"executed query {idx+1}/{len(query)} successfully"
                        )
                    return result_list
                else:
                    raise ValueError("query is neither a string or a list of strings")

                logging.info(log)

        except snowflake.connector.errors.ProgrammingError as e:
            error = f"An error occurred while executing the query: {e}"
            raise Exception(error)

    def drop_table(
        self,
        db: str,
        schema: str,
        table_name: str,
        role: str = None,
        warehouse: str = None,
    ):
        """
        Drops the given table
        """
        drop_qry = f"DROP TABLE IF EXISTS {db}.{schema}.{table_name}"
        self.execute_query(
            query=drop_qry,
            log=f"{db}.{schema}.{table_name} dropped successfully",
            role=role,
            warehouse=warehouse,
        )

    def _create_table_from_file(
        self, db: str, schema: str, table_name: str, file_location: str, file_type: str
    ):
        """Creates a table based on a file.
        Current supported file types: JSON, CSV
        """

        file_format = self.file_type_map.get(file_type.upper())
        if not file_format:
            raise ValueError(
                f"Invalid file_type! Available file types: {','.join(self.file_type_map.keys())}"
            )
        qry = [
            f"use database {db}",
            rf"""
                create table if not exists {db}.{schema}.{table_name}
                using template (
                select  REGEXP_REPLACE(array_agg(object_construct(*))::varchar,$$NUMBER\(\d+, \d*\)$$, 'NUMBER')
                    from table(
                        infer_schema(
                            location=>'{file_location}',
                            file_format=>'{file_format}',
                            IGNORE_CASE => TRUE
                        )
                    )
                )
                """,
        ]
        return qry

    def create_table(
        self,
        db: str,
        schema: str,
        table_name: str,
        cols_dict: dict = None,
        file_location: str = None,
        file_type: str = None,
        drop_first: bool = False,
        role: str = None,
        warehouse: str = None,
        special_cols: list = None,
    ):
        """
        Creates a table db.schema.table_name with the following steps
            - Drops the table first if drop_first = True
            - If cols_dict has been provided, creates the table with columns defined in cols dict
            - If csv_file_location has been provided, creates the table with columns as defined on the csv in S3
        """
        if not cols_dict and not file_location:
            raise ValueError("Provide cols_dict or file_location to get table columns")
        elif cols_dict and file_location:
            raise ValueError("Provide either cols_dict or file_location")
        elif file_location and not file_type:
            raise ValueError(
                "Provide file_type to create table from file. Supported types: CSV, JSON."
            )
        elif cols_dict:
            cols_sql = []
            special_cols = [col.upper() for col in special_cols] if special_cols else []
            for col, data_type in cols_dict.items():
                if col.upper() in special_cols:
                    cols_sql.append(f'"{col.upper()}" {data_type.upper()}')
                else:
                    cols_sql.append(f"{col.upper()} {data_type.upper()}")

            qry = f"""
                CREATE TABLE IF NOT EXISTS {db}.{schema}.{table_name}
                ({", ".join(cols_sql)});
            """
        else:
            qry = self._create_table_from_file(
                db, schema, table_name, file_location, file_type
            )
        if drop_first:
            self.drop_table(
                db=db,
                schema=schema,
                table_name=table_name,
                role=role,
                warehouse=warehouse,
            )
        logging.info(f"Running the query: {qry}")
        self.execute_query(
            query=qry,
            log=f"{db}.{schema}.{table_name} created/already exists",
            role=role,
            warehouse=warehouse,
        )

    def load_delta_table(
        self,
        task_id: str,
        ti,
        key: str = "return_value",
        warehouse: str = None,
        role: str = None,
    ):
        """
        Loads a delta table from S3 using the queries pulled from Xcom using the task_id and key provided
        Assumes that the target table already exists and has the same name as the S3 file.

        """
        copy_query = ti.xcom_pull(task_ids=task_id, key=key)
        logging.info(f"Preparing to run query: {copy_query}")
        query_list = copy_query.split(";")
        # for idx, query in enumerate(query_list):
        self.execute_query(
            query=query_list,
            warehouse=warehouse,
            role=role,
            log="Successfully executed all queries",
        )

    def insert_delta_data(
        self,
        db: str,
        table_name: str,
        unique_key: Any,
        update_ts_col: str = None,
        special_cols: list = None,
        warehouse: str = None,
        role: str = None,
        strategy: str = "insert",
    ):
        """
        Inserts data from delta table to the main table.
        Assumes that;
            - unique_key is unique in the main and delta tables. Can be a str (one column) or a list (several columns)
            - the delta table has the same name as the main table but has the prefix _delta
            - the two tables have the same structure, but main table has two extra columns _audit_created_date
                and _audit_created_by
            - if update_ts_col in not provided, only records missing in main table will be inserted
            - if update_ts_col is provided, in addition to adding missing columns, records with a newer update_ts_col
                in the delta table will be updated in the main table
        """
        delta_column_names = self.get_table_column_names(
            database=db, schema_name="API", table_name=f"{table_name}_delta"
        )
        delta_col_str = ", ".join(f'"{col}"' for col in delta_column_names)
        prefixed_delta_cols_str = ", ".join(
            f'delta."{col}"' for col in delta_column_names
        )
        unique_keys = (
            unique_key.split(", ") if isinstance(unique_key, str) else unique_key
        )
        special_cols = (
            [c.upper() for c in special_cols] if special_cols else []
        )  # col names that are sql reserved words
        delta_col_names_with_special = [
            f'"{col}"' if col.upper() in special_cols else col
            for col in delta_column_names
        ]

        insert_template = Template(
            """
            insert into {{ db }}.API.{{table_name}} ({{ delta_col_str }}, _audit_created_date, _audit_created_by)
            select
                {{ prefixed_delta_cols_str }},
                current_timestamp() as _audit_created_date,
                'AIRFLOW' as _audit_created_by
            from {{ db }}.API.{{ table_name }}_delta as delta
            left join {{ db }}.API.{{ table_name }} as main
                on true
                {% for key in unique_keys %}
                    and delta.{{ key }} = main.{{ key }}
                {% endfor %}
            where true
                {% for key in unique_keys %}
                    and main.{{ key }} is null
                {% endfor %}
            """
        )

        merge_template = Template(
            """
            merge into {{ db }}.API.{{ table_name }} as main
            using {{ db }}.API.{{ table_name }}_delta as delta
            on {% for key in unique_keys %}
                delta.{{ key }} = main.{{ key }} {% if not loop.last %} and {% endif %}
            {% endfor %}

            when not matched then
                insert ({{ delta_col_str }}, _audit_created_date, _audit_created_by)
                values ({{ prefixed_delta_cols_str }}, current_timestamp(), 'AIRFLOW')

            {% if update_ts_col %}
            when matched and delta.{{ update_ts_col }} > main.{{ update_ts_col }} then
                update set
                {% for col in delta_column_names %}
                    main.{{ col }} = delta.{{ col }},
                {% endfor %}
                main._audit_created_date = current_timestamp(),
                main._audit_created_by = 'AIRFLOW'
            {% endif %}
            """
        )
        template_vars = {
            "db": db,
            "table_name": table_name,
            "delta_col_str": delta_col_str,
            "prefixed_delta_cols_str": prefixed_delta_cols_str,
            "unique_keys": unique_keys,
            "delta_column_names": delta_col_names_with_special,
            "update_ts_col": update_ts_col,
        }

        if strategy == "insert":
            query = insert_template.render(**template_vars)
        elif strategy == "merge":
            query = merge_template.render(**template_vars)
        else:
            raise ValueError("Invalid strategy. Available strategies: insert, merge")

        logging.info(f"Preparing merge, runing query: {query}")
        self.execute_query(
            query=query,
            warehouse=warehouse,
            role=role,
            log="Load finished, rows successfully inserted.",
        )

    def dedup_table(
        self,
        db: str,
        schema: str,
        table_name: str,
        unique_keys: list,
        order_by: str,
        warehouse: str = None,
        role: str = None,
    ):
        """
        Dedup a table based on a list of unique keys and an order by clause used to determine which rows to keep
        """
        dedup_query = f"""
            create or replace table {db}.{schema}.{table_name}_dedup as (
                select
                    *
                from {db}.{schema}.{table_name}
                qualify row_number() over (partition by {', '.join(unique_keys)} order by {order_by}) = 1
            )
        """
        queries = [
            f"USE DATABASE {db}",
            f"USE SCHEMA {schema}",
            dedup_query,
            f"DROP TABLE IF EXISTS {db}.{schema}.{table_name}",
            f"ALTER TABLE {db}.{schema}.{table_name}_dedup RENAME TO {db}.{schema}.{table_name}",
        ]

        self.execute_query(queries, warehouse=warehouse, role=role)

    def bulk_insert(self, sql: str, values: List[Tuple]):
        """
        Takes in an insert SQL statement with placeholders(%s) and a list of tuples to be inserte
        as values and inserts the data into snowflake.
        """
        try:
            with self._snowflake_connection() as con:
                cursor = con.cursor()
                cursor.executemany(sql, values)
                con.commit()
                logging.info(
                    f"Insert query {sql} executed successfully with the values {values}"
                )

        except snowflake.connector.errors.ProgrammingError as e:
            error = f"An error occurred while executing the query: {e}"
            raise Exception(error)

    def put_file(
        self,
        local_file_path: str,
        internal_stage: str = "@~",
        log: str = "File PUT successfull!",
        overwrite: str = "TRUE",
    ):
        """
        Uploads a file from local storage to a Snowflake internal stage.
        Args:
            local_file_path: Path to the local file make sure the add the first '/'. e.g.: /tmp/file.json
        """
        logging.info(
            f"Uploading file {local_file_path} to Snowflake internal stage {internal_stage}."
        )
        sql = f"PUT file://{local_file_path} {internal_stage} OVERWRITE = {overwrite};"
        res = self.execute_query(sql, returns_results=True)[0]
        if res["status"] != "UPLOADED":
            raise FileExistsError(f"PUT Failed! The File was not uploaded. {res}")
        else:
            logging.info(log)
            return os.path.join(internal_stage, res["target"])

    def remove_file_from_stage(self, filepath):
        """Removes a file from a stage."""
        sql = f"remove {filepath};"
        res = self.execute_query(sql, returns_results=True)
        logging.info(f"File {filepath} removed from Stage! {res}")
        self.execute_query(sql)

    def add_new_api_cols(
        self,
        ti,
        database: str,
        schema: str,
        table_name: str,
        csv_headers_task: str,
        csv_headers_xcom_key: str,
        role: str = None,
    ):
        """
        Funtion to add new columns to API ingestion table names if a new column is added in the API.
        Compares a given table column names and the csv headers after getting data from the API.
        Args
            - ti: DAG task instance
            - database: The table Database.
            - schema: The table Schema.
            - table_name: The table's name.
            - csv_headers_task: The task in the DAG that publishes the csv headers.
            - csv_headers_xcom_key: the key used to get csv headers from xcoms.

        """
        current_cols = self.get_table_column_names(
            database=database, schema_name=schema, table_name=table_name
        )
        current_cols_set = {col.lower() for col in current_cols}
        csv_headers = ti.xcom_pull(task_ids=csv_headers_task, key=csv_headers_xcom_key)
        csv_headers_set = {str(col).lower().replace('"', "") for col in csv_headers}
        new_cols = csv_headers_set - current_cols_set
        if new_cols:
            log.info(f"found new columns in the API {new_cols}")
            for col in new_cols:
                self.add_column(
                    database=database,
                    schema_name=schema,
                    table_name=table_name,
                    col_name=col,
                    role=role,
                )

    def get_ae_oncall(self) -> list:
        """
        Get the oncall for the AE team.
        """
        query = """
            select
                slack_user_id
            from transformation.seeds.ae_pipeline_schedule
            where date_trunc(week, assignment_start_date) = date_trunc(week, current_date)
        """
        result = self.execute_query(query, returns_results=True)
        oncall_users = [user["SLACK_USER_ID"] for user in result]

        return oncall_users

    def create_snowflake_stream(
        self,
        snowflake_role: str,
        snowflake_warehouse: str,
        snowflake_database: str,
        snowflake_schema: str,
        snowflake_table: str,
        force_replace: bool = False,
    ) -> bool:
        """
        This function is responsible for creating the Snowflake stream associated to the given
        table, the stream will be automatically created as STREAM_<TABLE_NAME>.

        Args:
            snowflake_role (str): The name of the Snowflake role to perform the stream creation.
            snowflake_warehouse (str): The name of the Snowflake warehouse to be used to process the creation command.
            snowflake_database (str): Snowflake's target database.
            snowflake_schema (str): Snowflake's target schema.
            snowflake_table (str): Snowflake's target table.
            force_replace (bool): A boolean flag which when it's true, the stream is recreated.
        Returns:
            bool: A boolean flag which is true when created successfully.
        """

        try:
            full_schema_name = (
                f"{snowflake_database.upper()}.{snowflake_schema.upper()}"
            )
            full_snowflake_stream_name = (
                f"{full_schema_name}.STREAM_{snowflake_table.upper()}"
            )
            full_snowflake_table_name = f"{full_schema_name}.{snowflake_table.upper()}"

            logging.info(
                f"SnowflakeUtils.create_snowflake_stream Creating the Snowflake stream {full_snowflake_stream_name} "
                f"pointing to {full_snowflake_table_name}."
            )

            snowflake_create_stream_ddl = f"""
                create {'or replace' if force_replace else ''}
                stream {'if not exists' if not force_replace else ''} {full_snowflake_stream_name}
                on table {full_snowflake_table_name}
                show_initial_rows = true
                comment = 'A Snowflake Stream to handle {full_snowflake_table_name} table changes.';
            """

            self.execute_query(
                query=snowflake_create_stream_ddl,
                role=snowflake_role,
                warehouse=snowflake_warehouse,
            )

            return True
        except Exception as ex:
            raise RuntimeError(
                f"SnowflakeUtil.create_snowflake_stream"
                f". Error on creation the Snowflake stream {full_snowflake_stream_name}"
                f". Details: {ex}."
            )

    def cast_columns_to_text(self, db: str, schema: str, table_name: str, role: str = None, warehouse: str = None):
        ddl_query = f"""
            SELECT
            'create or replace table {db}.{schema}.{table_name} AS select ' ||
            listagg('cast("' || column_name || '" AS text) AS "' || column_name || '"', ', ')
                within group (order by ordinal_position) ||
            ' from {db}.{schema}.{table_name};'
            AS ddl
            from {db}.information_schema.columns
            WHERE table_schema = upper('{schema}')
            AND table_name = upper('{table_name}')
        """
        query = self.execute_query(query=ddl_query, returns_results=True, role=role, warehouse=warehouse)[0]["DDL"]
        self.execute_query(query=query, role=role, warehouse=warehouse)


sf_prod_conn = Snowflake(account="prod")
sf_dev_conn = Snowflake(account="dev")

# ---------------------------------------BEGINING OF LEGACY CODE, DO NOT CHANGE----------------------------------------#


def get_snowflake_config(get_extras: bool = False) -> Any:
    try:
        config = BaseHook.get_connection("snowflake_conn")
    except AirflowNotFoundException:
        config = None

    if get_extras and config:
        return json.loads(config.get_extra())

    return config


FILE_TYPE_MAP = {
    "JSON": "RAW.API.json_format_strip_array",
    "CSV": "RAW.API.csv_format_parse_header",
    "CSV_PIPE_SEPARATED": "RAW.API.csv_pipe_separated",
}


def snowflake_connection(
    user: str = None, database: str = None, warehouse: str = "AIRFLOW"
) -> snowflake.connector.connection.SnowflakeConnection:
    """
    Returns a Snowflake connector
    There are two user types dbt and airflow. airflow is the default user and it belogns to the cloner role by default.
    """

    snowflake_config = get_snowflake_config()
    snowflake_extra = get_snowflake_config(get_extras=True)
    airflow_env = Variable.get("airflow_env", "local")

    if airflow_env == "local" and snowflake_config:
        key_path = snowflake_extra["private_key_file"]
        passphrase = snowflake_config.password
        pk = get_private_key(key_path=key_path, passphrase=passphrase)
        config = {
            "user": snowflake_config.login,
            "account": snowflake_extra["account"] + "." + snowflake_extra["region"],
            "private_key": pk,
            "role": snowflake_extra["role"],
            "warehouse": snowflake_extra["warehouse"],
        }
    # TODO: Take all parameters from the snowflake config once the connection Secrets back end is setup.
    elif airflow_env == "dev":
        logging.info("Using dev snowflake connection")
        key_content = Secrets.get_secret("SNOWFLAKE_DEV_AIRFLOW_USER_PRIVATE_KEY")
        key_passphrase = Secrets.get_secret(
            "SNOWFLAKE_DEV_AIRFLOW_USER_PRIVATE_KEY_PASSPHRASE"
        )
        pk = get_private_key(
            key_path="", key_content=key_content, passphrase=key_passphrase
        )
        snowflake_account = Secrets.get_secret("SNOWFLAKE_ACCOUNT")
        snowflake_user = snowflake_config.login
        config = {
            "user": snowflake_user,
            "account": snowflake_account,
            "private_key": pk,
            "role": "DEV_AIRFLOW_ROLE",
            "warehouse": "DEV_AIRFLOW",
        }
    elif user == "dbt":
        # pk_path = Secrets.get_secret("SNOWFLAKE_DBT_USER_PRIVATE_KEY_PATH")
        key_content = Secrets.get_secret("SNOWFLAKE_DBT_USER_PRIVATE_KEY")
        passphrase = Secrets.get_secret("SNOWFLAKE_DBT_USER_PRIVATE_KEY_PASSPHRASE")
        pk = get_private_key(
            key_path="", passphrase=passphrase, key_content=key_content
        )

        config = {
            "user": Secrets.get_secret("SNOWFLAKE_DBT_USER"),
            "account": Secrets.get_secret("SNOWFLAKE_ACCOUNT"),
            "private_key": pk,
            "database": database,
            "warehouse": warehouse,
        }
    elif airflow_env == "prod" and snowflake_config:
        config = {
            "user": snowflake_config.login,
            "password": snowflake_config.password,
            "account": snowflake_extra["account"] + "." + snowflake_extra["region"],
            "database": database,
            "warehouse": warehouse,
        }
    else:
        log.error("Could not set the airflow user config!")
        config = {}

    if config:
        return snowflake.connector.connect(**config)

    return None


def get_private_key(key_path: str, passphrase: str, key_content: str = "") -> bytes:
    """Get the Snowflake Private Key"""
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


def get_last_updated_at(
    database: str,
    schema_name: str,
    table_name: str,
    date_col: str = "updated_at",
    date_from: str = None,
    default: str = datetime.strptime(
        "2000-01-01T00:00:00.000Z", "%Y-%m-%dT%H:%M:%S.%fZ"
    ).replace(tzinfo=timezone.utc),
) -> datetime:
    qry = f"select max({date_col}) from {database}.{schema_name}.{table_name}"

    if date_from:
        qry += f" where {date_col} >= '{date_from}'"
    with snowflake_connection() as con:
        try:
            last_updated_at = con.cursor().execute(qry).fetchone()[0]
        except snowflake.connector.errors.ProgrammingError as e:
            logging.error(
                f"Table {table_name} was not found. Using dummy updated date.\n{e}"
            )
            last_updated_at = default

    return last_updated_at or default


def check_and_add_columns(
    database: str, schema: str, table_name: str, headers: set, role: str = None
):
    """
    Check for new columns in the provided set and add them to the Snowflake table if they don't exist.

    Args:
        database (str): The Snowflake database name.
        schema (str): The Snowflake schema name.
        table_name (str): The Snowflake table name.
        headers (set): A set of column names to check and add if missing. Make sure the columns are upper case.
        role (str, optional): The Snowflake role to use for the connection. Defaults to None.
    """
    existing_columns = get_table_column_names(database, schema, table_name)
    missing_columns = headers - existing_columns

    if missing_columns:
        log.warning(f"New columns detected in {table_name}: {missing_columns}")
        for column in missing_columns:
            add_column(
                database, schema, table_name, column, role
            )
    else:
        log.info(f"No new columns detected for {table_name}.")


def get_table_column_names(
    database: str,
    schema_name: str,
    table_name: str,
    role: str = None,
    warehouse: str = None,
) -> Set[str]:
    qry = f"""
    select upper(column_name)
    from {database}.information_schema.columns
    where table_schema = upper('{schema_name}') and table_name = upper('{table_name}')
    """
    with snowflake_connection() as con:
        try:
            cursor = con.cursor()
            if role:
                cursor.execute(f"USE ROLE {role}")
            if warehouse:
                cursor.execute(f"USE WAREHOUSE {warehouse}")
            cols = cursor.execute(qry).fetchall()
            cols = {c[0] for c in cols}
        except snowflake.connector.errors.ProgrammingError as e:
            logging.error(f"Returnning no columns for table {table_name}.\n{e}")
            cols = set()

    return cols


def add_column(
    database: str, schema_name: str, table_name: str, col_name: str, role: str = None
):
    """
    Add missing column in table
    """
    qry = f"""
    ALTER TABLE {database}.{schema_name}.{table_name} ADD COLUMN {col_name} VARCHAR
    """
    with snowflake_connection() as con:
        logging.info("Adding Column : ")
        logging.info(qry)
        if role:
            con.cursor().execute(f"USE ROLE {role}")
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
    # to avoid SF connector to pollute the log unnecessary info
    log.info("Checking for snapshot duplicates")
    manifest = get_snapshot_tables_from_manifest()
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
    log.info(f"NUMBER OF SNAPSHOT TABLES: {str(len(manifest.keys()))}")
    # logging.getLogger("snowflake.connector").setLevel(logging.WARNING)

    for table, info in manifest.items():
        schema = info["schema"]
        target_db = info["database"]
        pk = info["unique_key"].strip()
        cnt += 1
        try:
            results = execute_query(
                dup_query.format(db=target_db, schema=schema, table=table, pk=pk),
                returns_results=True,
                warehouse="TRANSFORMING",
                role="TRANSFORMER",
            )

            if results:
                sql = delete_sql(target_db, schema, table, pk)
                delete_dups.append(sql)

        except snowflake.connector.errors.ProgrammingError as e:
            log.error("ERROR!!")
            log.error(e.msg)
            continue

    log.info(f"Processed {str(cnt)} Snapshot tables.")
    if delete_dups:
        return f"use schema {target_db}.public;" + "\n".join(delete_dups)

    return


def delete_sql(target_db, schema, table, pks):
    """Builds the delete duplicates query"""
    return f"""
        begin transaction;

            create or replace temp table dup_ids as
            select {pks} as unique_key
            from {target_db}.{schema}.{table}
            where dbt_valid_to is null
            group by {pks}
            having count(*) > 1;

            create or replace temp table distinct_records as
            select *
            from {target_db}.{schema}.{table} t
            where
                t.dbt_valid_to is null
                and exists (select 1 from dup_ids i where i.unique_key = {pks})
            qualify row_number() over (partition by {pks} order by t.dbt_valid_from) = 1;


            delete from {target_db}.{schema}.{table} t
            where
                t.dbt_valid_to is null
                and exists (select 1 from dup_ids i where i.unique_key = {pks});

            insert into {target_db}.{schema}.{table}
            select * from distinct_records;

            drop table if exists dup_ids;
            drop table if exists distinct_records;

        commit;
        """


def check_table_duplicates(
    con: snowflake.connector.connection.SnowflakeConnection,
    table_name: str,
    unique_key: str,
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
    con: snowflake.connector.connection.SnowflakeConnection,
    table_name: str,
    unique_key: str,
):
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


def clone_db_for_drone(db="TRANSFORMATION", prefix="CLONE_", months_range="3"):
    """
    Clone the production databases to use for the Drone
    """
    with snowflake_connection() as con:
        base_qry = """
        create or replace database {prefix}{db} clone {db};
        grant ownership on database {prefix}{db} to role cloner revoke current grants;
        grant ownership on all schemas in database {prefix}{db} to role cloner revoke current grants;
        grant all on database {prefix}{db} to role cloner;
        grant all on all schemas in database {prefix}{db} to role cloner;
        grant ownership on all tables in database {prefix}{db} to role cloner revoke current grants;
        grant ownership on all views in database {prefix}{db} to role cloner revoke current grants;
        grant ownership on all functions in database {prefix}{db} to role cloner revoke current grants;
        """

        for query in base_qry.split(";"):
            con.cursor().execute(
                query.format(
                    prefix=prefix,
                    db=db,
                )
            )

    delete_historical_data(db=prefix + db, months_range=months_range)


def delete_historical_data(db="CLONE_TRANSFORMATION", months_range="3"):
    with snowflake_connection() as con:
        query = """
        select CONCAT(A.TABLE_CATALOG,'.',A.TABLE_SCHEMA,'.',A.TABLE_NAME) AS TABLE_NM, A.COLUMN_NAME
        from {db}.INFORMATION_SCHEMA.COLUMNS A
        JOIN {db}.INFORMATION_SCHEMA.TABLES B ON (A.TABLE_SCHEMA,A.TABLE_NAME) = (B.TABLE_SCHEMA,B.TABLE_NAME)
        where B.TABLE_TYPE = 'BASE TABLE'
        AND DATA_TYPE IN ('TIMESTAMP_TZ','DATE','TIMESTAMP_NTZ', 'TIMESTAMP_LTZ')
        AND COLUMN_NAME IN ('UPDATED_AT','UPDATEDAT','CREATEDAT','CREATED_AT','DB_UPDATED_AT','CREATED')
        QUALIFY ROW_NUMBER() OVER (PARTITION BY A.TABLE_SCHEMA ,A.TABLE_NAME ORDER BY COLUMN_NAME DESC) = 1;
        """
        results = (
            con.cursor()
            .execute(
                query.format(
                    db=db,
                )
            )
            .fetchall()
        )

        tbls = {}
        for r in results:
            tbls[r[0]] = r[1]

        del_query = generate_delete_query_for_clone_db(
            tables_dict=tbls, months_range=months_range
        )

        logging.info("Deletion query : ")
        logging.info(del_query)

        for query in del_query.split(";"):
            con.cursor().execute(query)


def generate_delete_query_for_clone_db(tables_dict={}, months_range="3"):
    final_query = """"""
    if tables_dict:
        for table, column in tables_dict.items():
            del_query = """
            delete from {table_name} where {column_name} < DATEADD('MONTH',- {range}, DATE_TRUNC('MONTH',CURRENT_DATE));
            """
            final_query = final_query + del_query.format(
                table_name=table, column_name=column, range=months_range
            )

    return final_query


def write_dbt_build_log_parser_snowflake(data, context):
    """
    data: Pandas DF generated by the DBTLogParser class
    context: Airflow context
    """
    # need to make the column names uppercase because of snowflake.
    data.columns = [col.upper() for col in data.columns]
    raw_db = "RAW" if Variable.get("is_prod") == "true" else "DEV_RAW"
    warehouse = "LOADING" if Variable.get("is_prod") == "true" else "DEV"
    role = "LOADER" if Variable.get("is_prod") == "true" else "DEVELOPER"
    schema = "AIRFLOW"
    table_name = "DBT_LOG_PARSER"
    logging.info(f"Preparing to insert on: {raw_db}.{schema}.{table_name}...")
    data["DAG_ID"] = context["task_instance"].dag_id
    data["TASK_ID"] = context["task_instance"].task_id
    data["RUN_ID"] = context["task_instance"].run_id
    data["DURATION"] = context["task_instance"].duration
    data["START_DATE"] = context["task_instance"].start_date
    data["END_DATE"] = context["task_instance"].end_date
    data["RUN_TYPE"] = context["dag_run"].run_type
    data["DAG_EXECUTION_AT"] = context["dag_run"].execution_date

    with snowflake_connection() as conn:
        conn.cursor().execute(f"use warehouse {warehouse};")
        conn.cursor().execute(f"use schema {raw_db}.{schema};")
        conn.cursor().execute(f"use ROLE {role};")
        res = conn.cursor().execute("select current_role();")
        res2 = conn.cursor().execute("select current_database();")
        logging.info(f"CURRENT ROLE: {res.fetchone()}")
        logging.info(f"CURRENT DB: {res2.fetchone()}")
        write_pandas(
            conn=conn,
            df=data,
            database=raw_db,
            schema=schema,
            table_name=table_name,
            auto_create_table=True,
            use_logical_type=True,
        )


def execute_query(
    query,
    returns_results: bool = False,
    log: str = "Query successfully executed",
    database: str = None,
    role: str = None,
    warehouse: str = None,
    data: list[tuple] = None,
):
    """
    Executes the given query/queries. If query is a str, the query will be executed and can return results.
    If the query is a list of strings, all the queries will be executed in one session and cannot return results.
    The role parameter sets the session role to execute the query.
    If the role is provided, make sure to also provide the warehouse.
    Make sure the role has privileges on the warehouse.
    If the data parameter is set, the query string will be executed with executemany().
    Returns a list of dictionaries if returns_results = True
    """
    try:
        with snowflake_connection() as con:
            cursor = con.cursor()
            if role:
                cursor.execute(f"USE ROLE {role}")
            if warehouse:
                cursor.execute(f"USE WAREHOUSE {warehouse}")
            if database:
                cursor.execute(f"USE DATABASE {database}")
            if isinstance(query, str):
                logging.info(query)
                if data:
                    results = cursor.executemany(query, data)
                else:
                    results = cursor.execute(query)
                if returns_results:
                    rows = results.fetchall()
                    # Get column names from the cursor description
                    column_names = [desc[0] for desc in results.description]
                    # Create a list of dictionaries
                    result_list = [dict(zip(column_names, row)) for row in rows]

                    return result_list

            elif isinstance(query, list):
                result_list = [] if returns_results else None
                for idx, qry in enumerate(query):
                    results = cursor.execute(qry)
                    if returns_results:
                        rows = results.fetchall()
                        # Get column names from the cursor description
                        column_names = [desc[0] for desc in results.description]
                        result_list.append(
                            [dict(zip(column_names, row)) for row in rows]
                        )
                    logging.info(f"executed query {idx+1}/{len(query)} successfully")
                return result_list
            else:
                raise ValueError("query is neither a string or a list of strings")

            logging.info(log)

    except snowflake.connector.errors.ProgrammingError as e:
        error = f"An error occurred while executing the query: {e}"
        raise Exception(error)


def drop_table(
    db: str, schema: str, table_name: str, role: str = None, warehouse: str = None
):
    """
    Drops the given table
    """
    drop_qry = f"DROP TABLE IF EXISTS {db}.{schema}.{table_name}"
    execute_query(
        query=drop_qry,
        log=f"{db}.{schema}.{table_name} dropped successfully",
        role=role,
        warehouse=warehouse,
    )


def create_table_from_file(
    db: str, schema: str, table_name: str, file_location: str, file_type: str
):
    """Creates a table based on a file.
    Current supported file types: JSON, CSV
    """

    file_format = FILE_TYPE_MAP.get(file_type.upper())
    if not file_format:
        raise ValueError(
            f"Invalid file_type! Available file types: {','.join(FILE_TYPE_MAP.keys())}"
        )
    qry = [
        f"use database {db}",
        rf"""
            create table if not exists {db}.{schema}.{table_name}
            using template (
            select  REGEXP_REPLACE(array_agg(object_construct(*))::varchar,$$NUMBER\(\d+, \d*\)$$, 'NUMBER')
                from table(
                    infer_schema(
                        location=>'{file_location}',
                        file_format=>'{file_format}',
                        IGNORE_CASE => TRUE
                    )
                )
            )
            """,
    ]
    return qry


def create_table(
    db: str,
    schema: str,
    table_name: str,
    cols_dict: dict = None,
    file_location: str = None,
    file_type: str = None,
    drop_first: bool = False,
    role: str = None,
    warehouse: str = None,
    special_cols: list = None,
):
    """
    Creates a table db.schema.table_name with the following steps
        - Drops the table first if drop_first = True
        - If cols_dict has been provided, creates the table with columns defined in cols dict
        - If csv_file_location has been provided, creates the table with columns as defined on the csv in S3
    """
    if not cols_dict and not file_location:
        raise ValueError("Provide cols_dict or file_location to get table columns")
    elif cols_dict and file_location:
        raise ValueError("Provide either cols_dict or file_location")
    elif file_location and not file_type:
        raise ValueError(
            "Provide file_type to create table from file. Supported types: CSV, JSON."
        )
    elif cols_dict:
        cols_sql = []
        special_cols = [col.upper() for col in special_cols] if special_cols else []
        for col, data_type in cols_dict.items():
            if col.upper() in special_cols:
                cols_sql.append(f'"{col.upper()}" {data_type.upper()}')
            else:
                cols_sql.append(f"{col.upper()} {data_type.upper()}")

        qry = f"""
            CREATE TABLE IF NOT EXISTS {db}.{schema}.{table_name}
            ({", ".join(cols_sql)});
        """
    else:
        qry = create_table_from_file(db, schema, table_name, file_location, file_type)
    if drop_first:
        drop_table(
            db=db, schema=schema, table_name=table_name, role=role, warehouse=warehouse
        )
    logging.info(f"Running the query: {qry}")
    execute_query(
        query=qry,
        log=f"{db}.{schema}.{table_name} created/already exists",
        role=role,
        warehouse=warehouse,
    )


def load_delta_table(
    task_id: str, ti, key: str = "return_value", warehouse: str = None, role: str = None
):
    """
    Loads a delta table from S3 using the queries pulled from Xcom using the task_id and key provided
    Assumes that the target table already exists and has the same name as the S3 file.

    """
    copy_query = ti.xcom_pull(task_ids=task_id, key=key)
    logging.info(f"Preparing to run query: {copy_query}")
    query_list = copy_query.split(";")
    # for idx, query in enumerate(query_list):
    execute_query(
        query=query_list,
        warehouse=warehouse,
        role=role,
        log="Successfully executed all queries",
    )


def insert_delta_data(
    db: str,
    table_name: str,
    unique_key: Any,
    update_ts_col: str = None,
    special_cols: list = None,
    warehouse: str = None,
    role: str = None,
    strategy: str = "insert",
):
    """
    Inserts data from delta table to the main table.
    Assumes that;
        - unique_key is unique in the main and delta tables. This can be a str (one column) or a list (several columns)
        - the delta table has the same name as the main table but has the prefix _delta
        - the two tables have the same structure, but main table has two extra columns _audit_created_date
            and _audit_created_by
        - if update_ts_col in not provided, only records missing in main table will be inserted
        - if update_ts_col is provided, in addition to adding missing columns, records with a newer update_ts_col
            in the delta table will be updated in the main table
    """
    delta_column_names = get_table_column_names(
        database=db, schema_name="API", table_name=f"{table_name}_delta"
    )
    delta_col_str = ", ".join(f'"{col}"' for col in delta_column_names)
    prefixed_delta_cols_str = ", ".join(f'delta."{col}"' for col in delta_column_names)
    unique_keys = unique_key.split(", ") if isinstance(unique_key, str) else unique_key
    special_cols = (
        [c.upper() for c in special_cols] if special_cols else []
    )  # col names that are sql reserved words
    delta_col_names_with_special = [
        f'"{col}"' if col.upper() in special_cols else col for col in delta_column_names
    ]

    insert_template = Template(
        """
        insert into {{ db }}.API.{{table_name}} ({{ delta_col_str }}, _audit_created_date, _audit_created_by)
        select
            {{ prefixed_delta_cols_str }},
            current_timestamp() as _audit_created_date,
            'AIRFLOW' as _audit_created_by
        from {{ db }}.API.{{ table_name }}_delta as delta
        left join {{ db }}.API.{{ table_name }} as main
            on true
            {% for key in unique_keys %}
                and delta.{{ key }} = main.{{ key }}
            {% endfor %}
        where true
            {% for key in unique_keys %}
                and main.{{ key }} is null
            {% endfor %}
        """
    )

    merge_template = Template(
        """
        merge into {{ db }}.API.{{ table_name }} as main
        using {{ db }}.API.{{ table_name }}_delta as delta
        on {% for key in unique_keys %}
            delta.{{ key }} = main.{{ key }} {% if not loop.last %} and {% endif %}
        {% endfor %}

        when not matched then
            insert ({{ delta_col_str }}, _audit_created_date, _audit_created_by)
            values ({{ prefixed_delta_cols_str }}, current_timestamp(), 'AIRFLOW')

        {% if update_ts_col %}
        when matched and delta.{{ update_ts_col }} > main.{{ update_ts_col }} then
            update set
            {% for col in delta_column_names %}
                main.{{ col }} = delta.{{ col }},
            {% endfor %}
            main._audit_created_date = current_timestamp(),
            main._audit_created_by = 'AIRFLOW'
        {% endif %}
        """
    )
    template_vars = {
        "db": db,
        "table_name": table_name,
        "delta_col_str": delta_col_str,
        "prefixed_delta_cols_str": prefixed_delta_cols_str,
        "unique_keys": unique_keys,
        "delta_column_names": delta_col_names_with_special,
        "update_ts_col": update_ts_col,
    }

    if strategy == "insert":
        query = insert_template.render(**template_vars)
    elif strategy == "merge":
        query = merge_template.render(**template_vars)
    else:
        raise ValueError("Invalid strategy. Available strategies: insert, merge")

    logging.info(f"Preparing merge, runing query: {query}")
    execute_query(
        query=query,
        warehouse=warehouse,
        role=role,
        log="Load finished, rows successfully inserted.",
    )


def dedup_table(
    db: str,
    schema: str,
    table_name: str,
    unique_keys: list,
    order_by: str,
    warehouse: str = None,
    role: str = None,
):
    """
    Dedup a table based on a list of unique keys and an order by clause used to determine which rows to keep
    """
    dedup_query = f"""
        create or replace table {db}.{schema}.{table_name}_dedup as (
            select
                *
            from {db}.{schema}.{table_name}
            qualify row_number() over (partition by {', '.join(unique_keys)} order by {order_by}) = 1
        )
    """
    queries = [
        f"USE DATABASE {db}",
        f"USE SCHEMA {schema}",
        dedup_query,
        f"DROP TABLE IF EXISTS {db}.{schema}.{table_name}",
        f"ALTER TABLE {db}.{schema}.{table_name}_dedup RENAME TO {db}.{schema}.{table_name}",
    ]

    execute_query(queries, warehouse=warehouse, role=role)


def bulk_insert(sql: str, values: List[Tuple]):
    """
    Takes in an insert SQL statement with placeholders(%s) and a list of tuples to be inserted as values and inserts the
    data into snowflake.
    """
    try:
        with snowflake_connection() as con:
            cursor = con.cursor()
            cursor.executemany(sql, values)
            con.commit()
            logging.info(
                f"Insert query {sql} executed successfully with the values {values}"
            )

    except snowflake.connector.errors.ProgrammingError as e:
        error = f"An error occurred while executing the query: {e}"
        raise Exception(error)


def put_file(
    local_file_path: str,
    internal_stage: str = "@~",
    log: str = "File PUT successfull!",
    overwrite: str = "TRUE",
):
    """
    Uploads a file from local storage to a Snowflake internal stage.
    Args:
        local_file_path: Path to the local file make sure the add the first '/'. e.g.: /tmp/file.json
    """
    logging.info(
        f"Uploading file {local_file_path} to Snowflake internal stage {internal_stage}."
    )
    sql = f"PUT file://{local_file_path} {internal_stage} OVERWRITE = {overwrite};"
    res = execute_query(sql, returns_results=True)[0]
    if res["status"] != "UPLOADED":
        raise FileExistsError(f"PUT Failed! The File was not uploaded. {res}")
    else:
        logging.info(log)
        return os.path.join(internal_stage, res["target"])


def remove_file_from_stage(filepath):
    """Removes a file from a stage."""
    sql = f"remove {filepath};"
    res = execute_query(sql, returns_results=True)
    logging.info(f"File {filepath} removed from Stage! {res}")
    execute_query(sql)


class SnowflakeLoader:
    def __init__(
        self,
        filepath: str,
        full_table_name: str,
        file_format: str,
        stage: str = "@~",
        is_delta_load: str = False,
        add_audit_cols: bool = False,  # If set to true will add the col inserted_at to the table.
        role: str = "LOADER" if is_prod() else "DEVELOPER"
    ) -> None:
        if len(full_table_name.split(".")) != 3:
            raise AssertionError(
                "Wrong table_name format. Use a fully qualified table name: <db>.<schema>.<table>"
            )
        self.filepath = filepath
        self.full_table_name = (
            f"{full_table_name}_delta" if is_delta_load else full_table_name
        )
        self.file_format = file_format
        self.stage = stage
        self.is_delta_load = is_delta_load
        self.add_audit_cols = add_audit_cols
        table_name_split = full_table_name.split(".")
        self.db = table_name_split[0]
        self.schema = table_name_split[1]
        self.table_name = table_name_split[2]
        self.role = role
        self.warehouse = "LOADING" if is_prod() else "DEV"

    def load_stage(self):
        return put_file(self.filepath, self.stage)

    def create_table(self, stage_file_path):
        table_name = self.table_name
        if self.is_delta_load:
            table_name += "_delta"
        create_table(
            db=self.db,
            schema=self.schema,
            table_name=table_name,
            file_location=stage_file_path,
            file_type=self.file_format,
            drop_first=True,
            role=self.role,
            warehouse=self.warehouse,
        )
        if self.add_audit_cols:
            logging.info("Adding Audit column inserted_at")
            sql = [
                f"use {self.db}.{self.schema}",
                f"alter table {self.full_table_name} add inserted_at timestamp_ntz",
            ]
            execute_query(sql, role=self.role, warehouse=self.warehouse)

    def load_table(self, stage_file_path: str):
        file_format = FILE_TYPE_MAP[self.file_format]
        audit = ""
        if self.add_audit_cols:
            audit = """INCLUDE_METADATA = (
                inserted_at = METADATA$START_SCAN_TIME)"""
        logging.info(
            f"Loading data from {stage_file_path} into table {self.full_table_name}"
        )
        sql = [
            f"""use {self.db}.{self.schema};""",
            f"""
                copy into {self.full_table_name}
                from {stage_file_path}
                FILE_FORMAT = (FORMAT_NAME = '{file_format}')
                MATCH_BY_COLUMN_NAME='CASE_INSENSITIVE'
                PURGE = TRUE
                {audit};
            """,
        ]
        execute_query(sql, role=self.role, warehouse=self.warehouse)

    def load(self):
        stage_file_path = self.load_stage()
        self.create_table(stage_file_path)
        self.load_table(stage_file_path=stage_file_path)


def add_new_api_cols(
    ti,
    database: str,
    schema: str,
    table_name: str,
    csv_headers_task: str,
    csv_headers_xcom_key: str,
    role: str = None,
):
    """
    Funtion to add new columns to API ingestion table names if a new column is added in the API.
    Compares a given table column names and the csv headers after getting data from the API.
    Args
        - ti: DAG task instance
        - database: The table Database.
        - schema: The table Schema.
        - table_name: The table's name.
        - csv_headers_task: The task in the DAG that publishes the csv headers.
        - csv_headers_xcom_key: the key used to get csv headers from xcoms.

    """
    current_cols = get_table_column_names(
        database=database, schema_name=schema, table_name=table_name
    )
    current_cols_set = {col.lower() for col in current_cols}
    csv_headers = ti.xcom_pull(task_ids=csv_headers_task, key=csv_headers_xcom_key)
    csv_headers_set = {str(col).lower().replace('"', "") for col in csv_headers}
    new_cols = csv_headers_set - current_cols_set
    if new_cols:
        log.info(f"found new columns in the API {new_cols}")
        for col in new_cols:
            add_column(
                database=database,
                schema_name=schema,
                table_name=table_name,
                col_name=col,
                role=role,
            )


def get_ae_oncall() -> list:
    """
    Get the oncall for the AE team.
    """
    query = """
        select
            slack_user_id
        from transformation.seeds.ae_pipeline_schedule
        where date_trunc(week, assignment_start_date) = date_trunc(week, current_date)
    """
    result = execute_query(query, returns_results=True)
    oncall_users = [user["SLACK_USER_ID"] for user in result]

    return oncall_users


def create_snowflake_stream(
    snowflake_role: str,
    snowflake_warehouse: str,
    snowflake_database: str,
    snowflake_schema: str,
    snowflake_table: str,
    force_replace: bool = False
) -> bool:
    """
    This function is responsible for creating the Snowflake stream associated to the given
    table, the stream will be automatically created as STREAM_<TABLE_NAME>.

    Args:
        snowflake_role (str): The name of the Snowflake role to perform the stream creation.
        snowflake_warehouse (str): The name of the Snowflake warehouse to be used to to process the creation command.
        snowflake_database (str): Snowflake's target database.
        snowflake_schema (str): Snowflake's target schema.
        snowflake_table (str): Snowflake's target table.
        force_replace (bool): A boolean flag which when it's true, the stream is recreated.
    Returns:
        bool: A boolean flag which is true when created successfully.
    """

    try:
        full_snowflake_stream_name = (
            f"{snowflake_database.upper()}.{snowflake_schema.upper()}.STREAM_{snowflake_table.upper()}"
        )
        full_snowflake_table_name = (
            f"{snowflake_database.upper()}.{snowflake_schema.upper()}.{snowflake_table.upper()}"
        )

        logging.info(
            f"SnowflakeUtils.create_snowflake_stream Creating the Snowflake stream {full_snowflake_stream_name} "
            f"pointing to {full_snowflake_table_name}."
        )

        snowflake_create_stream_ddl = f"""
            create {'or replace' if force_replace else ''}
            stream {'if not exists' if not force_replace else ''} {full_snowflake_stream_name}
            on table {full_snowflake_table_name}
            show_initial_rows = true
            comment = 'A Snowflake Stream to handle {full_snowflake_table_name} table changes.';
        """

        execute_query(
            query=snowflake_create_stream_ddl,
            role=snowflake_role,
            warehouse=snowflake_warehouse
        )

        return True
    except Exception as ex:
        raise RuntimeError(
            f"SnowflakeUtil.create_snowflake_stream Error on creation the Snowflake stream {full_snowflake_stream_name}"
            f". Details: {ex}."
        )


def execute_lazy_query(
    snowflake_query: str,
    fetch_size: int = 1000,
    snowflake_role: str = None,
    snowflake_warehouse: str = None
):
    """
    This function queries data from Snowflake and returns a cursor
    to be fetched manually by the consumer, returning the cursor
    as an yeild attribute which makes possible to use this function
    with context mangement.

    Args:
        fetch_size (str): The number of records to be fetched from Snowflake on each evaluation.
        snowflake_query (str): A string containg the query to be executed to Snowflake.
        snowflake_role (str): The Snowflake role to be used to executed the
                                given SQL operations. Default: None.
        snowflake_warehouse (str): The Snowflake warehouse to be used to execute the
                                    given SQL operations. Default: None.

    Returns:
        yield SnowflakeCursor
    """

    try:

        with snowflake_connection() as connection:

            snowflake_cursor = connection.cursor()

            if "SELECT" not in snowflake_query.upper():
                raise AttributeError(
                    "Only SELECT statements are allowed when using the function execute_lazy_query."
                    "Please, review your SQL instruction and try again."
                )

            if snowflake_role:
                snowflake_cursor.execute(f"USE ROLE {snowflake_role};")

            if snowflake_warehouse:
                snowflake_cursor.execute(f"USE WAREHOUSE {snowflake_warehouse};")

            snowflake_cursor.execute(snowflake_query)

            if snowflake_cursor.rowcount == 0:
                return None

            query_results = snowflake_cursor.fetchmany(size=fetch_size)

            result_columns = [
                description[0] for description in snowflake_cursor.description
            ]

            while query_results:
                query_results = [dict(zip(result_columns, record)) for record in query_results]

                yield query_results

                query_results = snowflake_cursor.fetchmany(size=fetch_size)

    except Exception as ex:
        raise RuntimeError(
            f"There was an error when executing the Snowflake query. Details: {ex}"
        )
    finally:
        snowflake_cursor.close()

# ------------------------END OF LEGACY CODE, NEW CHANGES TO BE DONE BEFORE START OF LEGACY CODE-----------------------#

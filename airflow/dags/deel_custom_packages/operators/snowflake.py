from airflow.models.baseoperator import BaseOperator
from airflow.utils.decorators import apply_defaults
from datetime import datetime
from deel_custom_packages.utils.airflow_utils import log, run_in_parallel
from deel_custom_packages.utils.snowflake_utils import sf_prod_conn, sf_dev_conn
from functools import partial
import json
import random
import re
import time


class SnowflakeObjectSyncOperator(BaseOperator):
    """
    SnowflakeObjectSyncOperator is a custom Apache Airflow operator designed to synchronize
    database objects (e.g., tables, schemas, databases) between two Snowflake accounts.

    Attributes:
        object_name (str): The name of the object to synchronize (e.g., table name).
        role (str): The Snowflake role to use for executing queries.
        warehouse (str): The Snowflake warehouse to use for executing queries.
        insert_method (str): The method for inserting data into the target account.
            Options are "truncate" or "append".
        object_type (str): The type of the object to synchronize (default is "TABLE").
        source_sf_account (str): The source Snowflake account identifier (default is "PROD").
        target_sf_account (str): The target Snowflake account identifier (default is "DEV").

    Methods:
        execute():
            Executes the synchronization process by generating and running the necessary DDL
            statements to create or update the target objects.

        _extract_query_metadata(query: str) -> dict:
            Extracts metadata (e.g., object type, schema, table) from a CREATE OR REPLACE SQL statement.

        _get_ddl(object_type: str, object_name: str) -> dict:
            Retrieves the DDL statements for the specified object from the source account and
            prepares them for execution in the target account.

        _get_table_columns(conn: str, database: str):
            Retrieves the column definitions for all tables in the specified database and connection.

        _check_table_exists(database: str, schema: str, table_name: str) -> bool:
            Checks if a table exists in the target Snowflake account and verifies if its column
            definitions match the source table.

    Usage:
        This operator is intended to be used in Airflow DAGs to automate the synchronization
        of Snowflake objects between environments (e.g., from production to development).
    """
    @apply_defaults
    def __init__(
        self,
        object_name: str,
        source_role: str,
        target_role: str,
        source_warehouse: str,
        target_warehouse: str,
        insert_method: str,
        object_type: str = "TABLE",
        source_sf_account: str = "PROD",
        target_sf_account: str = "DEV",
        *args, **kwargs
    ):
        super().__init__(*args, **kwargs)
        self.object_name = object_name.upper()
        self.object_type = object_type.upper()
        self.source_conn = sf_prod_conn if source_sf_account == "PROD" else None
        self.target_conn = sf_dev_conn if target_sf_account == "DEV" else None
        self.source_role = source_role
        self.target_role = target_role
        self.source_warehouse = source_warehouse
        self.target_warehouse = target_warehouse
        self.insert_method = insert_method
        self.source_col_types = {}
        self.target_col_types = {}

    def execute(self):
        failed_views = []
        execution_failed = False
        ddls = self._get_ddl(self.object_type, self.object_name)
        target_query_executor = partial(
            self._execute_target_conn_query_with_failure_collection,
            role=self.target_role,
            warehouse=self.target_warehouse
        )

        if ddls["create_db"]:
            run_in_parallel(func=target_query_executor,  args=ddls["create_db"], task_name="Create Database")

        if ddls["create_schemas"]:
            run_in_parallel(func=target_query_executor, args=ddls["create_schemas"], task_name="Create Schema")

        if ddls["create_tables"]:
            remaining = ddls["create_tables"]
            retry_wait = 15
            max_all_fail_retries = 5
            all_fail_count = 0

            while True:
                """
                Executes CREATE TABLE DDLs with retries:
                - Retries failed queries.
                - If all queries fail in a pass, retry up to `max_all_fail_retries` times.
                - If any query succeeds, reset the retry counter.
                """
                log.info(f"Executing {len(remaining)} CREATE TABLE queries.")
                results = run_in_parallel(func=target_query_executor, args=remaining, task_name="Create Table")
                failed = [q for q in results if isinstance(q, str)]
                if not failed:
                    log.info("✅ All table creation queries succeeded.")
                    break

                if len(failed) == len(remaining):
                    all_fail_count += 1
                    if all_fail_count >= max_all_fail_retries:
                        log.error(f"❌ All queries failed in {all_fail_count} consecutive attempts. Giving up.")
                        execution_failed = True
                        break
                    else:
                        log.warning(
                            f"⚠️ All {len(remaining)} queries failed (attempt {all_fail_count}/{max_all_fail_retries})."
                            f" Retrying in {retry_wait} seconds..."
                        )
                        time.sleep(retry_wait)
                else:
                    log.warning(
                        f"↻ {len(failed)} of {len(remaining)} queries failed. "
                        f"Retrying failed queries after {retry_wait} seconds..."
                    )
                    time.sleep(retry_wait)
                    all_fail_count = 0

                remaining = failed

        if ddls["create_views"]:
            try:
                run_in_parallel(func=target_query_executor, args=ddls["create_views"], task_name="Create View")
            except Exception as e:
                log.error(f"Error creating view: {e}")
                failed_views.append(ddls["create_views"])

        if execution_failed:
            raise Exception("❌ One or more queries failed.")

        log.info(f"Failed views: {failed_views}")

    def _extract_query_metadata(self, query: str) -> dict:
        """
        Extracts object metadata from a CREATE OR REPLACE SQL statement.

        :param query: The SQL statement as a string.
        :return: A dictionary with object_type, is_transient, database, schema, and table keys.
        """
        query_clean = " ".join(query.strip().split())

        patterns = {
            "object_type": r"(?i)create\s+or\s+replace\s+(?:transient\s+)?(?:materialized\s+)?(\w+)",
            "schema": r"(?i)create\s+or\s+replace\s+schema\s+([a-zA-Z0-9_]+\.[a-zA-Z0-9_]+)",
            "table": r"(?i)create\s+or\s+replace\s+(?:transient\s+)?(?:table)\s+([a-zA-Z0-9_]+\.[a-zA-Z0-9_]+\.[a-zA-Z0-9_]+)"  # noqa
        }

        metadata = {
            "object_type": None,
            "schema": None,
            "table": None,
        }
        for key, pattern in patterns.items():
            match = re.search(pattern, query_clean, re.IGNORECASE)
            if match:
                metadata[key] = match.group(1).upper()

        return metadata

    def _get_ddl(self, object_type: str, object_name: str):
        """
        Gets all the ddl for the specified object
        For database and schema, we change the ddl to create if not exists
        For tables, we check if the table exists in the target account
        and if it does, we skip the creation
        For all other objects, we just return the ddl
        """
        query = f"SELECT GET_DDL('{object_type}', '{object_name}', TRUE) AS ddl"
        results = self.source_conn.execute_query(query, returns_results=True, role=self.source_role)
        create_views = []
        create_database = []
        create_schemas = []
        create_tables = []
        all_other_objects = []
        r = results[0]["DDL"].split(";\n")
        for query in r:
            query = query.strip()
            metadata = self._extract_query_metadata(query)
            object_type = metadata.get("object_type")

            if object_type == "VIEW":
                create_views.append(query)

            if object_type == "DATABASE":
                qry = query.upper().replace("CREATE OR REPLACE DATABASE", "CREATE DATABASE IF NOT EXISTS")
                create_database.append(qry)
            elif object_type == "SCHEMA":
                qry = query.upper().replace("CREATE OR REPLACE SCHEMA", "CREATE SCHEMA IF NOT EXISTS")
                create_schemas.append(qry)
            elif object_type == "TABLE":
                qry = self._clean_table_ddl(query)
                if self.insert_method == "truncate":
                    create_tables.append(qry)
                elif self.insert_method == "append":
                    full_table_name = metadata.get("table")
                    database, schema, table = full_table_name.split(".")
                    exists = self._check_table_exists(database, schema, table)
                    if not exists:
                        create_tables.append(qry)
                else:
                    raise ValueError(f"Invalid insert method: {self.insert_method}")
            else:
                all_other_objects.append(query)

        all_other_objects = ";\n".join(all_other_objects)

        log.info(f"# create_database: {len(create_database)}")
        log.info(f"# create_schemas: {len(create_schemas)}")
        log.info(f"# create_tables: {len(create_tables)}")
        log.info(f"# all_other_objects: {len(all_other_objects)}")

        return {
            "create_db": create_database,
            "create_schemas": create_schemas,
            "create_tables": create_tables,
            "create_views": create_views,
            "all_other_objects": all_other_objects,
        }

    def _clean_table_ddl(self, ddl: str) -> str:
        """
        Cleans table ddl. Currently, it
            - removes foreign key constraints
            - removes table comments
        """
        lines = ddl.splitlines()
        cleaned = []
        for line in lines:
            lower_stripped_line = line.strip().lower()
            if lower_stripped_line.startswith("foreign key"):
                continue
            elif lower_stripped_line.startswith(")comment"):
                cleaned.append(")")
            else:
                cleaned.append(line)

        for i in reversed(range(len(cleaned))):
            line = cleaned[i].strip()
            if line.endswith(')') or line.endswith(');'):
                for j in reversed(range(i)):
                    content = cleaned[j].strip()
                    if content:  # skip empty lines
                        if content.endswith(','):
                            cleaned[j] = cleaned[j].rstrip(', ')
                        break
                break

        return "\n".join(cleaned)

    def _get_table_columns(self, conn: str, database: str):
        """
        Get the columns of a table in the specified Snowflake account.
        """
        if conn == "source":
            sf_conn = self.source_conn
            sf_role = self.source_role
        elif conn == "target":
            sf_conn = self.target_conn
            sf_role = self.target_role
        else:
            raise ValueError(f"Invalid connection: {conn}")

        query = f"""
            SELECT
                table_catalog as database,
                table_schema,
                table_name,
                column_name,
                data_type,
            FROM {database}.information_schema.columns
            ORDER BY 1,2,3,4,5
        """
        return sf_conn.execute_query(query, returns_results=True, role=sf_role)

    def _check_table_exists(self, database: str, schema: str, table_name: str):
        """
        Check if a table exists in the target Snowflake account.
        """
        database = database.upper()
        schema = schema.upper()
        table_name = table_name.upper()

        if database not in self.source_col_types:
            self.source_col_types[database] = self._get_table_columns(conn="source", database=database)

        if database not in self.target_col_types:
            self.target_col_types[database] = self._get_table_columns(conn="target", database=database)

        source_table_cols = [
            col for col in self.source_col_types[database]
            if col["TABLE_SCHEMA"] == schema and col["TABLE_NAME"] == table_name
        ]
        target_table_cols = [
            col for col in self.target_col_types[database]
            if col["TABLE_SCHEMA"] == schema and col["TABLE_NAME"] == table_name
        ]

        if source_table_cols and target_table_cols and source_table_cols == target_table_cols:
            log.info(f"Table {database}.{schema}.{table_name} exists in target account.")
            return True
        else:
            log.info(f"Table {database}.{schema}.{table_name} does not exist or cols do not match in target account.")
            return False

    def _execute_target_conn_query_with_failure_collection(self, query: str, role: str, warehouse: str):
        try:
            return self.target_conn.execute_query(query, returns_results=True, role=role, warehouse=warehouse)
        except Exception as e:
            log.error(f"Failed to execute query: {query}")
            log.error(f"Error: {e}")
            return query


class SnowflakeFakerOperator(BaseOperator):
    """
    SnowflakeFakerOperator is a custom Apache Airflow operator designed to generate
    and load fake data into Snowflake tables. It supports generating data for tables, schemas,
    or entire databases, and handles various Snowflake data types, including JSON-like types.

    Attributes:
        object_name (str): The fully qualified name of the Snowflake object (database, schema, or table)
            for which fake data will be generated.
        object_type (str): The type of the Snowflake object. Can be "DATABASE", "SCHEMA", or "TABLE".
        rows_to_insert (int): The number of rows of fake data to generate for each table.
        role (str): The Snowflake role to use for executing queries.
        warehouse (str): The Snowflake warehouse to use for executing queries.
        tables (list): A list of fully qualified table names fetched from Snowflake.
        table_columns (dict): A dictionary containing the schema of tables, where keys are table names
            and values are column details.
        json_data_types (list): A list of Snowflake data types that are JSON-like (e.g., VARIANT, OBJECT, ARRAY).

    Methods:
        execute(): Executes the operator by fetching tables, generating fake data, and loading it into Snowflake.
        _get_tables() -> list: Fetches the list of tables from Snowflake based on the object type and name.
        _fetch_table_schema() -> dict: Fetches the schema of tables from Snowflake
            including column names and data types.
        _faker_mapper(col_details: dict): Maps a column's data type to a corresponding Faker func to generate fake data.
        _generate_fake_data(full_table_name: str) -> list: Generates fake data for a given table based on its schema.
        _load_data(full_table_name: str): Loads the generated fake data into the specified Snowflake table,
            handling JSON-like data types if necessary.
    """
    def __init__(
        self,
        object_name: str,
        object_type: str,
        rows_to_insert: int,
        role: str,
        warehouse: str,
        *args, **kwargs
    ):
        """
        Initializes the Snowflake_faker instance.
        Args:
            table_name (str):  The fully qualified table name name of the table for which fake data will be generated.
            rows_to_insert (int, optional): The number of rows of fake data to generate. Defaults to 100.
        """
        super().__init__(*args, **kwargs)
        self.object_name = object_name
        self.object_type = object_type
        self.rows_to_insert = rows_to_insert
        self.role = role
        self.warehouse = warehouse
        self.tables = []
        self.table_columns = {}
        self.json_data_types = ["VARIANT", "OBJECT", "ARRAY"]

    def execute(self):
        self.tables = self._get_tables()
        self.table_columns = self._fetch_table_schema()
        run_in_parallel(
            func=self._load_data,
            args=self.tables,
            max_workers=10,
            task_name="Data Load",
        )

    def _get_tables(self) -> list:
        """
        Fetches the list of tables from Snowflake.
        Returns:
            list: A list of fully qualified table names.
        """
        database = self.object_name.split(".")[0]
        sql = f"""
        SELECT
            table_catalog || '.' || table_schema || '.' || table_name as full_table_name
        FROM {database}.INFORMATION_SCHEMA.tables
        WHERE TABLE_TYPE = 'BASE TABLE'
        """
        if self.object_type == "DATABASE":
            pass

        elif self.object_type == "SCHEMA":
            database, schema = self.object_name.split(".")
            sql += f"""
            AND TABLE_SCHEMA = upper('{schema}')
            """

        elif self.object_type == "TABLE":
            database, schema, table = self.object_name.split(".")
            sql += f"""
            AND TABLE_SCHEMA = upper('{schema}')
            AND TABLE_NAME = upper('{table}')
            """

        res = sf_dev_conn.execute_query(sql, returns_results=True, role=self.role, warehouse=self.warehouse)

        return [row["FULL_TABLE_NAME"] for row in res]

    def _fetch_table_schema(self) -> dict:
        """
        Fetches the schema of the table from Snowflake.
        Returns:
            dict: A dictionary where keys are column names and values are data types.
        """
        database = self.object_name.split(".")[0]
        sql = f"""
            SELECT
                table_catalog || '.' || table_schema || '.' || table_name as full_table_name,
                object_agg(
                    COLUMN_NAME,
                    object_construct(
                        'DATA_TYPE', DATA_TYPE, 'CHARACTER_MAXIMUM_LENGTH', CHARACTER_MAXIMUM_LENGTH,
                        'NUMERIC_PRECISION', NUMERIC_PRECISION, 'NUMERIC_SCALE', NUMERIC_SCALE
                    )
                ) as col_details
            FROM {database}.INFORMATION_SCHEMA.columns
            WHERE TRUE
        """
        if self.object_type == "DATABASE":
            pass

        elif self.object_type == "SCHEMA":
            database, schema = self.object_name.split(".")
            sql += f"""
            AND TABLE_SCHEMA = upper('{schema}')
            """

        elif self.object_type == "TABLE":
            database, schema, table = self.object_name.split(".")
            sql += f"""
            AND TABLE_SCHEMA = upper('{schema}')
            AND TABLE_NAME = upper('{table}')
            """

        sql += """
            GROUP BY 1
            ORDER BY 1
        """

        res = sf_dev_conn.execute_query(sql, returns_results=True, role=self.role, warehouse=self.warehouse)

        schema = {row["FULL_TABLE_NAME"]: json.loads(row["COL_DETAILS"]) for row in res}

        return schema

    def _faker_mapper(self, col_details: dict):
        """Maps a column data type to a faker function."""
        from faker import Faker
        if not col_details:
            raise ValueError("Column details are empty or invalid.")
        fake = Faker()

        def _fake_text(length: int = 5):
            return fake.text(length)

        def _fake_number(precision, scale):
            precision = 12 if precision > 12 else precision
            numerify_string = f"{'#' * (precision - scale)}.{'#' *  scale}"
            return round(float(fake.numerify(text=numerify_string)), scale)

        def _fake_list(length: int = 5):
            fake_list = [fake.word() for _ in range(length)]
            return json.dumps(fake_list)

        def _fake_dict(length: int = 5):
            fake_dict = {f"column_{i}": fake.word() for i in range(length)}
            return json.dumps(fake_dict)

        type_mapping = {
            "ADDRESS": fake.address,
            "ARRAY": lambda: _fake_list(),
            "BIGINT": lambda: random.randint(1, 100000000),
            "BOOLEAN": lambda: random.choice([True, False]),
            "COUNTRY": fake.country,
            "DATE": fake.date,
            "DATETIME": lambda: fake.date_time_between(
                datetime(2022, 1, 1), datetime.now()
            ).strftime("%Y-%m-%d %H:%M:%S.%f"),
            "EMAIL": fake.email,
            "FLOAT": lambda: round(random.uniform(1.0, 1000.0), 2),
            "INTEGER": lambda: random.randint(1, 10000),
            "NAME": fake.name,
            "NUMBER": lambda: _fake_number(
                col_details["NUMERIC_PRECISION"], col_details["NUMERIC_SCALE"]
                ),
            "OBJECT": lambda: _fake_dict(),
            "PHONE": fake.phone_number,
            "REVENUE": lambda: round(random.uniform(1.0, 1000000.0), 2),
            "TEXT": lambda: _fake_text(),
            "TIMESTAMP_LTZ": lambda: fake.date_time_between(
                datetime(2022, 1, 1), datetime.now()
            ).strftime("%Y-%m-%d %H:%M:%S.%f"),
            "TIMESTAMP_NTZ": lambda: fake.date_time_between(
                datetime(2022, 1, 1), datetime.now()
            ).strftime("%Y-%m-%d %H:%M:%S.%f"),
            "TIMESTAMP_TZ": lambda: fake.date_time_between(
                datetime(2022, 1, 1), datetime.now()
            ).strftime("%Y-%m-%d %H:%M:%S.%f"),
            "URL": fake.url,
            "UUID": fake.uuid4,
            "VARIANT": lambda: _fake_dict(),
            "VARCHAR": fake.word,
        }

        data_type = col_details["DATA_TYPE"]
        if data_type in type_mapping:
            return type_mapping[data_type]()
        else:
            raise ValueError(f"Unsupported data type: {data_type}")

    def _generate_fake_data(self, full_table_name: str) -> list:
        """
        Generate fake data for a given table
        """
        data = []
        if full_table_name not in self.table_columns:
            self.table_columns = {**self.table_columns, **self._fetch_table_schema()}

        table_cols = self.table_columns[full_table_name]

        for _ in range(self.rows_to_insert):
            try:
                row = {
                    col_name: self._faker_mapper(col_details) for col_name, col_details in table_cols.items()
                }
                data.append(row)
            except Exception as e:
                raise Exception(f"Error generating fake data for {full_table_name}: {e}")

        return data

    def _load_data(self, full_table_name: str):
        """
        Loads data into a Snowflake table, with support for handling JSON data types by creating a temporary table.

        Args:
            full_table_name (str): The fully qualified name of the target table in the format "database.schema.table".

        Workflow:
            1. Generates fake data for the specified table.
            2. Checks if the table contains any JSON data types.
            3. If JSON data types are present:
                - Creates a temporary table with JSON columns converted to VARCHAR.
                - Inserts the generated data into the temporary table.
                - Transforms and loads the data from the temporary table into the target table.
                - Drops the temporary table after loading.
            4. If no JSON data types are present:
                - Directly inserts the generated data into the target table.

        Notes:
            - The method uses the `sf_dev_conn` object to interact with Snowflake for table creation, data insertion,
              and query execution.
            - The `self.role` and `self.warehouse` attributes are used for Snowflake session configuration.

        Raises:
            Any exception raised by the `sf_dev_conn` methods during table creation, data insertion, or query execution.
        """
        data = self._generate_fake_data(full_table_name=full_table_name)
        table_cols = self.table_columns[full_table_name]
        temp_table_name = f"{full_table_name}__FAKE_DATA_LOAD_TEMP"
        has_json = any(col["DATA_TYPE"] in self.json_data_types for col in table_cols.values())

        if has_json:
            log.info(f"Creating temp table {temp_table_name} for JSON data")
            database, schema, temp_table = temp_table_name.split(".")
            cols_dict = {
                f'"{name}"': "VARCHAR" if col["DATA_TYPE"] in self.json_data_types else col["DATA_TYPE"]
                for name, col in table_cols.items()
            }
            sf_dev_conn.create_table(
                db=database,
                schema=schema,
                table_name=temp_table,
                cols_dict=cols_dict,
                drop_first=True,
                role=self.role,
                warehouse=self.warehouse
            )

        columns = self.table_columns[full_table_name].keys()
        columns_quoted = [f'"{col}"' for col in columns]
        columns_str = ", ".join(columns_quoted)
        rows = [tuple(row[col] for col in columns) for row in data]
        values_placeholder = ", ".join(["%s"] * len(columns))
        insert_target = temp_table_name if has_json else full_table_name
        insert_sql = f"INSERT INTO {insert_target} ({columns_str}) VALUES ({values_placeholder})"

        sf_dev_conn.execute_query(
            query=insert_sql,
            data=rows,
            role=self.role,
            warehouse=self.warehouse,
            log=f"Inserted {len(rows)} rows into {insert_target}",
        )

        if has_json:
            log.info(f"Loading data into {full_table_name} from {temp_table_name}")
            select_cols = ""
            for col, col_details in table_cols.items():
                if col_details["DATA_TYPE"] in self.json_data_types:
                    select_cols += f'PARSE_JSON("{col}") AS "{col}", '
                else:
                    select_cols += f'"{col}", '

            queries = [
                f"INSERT INTO {full_table_name} ({columns_str}) SELECT {select_cols} FROM {temp_table_name}",
                f"DROP TABLE {temp_table_name}"
            ]

            sf_dev_conn.execute_query(queries, role=self.role, warehouse=self.warehouse)

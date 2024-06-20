from airflow.models.baseoperator import BaseOperator
from datetime import datetime, timedelta
from deel_custom_packages.operators.anonymization.queries import AnonQueries
from deel_custom_packages.utils.snowflake_utils import (
    create_table,
    execute_query,
    snowflake_connection,
    get_table_column_names,
)
from snowflake.connector.pandas_tools import write_pandas
from typing import Dict
import hashlib
import json
import logging
import os
import pandas as pd
import snowflake.connector

WAREHOUSE = os.getenv("SNOWFLAKE_RAW_WAREHOUSE", "AIRFLOW")
RAW_DB = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
ANALYTICS_DB = os.getenv("SNOWFLAKE_ANALYTICS_DB", "ANALYTICS")
ANALYTICS_DB_ROLE = os.getenv("SNOWFLAKE_ANALYTICS_DB_ROLE", "TRANSFORMER")
ANALYTICS_WAREHOUSE = os.getenv("SNOWFLAKE_ANALYTICS_WAREHOUSE", "AIRFLOW")


class AnonymizationTablesOperator(BaseOperator):
    """
    Takes in a fivetran connector and returns a list of dicts of tables that were updated in the last
    fivetran sync. Below is an example showing the expected structure of the dicts in the list.
        [
            {
                "TABLE_DATABASE": "DEV_RAW",
                "SCHEMA_NAME": "PUBLIC",
                "TABLE_NAME": "PROFILE",
                "PRIMARY_KEY": "ID",
                "COLUMN_POLICIES": "
                    [
                        {
                            "EMAIL": "pii"
                        },
                        {
                            "FIRST_NAME": "pii"
                        }
                        ]
                "
            }
        ]
    """
    def __init__(self, fivetran_connector: str, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.fivetran_connector = fivetran_connector

    def execute(self, context):
        """
        When called, it executes all the methods in the class
        """

        return self._get_anon_tables_to_refresh()

    def _get_anon_tables_to_refresh(self):
        """
        get all tables synced by fivetran and have an anon policy. Also return the list of PKs on the table
        """
        qry = AnonQueries.anon_tables_to_refresh(fivetran_connector=self.fivetran_connector, raw_db=RAW_DB)
        return execute_query(query=qry, returns_results=True, warehouse=WAREHOUSE)


class AnonymizationOperator(BaseOperator):
    """
    Anonymizes columns marked as pii in any table by
    - creating a _mapping table with a _rid column for every pii column. This table is "partitioned" by date
    - from the _mapping table, creates _anon tables dropping pii columns onad only keeping their respective _rid columns
    """
    def __init__(self, table: list[Dict], *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.table = table
        self.table_database = table['TABLE_DATABASE']
        self.schema_name = table['SCHEMA_NAME']
        self.table_name = table['TABLE_NAME']
        self.full_table_name_ = f"{table['TABLE_DATABASE']}.{table['SCHEMA_NAME']}.{table['TABLE_NAME']}"
        self.full_table_name = self.full_table_name_.lower()
        self.table_mapping = f"{self.full_table_name}_mapping"
        self.table_mapping_temp = f"{self.table_mapping}_temp"
        self.table_mapping_temp_df = f"{self.table_mapping_temp}_df"
        self.table_anon = f"{self.full_table_name}_anon"
        self.primary_keys = json.loads(table["PRIMARY_KEYS"])
        self.cols_with_policy_dict = json.loads(table["COLUMN_POLICIES"])
        self.cols_with_policy = []
        self.cols_with_policy_rid = []
        for col in self.cols_with_policy_dict:
            column_name = list(col.keys())[0]
            self.cols_with_policy.append(column_name)
            policy = list(col.values())[0]
            if policy in ("pii", "uii"):
                self.cols_with_policy_rid.append(f"{column_name}_RID")
        self.table_col_names = list(
            get_table_column_names(
                database=RAW_DB,
                schema_name=self.schema_name,
                table_name=self.table_name,
            )
        )
        self.mapping_audit_cols = ["_mapping_created_at", "retention_valid_from", "retention_valid_to"]
        self.mapping_table_col_names = self.table_col_names + self.cols_with_policy_rid + self.mapping_audit_cols
        self.anon_table_col_names = self.table_col_names + self.cols_with_policy_rid
        self.analytics_rid_mapping = f"{ANALYTICS_DB}.security.rid_mapping"
        self.analytics_rid_mapping_cols = {
            "rid": "varchar",
            "unhashed_value": "varchar",
            "source_table": "varchar",
            "source_column": "varchar",
            "_mapping_created_at": "timestamp",
            "retention_valid_from": "date",
            "retention_valid_to": "date",
        }

    def execute(self, context):
        ds = context['ds']
        logging.info(f"running anonymization for date {ds}")
        self._create_raw_mapping_table()
        self._load_raw_mapping_table(ds=ds)
        self._create_analytics_mapping_table()
        self._load_analytics_mapping_table(ds=ds)
        self._create_anon_table()
        self._load_anon_table()
        self._test_anonymization(ds=ds)

    def _create_raw_mapping_table(self) -> None:
        """
        create a mapping table, use the same table structure but add columns for the mapping
        """
        queries = []
        logging.info(f"creating mapping table for {self.full_table_name.lower()}")
        queries.append(f"create table if not exists {self.table_mapping} like {self.full_table_name}")
        mapping_cols = {
            "_mapping_created_at": "VARCHAR",
            "retention_valid_from": "DATE",
            "retention_valid_to": "DATE",
        }
        # get new columns that have been added to the main table after the mapping table was created
        new_mapping_cols = get_table_column_names(
            database=RAW_DB,
            schema_name=self.schema_name,
            table_name=f"{self.table_name}_mapping",
        )
        new_cols = list(set(self.table_col_names) - new_mapping_cols)
        extended_dict = {col: "VARCHAR" for col in self.cols_with_policy_rid + new_cols}
        mapping_cols.update(extended_dict)
        logging.info(mapping_cols)
        for col, data_type in mapping_cols.items():
            queries.append(f"alter table {self.table_mapping} add column if not exists {col} {data_type}")

        execute_query(queries)
    logging.info("mapping tables created successfully")

    def _load_raw_mapping_table(self, ds: str = None) -> None:
        """
        load _mapping table
        """
        def hash_data(value, salt):
            """Hash the given value using SHA-256 with a salt."""
            if value:
                hashed_value = hashlib.sha256((value + salt).encode()).hexdigest()
                return hashed_value
            else:
                return None

        logging.info(f"create mapping table for {self.full_table_name}")
        # execute_query(f"create table if not exists {table_mapping_temp} like {table_mapping}")
        pii_and_pk_columns_template = AnonQueries.pii_and_pk_columns()
        data_query = pii_and_pk_columns_template.render(
            combined_columns=self.primary_keys+self.cols_with_policy,
            full_table_name=self.full_table_name,
            table_mapping=self.table_mapping,
            ds=ds
        )

        data = pd.DataFrame(execute_query(data_query, returns_results=True, warehouse=WAREHOUSE))
        logging.info(f"the length of the df is {len(data)}")
        if data.empty:
            logging.info("no changes on the table. Exiting...")
            return

        logging.info("creating _rid columns")
        for col in self.cols_with_policy_dict:
            col_name = list(col.keys())[0]
            policy = list(col.values())[0]
            if policy in ("pii", "uii"):
                data[f"{col_name}_RID"] = data[col_name].apply(hash_data, args=(["rock-paper-scissors"]))
        logging.info(f"_rid columns for {self.full_table_name} successfully created")

        logging.info(f"copying data to {self.table_mapping_temp_df}")
        try:
            with snowflake_connection(database="DEV_RAW") as con:
                cursor = con.cursor()
                cursor.execute(f"USE WAREHOUSE {WAREHOUSE}")
                cursor.execute("USE DATABASE DEV_RAW")
                cursor.execute(f"drop table if exists {self.table_mapping_temp_df}")
                write_pandas(
                    conn=con,
                    df=data,
                    database=self.table_database,
                    schema=self.schema_name,
                    table_name=(f"{self.table_name}_mapping_temp_df").upper(),
                    auto_create_table=True,
                    overwrite=True
                )
        except snowflake.connector.errors.ProgrammingError as e:
            error = f"An error occurred while executing the query: {e}"
            raise Exception(error)

        logging.info(f"copying data to {self.table_mapping_temp_df} successful")

        logging.info(f"merging data from {self.table_mapping_temp} to {self.table_mapping} table")
        merge_queries = []
        merge_queries.append(f"drop table if exists {self.table_mapping_temp}")
        merge_queries.append(
            f"""
            create table {self.table_mapping_temp} as (
                select
                    temp_df.*,
                    {", ".join(
                        col for col in self.table_col_names if col not in self.cols_with_policy + self.primary_keys
                        )},
                    current_timestamp as _mapping_created_at,
                    '{ds}'::date as retention_valid_from,
                    '{(datetime.strptime(
                        ds, '%Y-%m-%d'
                        ) + timedelta(days=30)).strftime('%Y-%m-%d')}'::date as retention_valid_to,
                from {self.table_mapping_temp_df} temp_df
                join {self.full_table_name} main
                    on {" and ".join("main." + col + "= temp_df." + col for col in self.primary_keys)}
            )
            """
        )
        merge_queries.append(
            f"""
            merge into {self.table_mapping} as main
            using {self.table_mapping_temp} as temp
            ON (
                {" and ".join("main." + col + "= temp." + col for col in self.primary_keys)}
                and main.retention_valid_from = '{ds}'
            )
            when matched and temp._fivetran_synced > main._fivetran_synced then
                update set
                    {",".join(["main." + col + "= temp." + col for col in self.mapping_table_col_names])}
            when not matched then
                insert ({", ".join(self.mapping_table_col_names)})
                values ({", ".join(["temp." + col for col in self.mapping_table_col_names])})
            """
        )
        merge_queries.append(f"drop table {self.table_mapping_temp}")
        merge_queries.append(f"drop table {self.table_mapping_temp_df}")
        execute_query(merge_queries, warehouse=WAREHOUSE)

    def _create_analytics_mapping_table(self) -> None:
        """
        Create a mapping table for all RIDs in analytics.security schema.
        """
        schema = "security"
        execute_query(
            query=f"create schema if not exists {ANALYTICS_DB}.{schema}",
            role=ANALYTICS_DB_ROLE,
        )
        create_table(
            db=ANALYTICS_DB,
            schema=schema,
            table_name="rid_mapping",
            cols_dict=self.analytics_rid_mapping_cols,
            warehouse=ANALYTICS_WAREHOUSE,
            role=ANALYTICS_DB_ROLE,
        )

    def _load_analytics_mapping_table(self, ds: str = None) -> None:
        """
        Load data into the _mapping table in analytics schema. We only append unique records to the rid_mapping table.
        """
        merge_queries = []
        for col in self.cols_with_policy:
            merge_queries.append(
                f"""
                merge into {self.analytics_rid_mapping} as rid_mapping
                using (
                    select
                        {col}_rid as rid,
                        {col} as unhashed_value,
                        upper('{self.table_mapping}') as source_table,
                        upper('{col}') as source_column,
                        max(_mapping_created_at) as _mapping_created_at,
                        max(retention_valid_from) as retention_valid_from,
                        max(retention_valid_to) as retention_valid_to
                    from {self.table_mapping}
                    where retention_valid_from = '{ds}'
                    group by all
                ) as table_rids
                on rid_mapping.rid = table_rids.rid
                and rid_mapping.source_table = table_rids.source_table
                and rid_mapping.source_column = table_rids.source_column
                and rid_mapping.retention_valid_from = table_rids.retention_valid_from
                when not matched then
                insert ({", ".join(list(self.analytics_rid_mapping_cols.keys()))})
                values ({", ".join(["table_rids." + col for col in list(self.analytics_rid_mapping_cols.keys())])})
                """
            )
        execute_query(
            query=merge_queries,
            warehouse=ANALYTICS_WAREHOUSE,
            role=ANALYTICS_DB_ROLE,
        )

    def _create_anon_table(self, drop_pii: bool = True) -> None:
        """
        creates _anon table
        """
        queries = []
        logging.info(f"creating anon table for {self.full_table_name.lower()}")
        queries.append(f"create table if not exists {self.table_anon} like {self.full_table_name}")

        # get new columns that have been added to the main table after the _anon table was created
        anon_cols = get_table_column_names(
            database=RAW_DB,
            schema_name=self.schema_name,
            table_name=f"{self.table_name}_anon",
        )
        new_cols = list(set(self.table_col_names) - anon_cols)

        for col in self.cols_with_policy_rid + new_cols:
            queries.append(f"alter table {self.table_anon}  add column if not exists {col} VARCHAR")
        if drop_pii:
            logging.info(f"creating anon table for {self.full_table_name.lower()} - dropiing pii columns")
            for col in self.cols_with_policy:
                queries.append(f"alter table {self.table_anon}  drop column if exists {col}")
                self.anon_table_col_names = list(set(self.anon_table_col_names) - set(self.cols_with_policy))

        execute_query(queries, warehouse=WAREHOUSE)
        logging.info(f"creating anon table for {self.full_table_name.lower()} successful")

    def _load_anon_table(self) -> None:
        """
        loads _anon table from the _mapping table
        """
        execute_query(
            f"""
            merge into {self.table_anon} as anon
            using (
                select *
                from {self.table_mapping}
                where true
                and retention_valid_from = (select max(retention_valid_from) from {self.table_mapping})
            ) as mapping
            on {" and ".join("anon." + col + "= mapping." + col for col in self.primary_keys)}
            when matched
                and mapping._fivetran_synced > anon._fivetran_synced
                then update set
                    {",".join(["anon." + col + "= mapping." + col for col in self.anon_table_col_names])}
            when not matched then
                insert ({", ".join(self.anon_table_col_names)})
                values ({", ".join(["mapping." + col for col in self.anon_table_col_names])})
            """,
            warehouse=WAREHOUSE
        )

    def _test_anonymization(self, ds) -> None:
        """
        Tests that the anon table has been created/updated as expected. The current tests are;
            - the primary key is unique in the test table.
            - the `_fivetran_synced` for every row in the main table is the same in the anon table.
            - the main table and the anon table has the same number of rows.
        """
        required_variables = {
            "analytics_rid_mapping": self.analytics_rid_mapping,
            "table_anon": self.table_anon,
            "ds": ds,
            "cols_with_policy": self.cols_with_policy,
            "full_table_name": self.full_table_name,
            "primary_keys": self.primary_keys
        }
        test_queries = AnonQueries.test_queries(**required_variables)

        logging.info("Running anonymization tests...")
        for test in test_queries:
            query_results = execute_query(query=test["query"], returns_results=True, warehouse=WAREHOUSE)
            results = list(query_results[0].values())[0]
            if results:
                logging.info(f"test {test['query_name']} passed")
            else:
                raise ValueError(f"the {test['query_name']} test failed")

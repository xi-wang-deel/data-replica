from airflow.models.baseoperator import BaseOperator
from deel_custom_packages.operators.anonymization.queries import AnonQueries
from deel_custom_packages.operators.anonymization.utils import get_or_create_table_salt, load_custom_transformations
from deel_custom_packages.utils.airflow_utils import log
from deel_custom_packages.utils.snowflake_utils import (
    create_table,
    execute_query,
    get_table_column_names,
)
from jinja2 import Template
from typing import Dict
import json
import os
import textwrap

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
        self.ref_name = f"{self.table_database}__{self.schema_name}__{self.table_name}".lower()
        self.full_table_name = self.full_table_name_.lower()
        self.table_mapping = f"{self.full_table_name}_mapping"
        self.table_mapping_temp = f"{self.table_mapping}_temp"
        self.table_mapping_temp_df = f"{self.table_mapping_temp}_df"
        self.analytics_table_mapping = f"{ANALYTICS_DB}.security.{self.table_name}_mapping"
        self.table_anon = f"{self.full_table_name}_anon"
        self.primary_keys = json.loads(table["PRIMARY_KEYS"])
        self.cols_with_policy_list = json.loads(table["COLUMN_POLICIES"])
        self.cols_with_policy = []
        self.cols_with_policy_unhashed = []
        self.secure_policies = ("pii", "uii")
        for col in self.cols_with_policy_list:
            column_name = list(col.keys())[0]
            self.cols_with_policy.append(column_name)
            policy = list(col.values())[0]
            if policy in self.secure_policies:
                self.cols_with_policy_unhashed.append(f"{column_name}_UNHASHED")
        self.table_col_names = list(
            get_table_column_names(
                warehouse=WAREHOUSE,
                database=RAW_DB,
                schema_name=self.schema_name,
                table_name=self.table_name,
            )
        )
        self.mapping_audit_cols = ["_mapping_created_at", "retention_valid_to"]
        self.mapping_table_col_names = self.table_col_names + self.cols_with_policy_unhashed + self.mapping_audit_cols
        self.analytics_rid_mapping = f"{ANALYTICS_DB}.security.rid_mapping"
        self.analytics_rid_mapping_cols = {
            "rid": "varchar",
            "source_table": "varchar",
            "source_column": "varchar",
        }
        self.custom_columns = load_custom_transformations(schema_name=self.schema_name, table_name=self.table_name)
        for col in self.custom_columns:
            if col.get("policy") in self.secure_policies:
                self.cols_with_policy.append(col["name"])
                self.cols_with_policy_unhashed.append(f"{col['name']}_UNHASHED")
                self.cols_with_policy_list.append({col["name"].upper(): col["policy"]})
        self.custom_column_dict = {col.get("name"): col["sql"] for col in self.custom_columns}
        self.custom_column_list = [col.get("name") for col in self.custom_columns]
        self.mapping_table_col_names = (
            self.table_col_names +
            self.cols_with_policy_unhashed +
            self.mapping_audit_cols +
            list(self.custom_column_dict.keys())
        )
        self.anon_table_col_names = self.table_col_names + self.custom_column_list

    def execute(self, context):
        log.info("running anonymization")
        self._run_full_refresh()
        self._create_raw_mapping_table()
        self._load_raw_mapping_table()
        self._create_analytics_mapping_table()
        self._load_analytics_mapping_table()
        self._create_anon_table()
        self._load_anon_table()
        self._test_anonymization()
        # self.apply_data_masking()

    def _table_exists(self, table_name: str, schema_name: str = None, db: str = RAW_DB) -> bool:
        """
        Helper function to check if a table exists
        """
        schema = schema_name if schema_name else self.schema_name
        table_exist_query = f"""
            select
                count(*) > 0 as table_exist
            from {db}.information_schema.tables
            where lower(table_schema) = lower('{schema}')
            and lower(table_name) = lower('{table_name}')
            """
        table_exist = execute_query(
            table_exist_query, warehouse=WAREHOUSE, returns_results=True,
        )[0]["TABLE_EXIST"]

        return table_exist

    def _recreate_rid_cols_queries(self, table_name) -> None:
        """
        Helper function to recreate the rid columns in the mapping table
        """
        queries = []
        short_table_name = table_name.split(".")[-1]
        table_empty = False
        table_exist = self._table_exists(table_name=short_table_name)

        if table_exist:
            table_empty = execute_query(
                f"select count(*) = 0 as table_empty from {table_name}", warehouse=WAREHOUSE,
                returns_results=True,
            )[0]["TABLE_EMPTY"]

        else:
            table_empty = True

        if table_empty:
            """
            if the table has just been created , all RID columns need to be varchars
            in SF you cannot convert some columns to varchars, such as variants. We therefore drop and recreate them
            """
            log.info("recreating rid columns")
            for col in self.cols_with_policy:
                queries.append(f"alter table {table_name} drop column {col}")
                queries.append(f"alter table {table_name} add column {col} VARCHAR")

        return queries

    def _run_full_refresh(self) -> None:
        """
        Helper function to run a full refresh if there is a new pii column
        """
        pii_cols = set(col.lower() for col in self.cols_with_policy)
        mapping_table_cols = get_table_column_names(
            warehouse=WAREHOUSE,
            database=RAW_DB,
            schema_name=self.schema_name,
            table_name=f"{self.table_name}_mapping",
        )
        mapping_table_unhashed_cols = set(
            col.lower().removesuffix("_unhashed") for col in mapping_table_cols if col.endswith("_UNHASHED")
        )
        run_full_refresh = pii_cols != mapping_table_unhashed_cols
        rid_mapping = self.analytics_rid_mapping.split(".")[-1]
        table_exist = self._table_exists(table_name=rid_mapping)
        queries = []
        queries.append(f"DROP TABLE IF EXISTS {self.table_mapping}")
        queries.append(f"DROP TABLE IF EXISTS {self.table_anon}")
        if table_exist:
            queries.append(
                f"DELETE FROM {self.analytics_rid_mapping} WHERE source_table = upper('{self.analytics_table_mapping}')"
            )
        if run_full_refresh:
            log.info("running full refresh")
            execute_query(queries, warehouse=WAREHOUSE)
        else:
            log.info("no full refresh needed")

    def _create_raw_mapping_table(self) -> None:
        """
        create a mapping table, use the same table structure but add columns for the mapping
        """
        queries = []
        log.info(f"creating mapping table for {self.full_table_name.lower()}")
        queries.append(f"create table if not exists {self.table_mapping} like {self.full_table_name}")
        mapping_cols = {
            "_mapping_created_at": "VARCHAR",
            "retention_valid_to": "DATE",
        }
        # get new columns that have been added to the main table after the mapping table was created
        new_mapping_cols = get_table_column_names(
            warehouse=WAREHOUSE,
            database=RAW_DB,
            schema_name=self.schema_name,
            table_name=f"{self.table_name}_mapping",
        )
        new_cols = list(set(self.table_col_names) - new_mapping_cols)
        extended_dict = {
            col: "VARCHAR" for col in self.cols_with_policy_unhashed + new_cols + list(self.custom_column_dict.keys())
        }
        mapping_cols.update(extended_dict)
        for col, data_type in mapping_cols.items():
            queries.append(f"alter table {self.table_mapping} add column if not exists {col} {data_type}")

        alter_rid_cols_queries = self._recreate_rid_cols_queries(self.table_mapping)
        execute_query(queries)
        if alter_rid_cols_queries:
            execute_query(alter_rid_cols_queries)
    log.info("mapping tables created successfully")

    def _load_raw_mapping_table(self) -> None:
        """
        load _mapping table
        """
        create_hashing_udf = f"""
            CREATE OR REPLACE SECURE FUNCTION {self.table_database}.{self.schema_name}.hash_{self.ref_name}(val STRING)
            RETURNS STRING
            LANGUAGE PYTHON
            RUNTIME_VERSION = '3.10'
            HANDLER = 'hash_data'
            AS
            $$
            import hashlib
            def hash_data(val):
                if val:
                    hashed_value = hashlib.sha256(
                        (val + %s).encode()
                    ).hexdigest()
                    return hashed_value
                else:
                    return None
            $$
        """

        execute_query(
            query=textwrap.dedent(create_hashing_udf),
            data={get_or_create_table_salt(self.full_table_name)},
            warehouse=WAREHOUSE
        )

        render_context = {
            "table_mapping_temp": self.table_mapping_temp,
            "table_col_names": self.table_col_names,
            "cols_with_policy": self.cols_with_policy,
            "primary_keys": self.primary_keys,
            "full_table_name": self.full_table_name,
            "table_mapping": self.table_mapping,
            "mapping_table_col_names": self.mapping_table_col_names,
            "custom_columns": self.custom_columns,
            "secure_policies": self.secure_policies,
            "hashing_udf": f"{self.table_database}.{self.schema_name}.hash_{self.ref_name}",
        }
        create_mapping_temp_template = Template(
            """
            CREATE OR REPLACE TABLE {{ table_mapping_temp }} AS (
                WITH unprocessed AS (
                    SELECT
                        {%- for col in primary_keys %}
                            main.{{ col }},
                        {%- endfor %}
                    FROM {{ full_table_name }} main
                    LEFT JOIN {{ table_mapping }} mapping
                        ON true
                        {%- for col in primary_keys %}
                            and main.{{ col }} = mapping.{{ col }}
                        {%- endfor %}
                    WHERE
                        (main._fivetran_synced > mapping._fivetran_synced or mapping._fivetran_synced is null)
                )
                ,main AS (
                    SELECT
                        main.*,
                        {% for col in custom_columns %}
                            {{ col.sql }} as {{ col.name }},
                        {%- endfor %}
                    FROM {{ full_table_name }} main
                    JOIN unprocessed
                        ON true
                        {%- for col in primary_keys %}
                            and main.{{ col }} = unprocessed.{{ col }}
                        {%- endfor %}
                )
                SELECT
                    {%- for col in table_col_names %}
                        {%- if col in cols_with_policy %}
                            {{ col }} as {{ col }}_unhashed,
                        {%- else %}
                            {{ col }},
                        {%- endif %}
                    {%- endfor %}
                    {%- for col in cols_with_policy %}
                        {{ hashing_udf }}({{ col }}) as {{ col }},
                    {%- endfor %}
                    {%- for col in custom_columns %}
                        {%- if col.policy in secure_policies %}
                            {{ col.name }} as {{ col.name }}_unhashed,
                        {%- else %}
                            {{ col.name }},
                        {%- endif %}
                    {%- endfor %}
                    CURRENT_TIMESTAMP AS _mapping_created_at,
                    NULL AS retention_valid_to
                FROM main
            )
            """
        )
        merge_mapping_table_template = Template(
            """
            MERGE INTO {{ table_mapping }} AS main
            USING {{ table_mapping_temp }} AS temp
            ON (
                {%- for col in primary_keys %}
                main.{{ col }} = temp.{{ col }}{% if not loop.last %} AND {% endif %}
                {%- endfor %}
            )
            WHEN MATCHED AND temp._fivetran_synced > main._fivetran_synced THEN
                UPDATE SET
                {%- for col in mapping_table_col_names %}
                    main.{{ col }} = temp.{{ col }}{% if not loop.last %}, {% endif %}
                {%- endfor %}
            WHEN NOT MATCHED THEN
                INSERT ({{ mapping_table_col_names | join(', ') }})
                VALUES (
                    {%- for col in mapping_table_col_names %}
                        temp.{{ col }}{% if not loop.last %} , {% endif %}
                    {%- endfor %}
                )
            """
        )
        update_deleted_rows_template = Template(
            """
            UPDATE {{ table_mapping }}
            SET retention_valid_to = DATEADD('day', 30, CURRENT_DATE)
            WHERE
                {%- for col in primary_keys %}
                    {{ col }} NOT IN (SELECT {{ col }} FROM {{ full_table_name }} where _fivetran_deleted = FALSE)
                {%- if not loop.last %} AND {% endif %}
                {%- endfor %}
                AND retention_valid_to IS NULL;
            """
        )
        merge_queries = []
        merge_queries.append(create_mapping_temp_template.render(render_context))
        merge_queries.append(merge_mapping_table_template.render(render_context))
        merge_queries.append(update_deleted_rows_template.render(render_context))
        merge_queries.append(f"DROP TABLE {self.table_mapping_temp}")
        log.info(merge_queries)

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

    def _load_analytics_mapping_table(self) -> None:
        """
        Load data into the _mapping table in analytics schema. We only append unique records to the rid_mapping table.
        """
        merge_queries = []
        merge_queries.append(
            f"""
            create or replace table {self.analytics_table_mapping} as (
                select
                    {", ".join(self.primary_keys + self.cols_with_policy + self.cols_with_policy_unhashed)}
                from {self.table_mapping}
                where retention_valid_to IS NULL
            )
            """
        )
        for col in self.cols_with_policy:
            merge_queries.append(
                f"""
                merge into {self.analytics_rid_mapping} as rid_mapping
                using (
                    select
                        {col} as rid,
                        upper('{self.analytics_table_mapping}') as source_table,
                        upper('{col}') as source_column
                    from {self.analytics_table_mapping}
                    group by all
                ) as table_rids
                on rid_mapping.rid = table_rids.rid
                and rid_mapping.source_table = table_rids.source_table
                and rid_mapping.source_column = table_rids.source_column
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

    def _create_anon_table(self) -> None:
        """
        creates _anon table
        """
        queries = []
        log.info(f"creating anon table for {self.full_table_name.lower()}")
        queries.append(f"create table if not exists {self.table_anon} like {self.full_table_name}")

        # get new columns that have been added to the main table after the _anon table was created
        anon_cols = get_table_column_names(
            warehouse=WAREHOUSE,
            database=RAW_DB,
            schema_name=self.schema_name,
            table_name=f"{self.table_name}_anon",
        )
        new_cols = list(set(self.table_col_names) - anon_cols)

        if new_cols:
            for col in new_cols:
                queries.append(f"alter table {self.table_anon} add column if not exists {col} VARCHAR")

        if self.custom_column_list:
            for col in self.custom_column_list:
                queries.append(f"alter table {self.table_anon} add column if not exists {col} VARCHAR")

        alter_rid_cols_queries = self._recreate_rid_cols_queries(self.table_anon)
        execute_query(queries, warehouse=WAREHOUSE)
        if alter_rid_cols_queries:
            execute_query(alter_rid_cols_queries, warehouse=WAREHOUSE)
        log.info(f"creating anon table for {self.full_table_name.lower()} successful")

    def _load_anon_table(self) -> None:
        """
        loads _anon table from the _mapping table
        """
        merge_query = f"""
            merge into {self.table_anon} as anon
            using {self.table_mapping} mapping
            on
                {" and ".join("anon." + col + "= mapping." + col for col in self.primary_keys)}
            when matched
                and mapping._fivetran_synced > anon._fivetran_synced
                then update set
                    {",".join(["anon." + col + "= mapping." + col for col in self.anon_table_col_names])}
            when not matched then
                insert ({", ".join(self.anon_table_col_names)})
                values ({", ".join(["mapping." + col for col in self.anon_table_col_names])})
            """
        execute_query(merge_query, warehouse=WAREHOUSE)

    def _test_anonymization(self) -> None:
        """
        Tests that the anon table has been created/updated as expected. The current tests are;
            - the primary key is unique in the test table.
            - the `_fivetran_synced` for every row in the main table is the same in the anon table.
            - the main table and the anon table has the same number of rows.
        """
        required_variables = {
            "analytics_rid_mapping": self.analytics_rid_mapping,
            "table_anon": self.table_anon,
            "cols_with_policy": list(set(self.cols_with_policy) - set(self.custom_column_list)),
            "full_table_name": self.full_table_name,
            "primary_keys": self.primary_keys,
            "custom_column_dict": self.custom_column_dict,
        }
        test_queries = AnonQueries.test_queries(**required_variables)

        log.info("Running anonymization tests...")
        for test in test_queries:
            query_results = execute_query(query=test["query"], returns_results=True, warehouse=WAREHOUSE)
            results = list(query_results[0].values())[0]
            if results:
                log.info(f"test {test['query_name']} passed")
            else:
                raise ValueError(f"the {test['query_name']} test failed")

    def apply_data_masking(self):
        self.unset_masking_policy()
        self.create_acl_table()
        self.create_acl_udf()
        self.create_masking_policy()
        self.set_masking_policy()

    def unset_masking_policy(self):
        """
        Removes the masking policy from the column
        """
        queries = []
        for col in self.cols_with_policy_unhashed:
            query = f"""
            ALTER TABLE {self.analytics_table_mapping} MODIFY COLUMN {col}
            UNSET MASKING POLICY;
            """
            queries.append(query)

        execute_query(query=queries, database=ANALYTICS_DB, warehouse=ANALYTICS_WAREHOUSE, role=ANALYTICS_DB_ROLE)
        log.info(f"Masking policies removed from {self.ref_name}")

    def create_acl_table(self):
        """
        Creates the ACL table
        """
        query = f"""
        create table if not exists {ANALYTICS_DB}.security.table_acls (
            created_at timestamp_tz,
            schema_name varchar,
            table_name varchar,
            column_name varchar,
            grantee_name varchar,
            grantee_type varchar,
            valid_to date
        )
        """

        execute_query(query=query, database=ANALYTICS_DB, warehouse=ANALYTICS_WAREHOUSE, role=ANALYTICS_DB_ROLE)
        log.info("ACL table created")

    def create_acl_udf(self):
        """
        Creates the ACL UDF
        """
        queries = []
        for col in self.cols_with_policy_unhashed:
            udf_name = f"acl__{self.ref_name}__{col}".upper()
            query = f"""
            CREATE OR REPLACE FUNCTION {udf_name}(grantee varchar)
            RETURNS BOOLEAN
            MEMOIZABLE
            AS
            $$
            SELECT ARRAY_CONTAINS(
                grantee::VARIANT,
                (
                    SELECT
                        ARRAY_AGG(grantee_name)
                    FROM {ANALYTICS_DB}.security.table_acls
                    WHERE
                        lower(schema_name) = 'security'
                        AND lower(table_name) = lower('{self.table_name}_mapping')
                        AND (lower(column_name) = lower('{col}') OR lower(column_name) = '__all__')
                        AND valid_to >= current_date()
                )
            )
            $$;
            """
            queries.append(query)
        execute_query(query=queries, database=ANALYTICS_DB, warehouse=ANALYTICS_WAREHOUSE, role=ANALYTICS_DB_ROLE)
        log.info(f"ACL UDFs acl__{udf_name} created")

    def create_masking_policy(self):
        """
        Creates the masking policy
        """
        queries = []
        for col in self.cols_with_policy_unhashed:
            query = f"""
            CREATE OR REPLACE MASKING POLICY mp__{self.ref_name}__{col}
            AS (val VARCHAR) RETURNS VARCHAR ->
            CASE
                WHEN
                    acl__{self.ref_name}__{col}(CURRENT_USER())
                    or acl__{self.ref_name}__{col}(CURRENT_ROLE())
                THEN val
                ELSE '******MASKED******'
            END;
            """
            queries.append(query)

        execute_query(query=queries, database=ANALYTICS_DB, warehouse=ANALYTICS_WAREHOUSE, role=ANALYTICS_DB_ROLE)
        log.info(f"Masking policies mp__{self.ref_name} created")

    def set_masking_policy(self):
        """
        Applies the masking policy to the column
        """
        queries = []
        for col in self.cols_with_policy_unhashed:
            query = f"""
            ALTER TABLE {self.analytics_table_mapping} MODIFY COLUMN {col}
            SET MASKING POLICY mp__{self.ref_name}__{col};
            """
            queries.append(query)
        execute_query(query=queries, database=ANALYTICS_DB, warehouse=ANALYTICS_WAREHOUSE, role=ANALYTICS_DB_ROLE)
        log.info(f"Masking polices applied to {self.ref_name}")

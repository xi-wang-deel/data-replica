import logging

import deel_custom_packages.utils.snowflake_utils as snu

from concurrent.futures import ThreadPoolExecutor, as_completed

from deel_custom_packages.hooks.estuary_flow_hook import EstuaryFlowHook


class SnowflakeEstuaryPersistenceHook():
    """
    This is an Airflow Hook responsible for handling persitence operations
    for data ingested from Estuary flow, this object will be responsible for
    persisting Estuary's landing data to the Snowflake Raw Layer, using a NRT
    approach.

    Args:
        snowflake_landing_database (str): The name of the Snowflake landing database where Estuary lands data.
        snowflake_raw_database (str): The name of the target Snowflake raw database.
        snowflake_role (str): The Snowflake role that must be used by data persistence operations.
        snowflake_warehouse (str): The snowflake warehouse that must be used by data persistence operations.
        estuary_collection_prefix (str): The prefix of estuary collections through which data is being ingested.
        estuary_materialization_prefix (str): The prefix of estuary materialization responsible for storing
                                              landing data to Snowflake.
        max_parallelism (int): Maximum parallel tasks in the Snowflake operations execution.
        estuary_flow_hook (EstuaryFlowHook): An instance of EstuaryFlowHook. Default: EstuaryFlowHook()

    Returns:
        SnowflakeEstuaryPersistenceHook: An instance of SnowflakeEstuaryPersistenceHook.
    """

    def __init__(
        self,
        snowflake_landing_database: str,
        snowflake_raw_database: str,
        snowflake_role: str,
        snowflake_warehouse: str,
        estuary_collection_prefix: str,
        estuary_materialization_prefix: str,
        max_parallelism: int = 15,
        estuary_flow_hook: EstuaryFlowHook = EstuaryFlowHook()
    ):
        self.logger = logging.getLogger("airflow.task")

        self.snowflake_landing_database = snowflake_landing_database
        self.snowflake_raw_database = snowflake_raw_database
        self.snowflake_role = snowflake_role
        self.snowflake_warehouse = snowflake_warehouse

        self.estuary_flow_hook = estuary_flow_hook

        self.estuary_materialization_prefix = estuary_materialization_prefix
        self.estuary_collection_prefix = estuary_collection_prefix

        self.max_parallelism = max_parallelism

    def __build_toast_prevention_statement(self, column: str, type: str) -> str:
        """
        This function builds the value extraction expression to get
        incoming values after applying record toast prevention routines.

        Args:
            column (str): Target Snowflake column name.
            type (str): Target Snowflake column type.

        Returns:
            str: A string containing the value extraction expression.
        """

        if type.upper() == 'VARIANT':
            return f"""
                decode("{column}", \'ACTUAL_NULL\', null, coalesce(try_parse_json("{column}"), "{column}"::{type}))::{type} as "{column}"
            """  # noqa: E501
        else:
            return f"""
                decode("{column}", \'ACTUAL_NULL\', null, "{column}")::{type} as "{column}"
            """

    def __build_last_value_expression(self, column: str, primary_keys: str) -> str:
        """
        This function build the last_value expression, responsible to get
        the last valid value for a sequence of values coming from CDC events.

        Args:
            column (str): Target Snowflake column name.
            primary_keys (str): A string containing the target tbale primary keys list.

        Returns:
            str: A string containing the last_value extraction expression.
        """

        return f"""
            last_value("{column}" ignore nulls) over (partition by {primary_keys} order by _source_ts_ms asc, _wal_position asc rows unbounded preceding) as "{column}"
        """  # noqa: E501

    def __get_streams_to_rebuild(self, snowflake_schema_pattern: str) -> list[dict]:
        """
        This function is reponsible for retrieving the Snowflake
        landing tables which don't have a Snowflake stream associated to them
        as well as tables to which the streams are invalid for any reason.

        Args:
            snowflake_schema_pattern (str): Schema pattern to search on landing

        returns:
            list[dict]: A list of dictionaries containing the tables without streams.
        """

        snowflake_schema_pattern = snowflake_schema_pattern.replace('_', '\\\\_')
        snowflake_streams_query = f"show streams in database {self.snowflake_landing_database};"

        snowflake_set_stream_query_id = "set streams_query_id = last_query_id();"

        snowflake_tables_without_streams_query = f"""
            with landing_streams as (
                select
                    "table_name" as table_name,
                    "invalid_reason" as invalid_reason
                from table(result_scan($streams_query_id))
            ),
            landing_tables as (
                select
                    table_catalog as table_database,
                    table_schema as table_schema,
                    table_name as table_name,
                    table_catalog || '.' || table_schema || '.' || table_name as full_table_name
                from {self.snowflake_landing_database}.information_schema.tables
                where table_schema ilike '{snowflake_schema_pattern}' ESCAPE '\\\\'
            )
            select
                landing_tables.table_name,
                landing_tables.table_schema,
                landing_tables.table_database,
                landing_tables.full_table_name
            from landing_tables
            left join landing_streams
                on landing_tables.full_table_name = landing_streams.table_name
            where landing_streams.table_name is null
        """

        try:
            query_results = snu.execute_query(
                query=[snowflake_streams_query, snowflake_set_stream_query_id, snowflake_tables_without_streams_query],
                returns_results=True,
                role=self.snowflake_role,
                warehouse=self.snowflake_warehouse
            )

            return query_results[-1]
        except Exception as ex:
            raise RuntimeError(
                f"Error on querying streams to rebuild. Snowflake Schema Pattern: {snowflake_schema_pattern}. "
                f"Details: {ex}."
            )

    def __get_tables_to_create(self, snowflake_schema_pattern: str) -> bool:
        """
        This function returns the Snowflake tables that exists in the Landing layer
        but not in the raw layer.

        Args:
            snowflake_schema_pattern (str): Schema pattern to search on landing

        returns:
            list[dict]: A list of dictionaries containing the tables that not exist in raw.
        """

        snowflake_schema_pattern = snowflake_schema_pattern.replace('_', '\\\\_')

        snowflake_tables_to_create_query = f"""
            with raw_tables as (
                select
                    table_catalog as table_database,
                    table_schema as table_schema,
                    table_name as table_name
                from {self.snowflake_raw_database}.information_schema.tables
                where table_schema ilike '{snowflake_schema_pattern}' ESCAPE '\\\\'
            ),
            landing_tables as (
                select
                    table_catalog as table_database,
                    table_schema as table_schema,
                    table_name as table_name
                from {self.snowflake_landing_database}.information_schema.tables
                where table_schema ilike '{snowflake_schema_pattern}' ESCAPE '\\\\'
            )
            select
                landing_tables.table_database,
                landing_tables.table_schema,
                landing_tables.table_name
            from landing_tables
            left join raw_tables
                on landing_tables.table_schema = raw_tables.table_schema
                and landing_tables.table_name = raw_tables.table_name
            where raw_tables.table_name is null
        """

        try:
            query_results = snu.execute_query(
                query=snowflake_tables_to_create_query,
                returns_results=True,
                role=self.snowflake_role,
                warehouse=self.snowflake_warehouse
            )

            return query_results
        except Exception as ex:
            raise RuntimeError(
                f"Error on querying tables to create. Snowflake Schema Pattern: {snowflake_schema_pattern}."
                f" Details:  {ex}."
            )

    def __get_landing_columns(self, snowflake_schema: str, snowflake_table: str) -> list[dict]:
        """
        This function returns the existing columns for a given Snowflake landing table.

        Args:
            snowflake_schema (str): The name of the target Snowflake Schema.
            snowflake_table (str): The name of the target Snowflake Table.

        Returns:
            list[dict]: A list of dictionaries containing the query results.
        """

        snowflake_landing_columns = f"""
            with landing_tables as (
                select
                    table_catalog as table_database,
                    table_schema,
                    table_name,
                    column_name as column_name,
                    data_type as table_column_data_type
                from {self.snowflake_landing_database}.information_schema.columns
                where upper(table_schema) = upper('{snowflake_schema}')
                and upper(table_name) = upper('{snowflake_table}')
                and column_name not in (
                    'FLOW_DOCUMENT',
                    'FLOW_PUBLISHED_AT',
                    '_meta/op',
                    '_meta/source/loc/0',
                    '_meta/source/loc/1',
                    '_meta/source/loc/2'
                )
            )
            select
                landing_tables.table_database,
                landing_tables.table_schema,
                landing_tables.table_name,
                array_agg(concat('"', landing_tables.column_name, '"')) as landing_columns,
                object_agg(landing_tables.column_name::varchar, landing_tables.table_column_data_type::variant) as column_types
            from landing_tables
            group by landing_tables.table_database, landing_tables.table_schema, landing_tables.table_name
        """  # noqa: E501

        try:
            query_results = snu.execute_query(
                query=snowflake_landing_columns,
                returns_results=True,
                role=self.snowflake_role,
                warehouse=self.snowflake_warehouse
            )

            return query_results
        except Exception as ex:
            raise RuntimeError(
                "Error on querying landing table columns. "
                f"Snowflake table: {self.snowflake_landing_database}.{snowflake_schema}.{snowflake_table}. "
                f"Details: {ex}."
            )

    def __get_landing_tables(self, snowflake_schema_pattern: str) -> list[dict]:
        """
        This function is responsible for returing the list of landing tables
        in Snowflake.

        Args:
            snowflake_schema_pattern (str): Schema pattern to search on landing

        returns:
            list[dict]: A list of dictionaries containing the existing landing tables.
        """

        snowflake_schema_pattern = snowflake_schema_pattern.replace('_', '\\\\_')

        snowflake_landing_tables = f"""
            select
                table_catalog as table_database,
                table_schema,
                table_name,
                array_agg(concat('"', column_name, '"')) as table_columns,
                object_agg(column_name::varchar, data_type::variant) as column_types
            from {self.snowflake_landing_database}.information_schema.columns
            where table_schema ilike '{snowflake_schema_pattern}' ESCAPE '\\\\'
            and column_name not in (
                'FLOW_DOCUMENT',
                'FLOW_PUBLISHED_AT',
                '_meta/op',
                '_meta/source/loc/0',
                '_meta/source/loc/1',
                '_meta/source/loc/2'
            )
            group by table_database, table_schema, table_name
        """

        try:
            query_results = snu.execute_query(
                query=snowflake_landing_tables,
                returns_results=True,
                role=self.snowflake_role,
                warehouse=self.snowflake_warehouse
            )

            return query_results
        except Exception as ex:
            raise RuntimeError(
                f"Error on querying landing tables. Snowflake Schema Pattern: {snowflake_schema_pattern}. "
                f"Details: {ex}."
            )

    def __get_raw_missing_columns(self, snowflake_schema_pattern: str) -> list[dict]:
        """
        This function is responsible for returing the list of columns that exist
        in the landing layer but not exist in Snowflake raw layer.

        Args:
            snowflake_schema_pattern (str): Schema pattern to search on landing

        returns:
            list[dict]: A list of dictionaries containing the raw missing columns and its respective tables.
        """

        snowflake_schema_pattern = snowflake_schema_pattern.replace('_', '\\\\_')

        snowflake_missing_columns_table = f"""
        with raw_tables as (
            select
                table_catalog as table_database,
                table_schema,
                table_name,
                column_name as column_name,
                data_type as table_column_data_type
            from {self.snowflake_raw_database}.information_schema.columns
            where table_schema ilike '{snowflake_schema_pattern}' ESCAPE '\\\\'
        ),
        landing_tables as (
            select
                table_catalog as table_database,
                table_schema,
                table_name,
                column_name as column_name,
                data_type as table_column_data_type
            from {self.snowflake_landing_database}.information_schema.columns
            where table_schema ilike '{snowflake_schema_pattern}' ESCAPE '\\\\'
        )
        select
            landing_tables.table_database,
            landing_tables.table_schema,
            landing_tables.table_name,
            array_agg('"' || landing_tables.column_name || '"' || ' ' || landing_tables.table_column_data_type) as missing_columns
        from landing_tables
        left join raw_tables
            on landing_tables.table_schema = raw_tables.table_schema
            and landing_tables.table_name = raw_tables.table_name
            and landing_tables.column_name = raw_tables.column_name
        where raw_tables.column_name is null
        group by landing_tables.table_database, landing_tables.table_schema, landing_tables.table_name
        """  # noqa: E501

        try:
            query_results = snu.execute_query(
                query=snowflake_missing_columns_table,
                returns_results=True,
                role=self.snowflake_role,
                warehouse=self.snowflake_warehouse
            )

            return query_results
        except Exception as ex:
            raise RuntimeError(
                f"Error on querying raw missing columns.  Snowflake Schema Pattern: {snowflake_schema_pattern}. "
                f"Details: {ex}."
            )

    def __get_table_primary_keys(
        self,
        estuary_collection_primary_keys: dict,
        source_schema: str,
        source_table: str
    ) -> list[str]:
        """
        This function extracts the primary key list from a given table
        based on a previously provided list of Estuary flow collection
        obtained from Estuary Flowctl.

        Args:
            estuary_collection_primary_keys (dict): A dictionary of collections coming from Estuary
            source_schema (str): Source table database schema.
            source_table (str): Source table name.

        Returns:
            list[str]: A list of string contaning the table's primary keys.
        """

        table_primary_keys: list = (
            estuary_collection_primary_keys.get(source_schema, {}).get(source_table, [])
        )

        table_primary_keys = map(
            lambda primary_key: f'{str(primary_key).removeprefix("/")}', table_primary_keys
        )

        table_primary_keys = list(
            map(
                lambda primary_key: str(primary_key).lower() if "/" in str(primary_key) else str(primary_key).upper(),
                table_primary_keys
            )
        )

        return table_primary_keys

    def create_snowflake_live_view(
        self,
        snowflake_schema: str,
        snowflake_table: str
    ) -> bool:
        """
        This function returns the SQL statement that creates or replaces the Snowflake
        raw live view for our landing tables.

        Args:
            snowflake_schema (str): The name of the target Snowflake schema.
            snowflake_table (str): The name of the target Snowflake table.

        returns:
            bool: A boolean flag which is true when the process is executed successfully.
        """

        try:
            estuary_collection_primary_keys = self.estuary_flow_hook.get_collection_primary_keys(
                collection_prefix=self.estuary_collection_prefix,
                materialization_prefix=self.estuary_materialization_prefix
            )

            landing_columns = self.__get_landing_columns(
                snowflake_schema=snowflake_schema,
                snowflake_table=snowflake_table
            )

            table_primary_keys = self.__get_table_primary_keys(
                estuary_collection_primary_keys=estuary_collection_primary_keys,
                source_schema=snowflake_schema,
                source_table=snowflake_table
            )

            if len(table_primary_keys) == 0:
                raise RuntimeError(
                    f"There were no primary keys found for the table {snowflake_schema}.{snowflake_table}."
                )

            if len(landing_columns) == 0:
                raise RuntimeError(
                    f"No landing columns found for table {snowflake_schema}.{snowflake_table}."
                )

            landing_column_types: dict = eval(landing_columns[0]["COLUMN_TYPES"])

            landing_column_types = {
                column_type[0]: column_type[1]
                for column_type in landing_column_types.items() if column_type[0] not in table_primary_keys
            }

            landing_column_types_items = landing_column_types.items()

            primary_keys_statement = map(lambda column: f'"{column}"', table_primary_keys)
            primary_keys_statement: str = ",".join(primary_keys_statement)

            landing_source_columns_statement = map(
                lambda column: f"""
                    case
                        when not (array_to_string(object_keys(flow_document), '|') ilike '%|{column[0]}|%' or array_to_string(object_keys(flow_document), '|') ilike '%|{column[0]}%' or array_to_string(object_keys(flow_document), '|') ilike '%{column[0]}|%')  then null
                        when get_ignore_case(flow_document, '{column[0]}')::varchar is null then 'ACTUAL_NULL'
                        else get_ignore_case(flow_document, '{column[0]}')::varchar
                    end as "{column[0]}"
                """.strip(),  # noqa: E501
                landing_column_types_items
            )
            landing_source_columns_statement = ",".join(landing_source_columns_statement)

            landing_union_columns_statement = map(
                lambda column: f"""
                    "{column[0]}"
                """.strip(),
                landing_column_types_items
            )
            landing_union_columns_statement = ",".join(landing_union_columns_statement)

            raw_union_columns_statement = map(
                lambda column: f"""
                    "{column[0]}"::varchar
                """.strip(),
                landing_column_types_items
            )
            raw_union_columns_statement = ",".join(raw_union_columns_statement)

            toastless_state_columns_statement = map(
                lambda column: self.__build_last_value_expression(column[0], primary_keys_statement),
                landing_column_types_items
            )

            toastless_state_columns_statement = ",".join(toastless_state_columns_statement)

            result_columns_statement = map(
                lambda column: self.__build_toast_prevention_statement(column[0], column[1]), landing_column_types_items
            )

            result_columns_statement = ",".join(result_columns_statement)

            snowflake_live_view_statement = f"""
                create or replace view {self.snowflake_raw_database}.{snowflake_schema}.{snowflake_table}_LIVE as
                with source_landing_data as (
                    select
                        {primary_keys_statement},
                        {landing_source_columns_statement + "," if len(landing_source_columns_statement) > 0 else ""}
                        coalesce((flow_document:_meta:source:ts_ms/1000)::integer::timestamp_tz, '1970-01-01T00:00:00+00:00'::timestamp_tz) as _source_ts_ms,
                        coalesce(flow_document:_meta:source:loc[1], 1) as _wal_position,
                        flow_document,
                        flow_published_at,
                        "_meta/op"
                    from {self.snowflake_landing_database}.{snowflake_schema}.STREAM_{snowflake_table}
                ),
                full_content as (
                    select
                        {primary_keys_statement},
                        {landing_union_columns_statement + "," if len(landing_union_columns_statement) > 0 else ""}
                        _source_ts_ms,
                        _wal_position,
                        flow_document,
                        flow_published_at,
                        "_meta/op"
                    from source_landing_data
                    union all
                    select
                        {primary_keys_statement},
                        {raw_union_columns_statement + "," if len(raw_union_columns_statement) > 0 else ""}
                        coalesce((flow_document:_meta:source:ts_ms/1000)::integer::timestamp_tz, '1970-01-01T00:00:00+00:00'::timestamp_tz) as _source_ts_ms,
                        coalesce(flow_document:_meta:source:loc[1], 1) as _wal_position,
                        flow_document,
                        flow_published_at,
                        "_meta/op"
                    from {self.snowflake_raw_database}.{snowflake_schema}.{snowflake_table}
                ),
                toastless_content as (
                    select
                        {primary_keys_statement},
                        {toastless_state_columns_statement + "," if len(toastless_state_columns_statement) > 0 else ""}
                        _source_ts_ms,
                        _wal_position,
                        flow_document,
                        flow_published_at,
                        "_meta/op"
                    from full_content
                ),
                final as (
                    select
                        {primary_keys_statement},
                        {result_columns_statement + "," if len(result_columns_statement) > 0 else ""}
                        _source_ts_ms,
                        flow_published_at,
                        "_meta/op"
                    from toastless_content
                    qualify row_number() over (partition by {primary_keys_statement} order by _source_ts_ms desc, _wal_position desc) = 1
                )

                select *
                from final
            """.strip()  # noqa: E501

            snu.execute_query(
                query=snowflake_live_view_statement,
                role=self.snowflake_role,
                warehouse=self.snowflake_warehouse
            )

            return True
        except Exception as ex:
            raise RuntimeError(
                "SnowflakeEstuaryPersistenceHook.create_snowflake_live_view "
                "There was an error when creating the live view "
                f"{self.snowflake_raw_database}.{snowflake_schema}.{snowflake_table}. "
                f"Details: {ex}"
            )

    def create_snowflake_streams(self, snowflake_schema_pattern: str) -> bool:
        """
        This function is reponsible for quering the landing layer
        and create Snowflake streams for tables that don't have
        them created yet.

        Args:
            snowflake_schema_pattern (str): Schema pattern to search on landing

        Returns:
            bool: A boolean flag which is true when the process is executed successfully.
        """

        try:
            self.logger.info(
                "Starting Snowflake Landing Streams Creation. "
                f"Snowflake landing schema pattern: {snowflake_schema_pattern}"
            )

            streams_to_create = self.__get_streams_to_rebuild(
                snowflake_schema_pattern=snowflake_schema_pattern
            )

            if len(streams_to_create) == 0:
                self.logger.info(
                    "There are no landing Snowflake Streams to create. "
                    f"Snowflake landing schema pattern: {snowflake_schema_pattern}."
                )
                return True

            with ThreadPoolExecutor(
                max_workers=self.max_parallelism,
                thread_name_prefix="snowflake-create-stream"
            ) as executor:

                failed_tasks = []
                executor_tasks = []

                for stream in streams_to_create:
                    self.logger.info(f'Creating Snowflake stream for {stream["FULL_TABLE_NAME"]}')

                    executor_tasks.append(
                        executor.submit(
                            snu.create_snowflake_stream,
                            snowflake_role=self.snowflake_role,
                            snowflake_warehouse=self.snowflake_warehouse,
                            snowflake_database=stream["TABLE_DATABASE"],
                            snowflake_schema=stream["TABLE_SCHEMA"],
                            snowflake_table=stream["TABLE_NAME"],
                            force_replace=True
                        )
                    )

                for task in as_completed(executor_tasks):
                    if task.exception():
                        failed_tasks.append(task.exception())

                if len(failed_tasks) > 0:
                    raise RuntimeError(
                        f"There are failed tasks for Snowflake Streams creation. Details: {failed_tasks}."
                    )

            self.logger.info(
                "SnowflakeEstuaryPersistenceHook.create_snowflake_streams "
                "The Snowflake streams were successfully created. "
                f"Snowflake landing schema pattern: {snowflake_schema_pattern}."
            )
        except Exception as ex:
            raise RuntimeError(
                f"SnowflakeEstuaryPersistenceHook.create_snowflake_streams "
                "Error when creating Snowflake Streams for landing. "
                f"Details: {ex}."
            )

        return True

    def create_snowflake_raw_tables(self, snowflake_schema_pattern: str) -> bool:
        """
        This function is responsible for querying tables from landing table
        that doesn't exists in the raw layer and create them to the given
        raw database. It also creates the schema if it doesn't exists.

        Args:
            snowflake_schema_pattern (str): Schema pattern to search on landing

        Returns:
            bool: A boolean flag which is true when the process is executed successfully.
        """

        try:
            self.logger.info(
                "Starting Snowflake RAW tables creation."
                f"Snowflake landing schema pattern: {snowflake_schema_pattern}."
            )

            tables_to_create = self.__get_tables_to_create(
                snowflake_schema_pattern=snowflake_schema_pattern
            )

            if len(tables_to_create) == 0:
                self.logger.info(
                    "There are no Snowflake raw tables to create."
                    f"Snowflake landing schema pattern: {snowflake_schema_pattern}."
                )
                return True

            with ThreadPoolExecutor(
                max_workers=self.max_parallelism,
                thread_name_prefix="snowflake-create-raw-table"
            ) as executor:

                failed_tasks = []
                executor_tasks = []

                for table in tables_to_create:

                    schema_name = table["TABLE_SCHEMA"]
                    table_name = table["TABLE_NAME"]

                    snowflake_create_schema_statement = f"""
                        create schema if not exists {self.snowflake_raw_database}.{schema_name};
                    """

                    snowflake_create_table_statement = f"""
                        create table if not exists {self.snowflake_raw_database}.{schema_name}.{table_name} as
                            select
                                *,
                                null::timestamp_tz as _record_merged_at
                            from {self.snowflake_landing_database}.{schema_name}.{table_name}
                            where 1 = 2
                    """

                    executor_tasks.extend(
                        [
                            executor.submit(
                                snu.execute_query,
                                query=[snowflake_create_schema_statement, snowflake_create_table_statement],
                                role=self.snowflake_role,
                                warehouse=self.snowflake_warehouse
                            ),
                            executor.submit(
                                self.create_snowflake_live_view,
                                snowflake_schema=schema_name,
                                snowflake_table=table_name
                            )
                        ]
                    )

                for task in as_completed(executor_tasks):
                    if task.exception():
                        failed_tasks.append(task.exception())

                if len(failed_tasks) > 0:
                    raise RuntimeError(
                        f"There are failed tasks for Snowflake raw tables creation. Details: {failed_tasks}."
                    )

            self.logger.info(
                "SnowflakeEstuaryPersistenceHook.create_snowflake_raw_tables "
                "The Snowflake raw tables were successfully created. "
                f"Snowflake landing schema pattern: {snowflake_schema_pattern}."
            )
        except Exception as ex:
            raise RuntimeError(
                f"SnowflakeEstuaryPersistenceHook.create_snowflake_raw_tables Error on creating Snowflake raw tables."
                f"Details: {ex}"
            )

        return True

    def add_new_columns_to_raw(self, snowflake_schema_pattern: str):
        """
        This function queries the landing layer to see if there are columns
        that were not replicated to the raw layer and add them to the raw tables.

        Args:
            snowflake_schema_pattern (str): Schema pattern to search on landing

        Returns:
            bool: A boolean flag which is true when the process is executed successfully.
        """

        try:
            self.logger.info(
                "Starting Snowflake RAW new columns addition. "
                f"Snowflake landing schema pattern: {snowflake_schema_pattern}."
            )

            columns_to_add = self.__get_raw_missing_columns(
                snowflake_schema_pattern=snowflake_schema_pattern
            )

            if len(columns_to_add) == 0:
                self.logger.info(
                    "There are no columns to add to the Snowflake raw tables. "
                    f"Snowflake landing schema pattern: {snowflake_schema_pattern}."
                )
                return True

            with ThreadPoolExecutor(
                max_workers=self.max_parallelism,
                thread_name_prefix="snowflake-add-raw-columns"
            ) as executor:

                failed_tasks = []

                alter_table_executor_tasks = []
                create_live_view_executor_tasks = []

                for table in columns_to_add:

                    table_schema = table['TABLE_SCHEMA']
                    table_name = table['TABLE_NAME']
                    missing_columns = eval(table["MISSING_COLUMNS"])

                    alter_table_commands = list(
                        map(
                            lambda column: f'alter table {self.snowflake_raw_database}.{table_schema}.{table_name} add column if not exists {column};',  # noqa: E501
                            missing_columns
                        )
                    )

                    self.logger.info("The following tables will be changed:")
                    self.logger.info(alter_table_commands)

                    alter_table_executor_tasks.append(
                        executor.submit(
                            snu.execute_query,
                            query=alter_table_commands,
                            role=self.snowflake_role,
                            warehouse=self.snowflake_warehouse
                        )
                    )

                for task in as_completed(alter_table_executor_tasks):
                    if task.exception():
                        failed_tasks.append(task.exception())

                    create_live_view_executor_tasks.append(
                        executor.submit(
                            self.create_snowflake_live_view,
                            snowflake_schema=table_schema,
                            snowflake_table=table_name
                        )
                    )

                for task in as_completed(create_live_view_executor_tasks):
                    if task.exception():
                        failed_tasks.append(task.exception())

                if len(failed_tasks) > 0:
                    raise RuntimeError(
                        f"There are failed tasks for Snowflake raw columns addition. Details: {failed_tasks}."
                    )

            self.logger.info(
                "SnowflakeEstuaryPersistenceHook.add_new_columns_to_raw "
                "The Snowflake raw columns were successfully added. "
                f"Snowflake landing schema pattern: {snowflake_schema_pattern}."
            )

        except Exception as ex:
            raise RuntimeError(
                "SnowflakeEstuaryPersistenceHook.add_new_columns_to_raw "
                "Error on adding new columns to Snowflake raw tables. "
                f"Details: {ex}"
            )

    def merge_raw_data(self, snowflake_schema_pattern: str) -> bool:
        """
        This function is responsible for merging the landing upcoming changes
        to the raw tables.

        Args:
            snowflake_schema_pattern (str): Schema pattern to search on landing

        Returns:
            bool: A boolean flag which is true when the process is executed successfully.
        """

        self.logger.info(
            "SnowflakeEstuaryPersistenceHook.merge_raw_data "
            "Intializing Snowflake Raw update process through Snowflake Merge."
        )

        try:
            estuary_collection_primary_keys = self.estuary_flow_hook.get_collection_primary_keys(
                collection_prefix=self.estuary_collection_prefix,
                materialization_prefix=self.estuary_materialization_prefix
            )

            landing_tables = self.__get_landing_tables(
                snowflake_schema_pattern=snowflake_schema_pattern
            )

            if len(landing_tables) == 0:
                self.logger.info(
                    "SnowflakeEstuaryPersistenceHook.merge_raw_data "
                    "There are no tables to perform data merge from landing to raw. "
                    f"Snowflake Schema Pattern: {snowflake_schema_pattern}."
                )
                return True

            with ThreadPoolExecutor(
                max_workers=self.max_parallelism,
                thread_name_prefix="snowflake-merge-raw-data"
            ) as executor:

                failed_tasks = []
                executor_tasks = []

                for landing_table in landing_tables:

                    table_schema = landing_table.get("TABLE_SCHEMA", "").upper()
                    table_name = landing_table.get("TABLE_NAME", "").upper()

                    table_primary_keys = self.__get_table_primary_keys(
                        estuary_collection_primary_keys=estuary_collection_primary_keys,
                        source_schema=table_schema,
                        source_table=table_name
                    )

                    table_columns_type: dict = eval(landing_table.get("COLUMN_TYPES", "{}"))

                    table_columns_type = {
                        column_type[0]: column_type[1]
                        for column_type in table_columns_type.items() if column_type[0] not in table_primary_keys  # noqa: E501
                    }

                    table_column_type_items = table_columns_type.items()

                    table_primary_keys_statement = list(
                        map(lambda primary_key: f'"{primary_key}"', table_primary_keys)
                    )

                    table_primary_keys_statement: str = ",".join(table_primary_keys_statement)

                    primary_keys_filter_statement = map(
                        lambda primary_key: f'source."{primary_key}" = target."{primary_key}"', table_primary_keys
                    )

                    primary_keys_filter_statement = (
                        " and ".join(primary_keys_filter_statement)
                    )

                    source_query_statement = map(
                        lambda column: f"""
                            case
                                when not (array_to_string(object_keys(flow_document), '|') ilike '%|{column[0]}|%' or array_to_string(object_keys(flow_document), '|') ilike '%|{column[0]}%' or array_to_string(object_keys(flow_document), '|') ilike '%{column[0]}|%')  then null
                                when get_ignore_case(flow_document, \'{column[0]}\')::varchar is null then 'ACTUAL_NULL'
                                else get_ignore_case(flow_document, \'{column[0]}\')::varchar
                            end as "{column[0]}"
                        """.strip(),  # noqa: E501
                        table_column_type_items
                    )
                    source_query_statement = ",".join(source_query_statement)

                    toastless_query_statement = map(
                        lambda column: self.__build_last_value_expression(column[0], table_primary_keys_statement),
                        table_column_type_items
                    )

                    toastless_query_statement = ",".join(toastless_query_statement)

                    update_values_statement = map(
                        lambda column: (
                            f'target."{column[0]}" = decode(source."{column[0]}", null, target."{column[0]}", \'ACTUAL_NULL\', null, coalesce(try_parse_json(source."{column[0]}"), source."{column[0]}"::{column[1]}))::{column[1]}' if str(column[1]).upper() == 'VARIANT'  # noqa: E501
                            else f'target."{column[0]}" = decode(source."{column[0]}", null, target."{column[0]}", \'ACTUAL_NULL\', null, source."{column[0]}")::{column[1]}'  # noqa: E501
                        ),
                        table_column_type_items
                    )
                    update_values_statement = ",\n".join(update_values_statement)

                    insert_target_table_columns_statement = map(lambda column: f'"{column[0]}"', table_columns_type.items())  # noqa: E501
                    insert_target_table_columns_statement = ",".join(insert_target_table_columns_statement)

                    insert_primary_keys_values_statement = map(lambda primary_key: f'source."{primary_key}"', table_primary_keys)  # noqa: E501
                    insert_primary_keys_values_statement = ",".join(insert_primary_keys_values_statement)

                    insert_values_statement = map(
                        lambda column: (
                            f'decode(source."{column[0]}", \'ACTUAL_NULL\', null, coalesce(try_parse_json(source."{column[0]}"), source."{column[0]}"::{column[1]}))::{column[1]}' if str(column[1]).upper() == 'VARIANT'  # noqa: E501
                            else f'decode(source."{column[0]}", \'ACTUAL_NULL\', null, source."{column[0]}")::{column[1]}'  # noqa: E501
                        ),  # noqa: E501
                        table_column_type_items
                    )
                    insert_values_statement = ",\n".join(insert_values_statement)

                    if table_primary_keys_statement == "":
                        raise RuntimeError(
                            f"There were no primary keys found for the table {table_schema}.{table_name}."
                        )

                    snowflake_merge_statement = f"""
                        merge into {self.snowflake_raw_database}.{table_schema}.{table_name} as target
                        using (
                            with landing_data as (
                                select
                                    {table_primary_keys_statement},
                                    {source_query_statement + "," if len(source_query_statement) > 0 else ""}
                                    coalesce((flow_document:_meta:source:ts_ms/1000)::integer::timestamp_tz, '1970-01-01T00:00:00+00:00'::timestamp_tz) as _source_ts_ms,
                                    coalesce(flow_document:_meta:source:loc[1], 1) as _wal_position,
                                    flow_document,
                                    flow_published_at,
                                    "_meta/op"
                                from {self.snowflake_landing_database}.{table_schema}.stream_{table_name}
                            ),
                            toastless_landing_data as (
                                select
                                    {table_primary_keys_statement},
                                    {toastless_query_statement + "," if len(toastless_query_statement) > 0 else ""}
                                    flow_document,
                                    flow_published_at,
                                    "_meta/op",
                                    _source_ts_ms,
                                    _wal_position
                                from landing_data
                            )
                            select *
                            from toastless_landing_data
                            qualify row_number() over (partition by {table_primary_keys_statement} order by _source_ts_ms desc, _wal_position desc) = 1
                        ) as source
                        on {primary_keys_filter_statement}
                        when matched
                        and (
                                source._source_ts_ms >= ((target.flow_document:_meta:source:ts_ms/1000)::integer::timestamp_tz)
                            or (source._source_ts_ms is not null and (target.flow_document:_meta:source:ts_ms/1000)::integer::timestamp_tz is null)
                        )
                        then update set {update_values_statement + (', ' if update_values_statement != '' else '')}
                                        target.flow_document = source.flow_document,
                                        target._record_merged_at = current_timestamp(),
                                        target.flow_published_at = source.flow_published_at,
                                        target."_meta/op" = source."_meta/op"
                        when not matched then insert (
                            {table_primary_keys_statement},
                            {insert_target_table_columns_statement + (', ' if insert_target_table_columns_statement != '' else '')}
                            flow_document,
                            flow_published_at,
                            "_meta/op",
                            _record_merged_at
                        ) values (
                            {insert_primary_keys_values_statement},
                            {insert_values_statement + (', ' if insert_values_statement != '' else '')}
                            source.flow_document,
                            source.flow_published_at,
                            source."_meta/op",
                            current_timestamp()
                        )
                    """  # noqa: E501

                    executor_tasks.append(
                        executor.submit(
                            snu.execute_query,
                            query=snowflake_merge_statement,
                            role=self.snowflake_role,
                            warehouse=self.snowflake_warehouse
                        )
                    )

                for task in as_completed(executor_tasks):
                    if task.exception():
                        failed_tasks.append(str(task.exception()))

                if len(failed_tasks) > 0:
                    raise RuntimeError(
                        "There are failed tasks for Snowflake raw data merge. Details: " + '\n'.join(failed_tasks)
                    )

            self.logger.info(
                "SnowflakeEstuaryPersistenceHook.merge_raw_data The Snowflake raw data were successfully merged."
                f" Snowflake schema pattern: {snowflake_schema_pattern}."
            )
        except Exception as ex:
            raise RuntimeError(
                f"SnowflakeEstuaryPersistenceHook.merge_raw_data Error when merging Snowflake raw data. Details: {ex}"
            )

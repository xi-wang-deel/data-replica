from datetime import datetime
from typing import List, Dict, Any, Optional
import json
from concurrent.futures import ThreadPoolExecutor, as_completed

from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.airflow_utils import is_prod
from data_classification.utils.logger_config import get_logger
from deel_custom_packages.utils.snowflake_utils import execute_query, snowflake_connection
from data_classification.models.ingestion import (
    SchemaSnapshot
)

RAW_DB = "RAW" if is_prod() else "DEV_RAW"


class SnowflakeServiceError(Exception):
    """Base exception for Snowflake service errors"""
    pass


class SnowflakeService:
    def __init__(self, execute_query=execute_query, logger=None):
        """
        Initialize SnowflakeService with dependencies

        Args:
            execute_query: Function to execute Snowflake queries
            logger: Optional logger instance
        """
        self.execute_query = execute_query
        self.logger = logger or get_logger(__name__)

    def get_raw_schema(self, database: str = RAW_DB, timestamp: Optional[datetime] = None) -> SchemaSnapshot:
        """
        Query Snowflake information schema to get current RAW database schema

        Args:
            database: Default param is the RAW db, but the user can specify if desired to run against a sandbox
            timestamp: Optional timestamp to use for the snapshot (defaults to now)

        Returns:
            SchemaSnapshot: Current schema state

        Raises:
            SnowflakeServiceError: If query fails or results are invalid
        """
        query = f"""
        WITH filtered_tables AS (
            SELECT
                table_catalog,
                table_schema,
                table_name
            FROM {database}.information_schema.tables
            WHERE table_schema NOT IN (
                'INFORMATION_SCHEMA',
                'FIVETRAN_LOG_2_FIVETRAN_PLATFORM',
                'FIVETRAN_LOG_FIVETRAN_PLATFORM',
                'FIVETRAN_LOG_2_STG_FIVETRAN_PLATFORM',
                'FIVETRAN_LOG_STG_FIVETRAN_PLATFORM'
            )
            AND table_type = 'BASE TABLE'
            AND (
                table_name NOT ILIKE '%TMP%'
                AND table_name NOT ILIKE 'STAGING_MERGE%' -- Filter to amplitude ingestion
                AND table_name NOT ILIKE 'STAGING_EVENT%' -- Filter to amplitude ingestion
                AND table_name NOT ILIKE 'TEST_INFRA_TABLE%' -- Filter to API test ingestion
                AND table_name NOT ILIKE '%_DELTA%' -- Filter out delta tables
                AND table_name NOT ILIKE 'MERGE_IDS%' -- Filter to amplitude ingestion
            )
        )
        SELECT
            CONCAT(c.table_catalog, '.', c.table_schema, '.', c.table_name) as table_reference,
            LOWER(c.column_name) as column_name,
            lower(c.data_type) as data_type,
            c.table_schema
        FROM {database}.information_schema.columns c
        INNER JOIN filtered_tables t
            ON  t.table_catalog = c.table_catalog
            AND t.table_schema = c.table_schema
            AND t.table_name = c.table_name
        ORDER BY table_reference, column_name
        """

        try:
            self.logger.info(f"Fetching current '{database}' database schema from Snowflake...")
            results = self.execute_query(query=query, returns_results=True)

            # Group results by table
            tables = {}
            for row in results:
                table_ref = row['TABLE_REFERENCE']
                column_name = row['COLUMN_NAME']

                if table_ref not in tables:
                    tables[table_ref] = set()
                tables[table_ref].add(column_name)

            self.logger.info(f"Found {len(tables)} tables in '{database}' database")
            return SchemaSnapshot(
                timestamp=timestamp or datetime.now(),
                tables=tables
            )

        except Exception as e:
            error_msg = f"Failed to fetch '{database}' schema: {str(e)}"
            self.logger.error(error_msg)
            raise SnowflakeServiceError(error_msg) from e

    def _send_variant_notification(self, variant_columns: Dict[str, List[str]], database: str):
        """
        Send Slack notification about VARIANT columns.
        """

        channel = "C06FPFFQKS9" if is_prod() else "C06E8Q1SF1R"

        message = [
            ":warning: *VARIANT Column Detection in DEEL_ Schemas*",
            f"Database: `{database}`\n",
            "The following tables contain VARIANT columns that require custom classification:"
        ]

        for table_ref, columns in variant_columns.items():
            message.append(f"\n*Table*: `{table_ref}`")
            message.append("*VARIANT Columns*:")
            for col in columns:
                message.append(f"  • `{col}`")

        message.append(
            "\n:point_right: Please manually classify these Variant columns just ingested.")

        try:
            slack.send_message(
                message="\n".join(message),
                context={},  # Empty context is fine for basic messages
                channel=channel
            )
        except Exception as e:
            self.logger.error(f"Failed to send VARIANT column notification: {str(e)}")

    def _classify_single_table(
            self,
            connection,
            table_ref: str,
            table_data: Dict[str, Any]
    ) -> Dict[str, Any]:
        """
        Process classification for a single table using shared connection.
        Handles both new tables (using auto_tag=TRUE) and tables with new columns.

        Args:
            connection: Shared Snowflake connection
            table_ref: Reference to the table being classified
            table_data: Table metadata including is_new_table and new_columns info

        Returns:
            Dict containing classification results and execution info for the table
        """
        table_start_time = datetime.now()
        self.logger.info(f"Classifying table: {table_ref}")

        try:
            # Configure classification based on table type
            auto_tag = table_data["is_new_table"]
            query = f"""
            CALL SYSTEM$CLASSIFY(
                '{table_ref}',
                {{
                    'auto_tag': {'TRUE' if auto_tag else 'FALSE'},
                    'sample_count': 1000
                }}
            )
            """

            # Execute classification
            cursor = connection.cursor()
            results = cursor.execute(query)
            rows = results.fetchall()
            column_names = [desc[0] for desc in results.description]
            result = [dict(zip(column_names, row)) for row in rows]

            if not result or not result[0]:
                raise SnowflakeServiceError(f"No classification results for {table_ref}")

            # Parse classification results
            classification_data = self._parse_classification_result(result[0])

            # Process results
            columns_data = {}

            # For new tables, process all columns. For modified tables, only new columns
            target_columns = (table_data["new_columns"] if not table_data["is_new_table"]
                              else classification_data.keys())

            for col_name, col_data in classification_data.items():
                # Check if column is in our target set
                if col_name.lower() not in {col.lower() for col in target_columns}:
                    continue

                recommendation = col_data.get('recommendation', {})
                privacy_category = recommendation.get('privacy_category', '').upper()
                semantic_category = recommendation.get('semantic_category', '').upper()
                confidence_score = col_data.get('confidence_score', 0.0)

                # Only include columns that have actual classifications
                if privacy_category and semantic_category:
                    columns_data[col_name.lower()] = {
                        "privacy_category": privacy_category,
                        "semantic_category": semantic_category,
                        "confidence_score": confidence_score
                    }

            # For tables with new columns (not new tables), generate and execute ALTER statements
            if not auto_tag and columns_data:
                alter_statements = self._generate_alter_statements(
                    table_ref,
                    columns_data
                )
                for stmt in alter_statements:
                    cursor.execute(stmt)

            # Calculate execution time
            execution_time = (datetime.now() - table_start_time).total_seconds()

            # Return successful result with all data
            return {
                "table_ref": table_ref,
                "success": True,
                "data": {
                    "is_new_table": table_data["is_new_table"],
                    "columns": columns_data,
                    "execution_time": execution_time
                }
            }

        except Exception as e:
            self.logger.error(f"Failed to classify {table_ref}: {str(e)}")
            return {
                "table_ref": table_ref,
                "success": False,
                "error": str(e)
            }

    @staticmethod
    def _generate_alter_statements(
            table_ref: str,
            columns_data: Dict[str, Dict[str, str]]
    ) -> List[str]:
        """
        Generate ALTER TABLE statements for columns based on classification results.

        Args:
            table_ref: The table reference to alter
            columns_data: Dictionary of column classifications with privacy and semantic categories

        Returns:
            List[str]: List of ALTER TABLE statements
        """
        statements = []

        for col_name, col_data in columns_data.items():
            privacy_category = col_data.get('privacy_category')
            semantic_category = col_data.get('semantic_category')

            if privacy_category and semantic_category:
                stmt = f"""
                ALTER TABLE {table_ref} MODIFY
                    COLUMN {col_name} SET TAG
                    SNOWFLAKE.CORE.PRIVACY_CATEGORY = '{privacy_category}',
                    SNOWFLAKE.CORE.SEMANTIC_CATEGORY = '{semantic_category}'
                """
                statements.append(stmt)

        return statements

    def process_classifications(
            self,
            changes_data: Dict[str, Any]
    ) -> Dict[str, Any]:
        """
        Process classifications for changed and new tables.

        Args:
            changes_data: Dictionary containing schema changes from snapshot_service

        Returns:
            Dict containing classification results and metrics
        """
        classification_results = {
            "timestamp": datetime.now().isoformat(),
            "tables": {},
            "summary": {
                "total_tables": 0,
                "successful_tables": 0,
                "failed_tables": 0,
                "total_columns": 0
            }
        }

        if not changes_data.get("changes"):
            self.logger.info("No changes to classify")
            return classification_results

        start_time = datetime.now()

        # First, check for VARIANT columns in changes
        variant_query = """
        SELECT
            CONCAT(c.table_catalog, '.', c.table_schema, '.', c.table_name) as table_reference,
            LOWER(c.column_name) as column_name,
            c.data_type as data_type
        FROM raw.information_schema.columns c
        WHERE CONCAT(c.table_catalog, '.', c.table_schema, '.', c.table_name) IN (
            {table_refs}
        )
        """

        # Get list of changed tables and format for SQL IN clause
        table_refs = ", ".join(f"'{table}'" for table in changes_data["changes"].keys())
        if table_refs:
            self.logger.info(f"Checking for VARIANT columns in {len(changes_data['changes'])} changed tables")

            variant_results = self.execute_query(
                query=variant_query.format(table_refs=table_refs),
                returns_results=True
            )
            self.logger.info(f"Retrieved {len(variant_results)} columns to check for VARIANT type")

            new_variant_columns = {}
            deel_schemas_checked = 0
            variant_columns_found = 0

            for row in variant_results:
                table_ref = row['TABLE_REFERENCE']
                col_name = row['COLUMN_NAME']
                schema_name = table_ref.split('.')[1]
                data_type = row['DATA_TYPE'].upper()

                # Log DEEL_ schema check
                if schema_name.startswith('DEEL_'):
                    deel_schemas_checked += 1

                    if data_type == 'VARIANT':
                        variant_columns_found += 1
                        self.logger.debug(
                            f"Found VARIANT column: {col_name} "
                            f"in DEEL_ table: {table_ref}"
                        )

                        # Check if it's a new column
                        if col_name in changes_data["changes"][table_ref]["new_columns"]:
                            if table_ref not in new_variant_columns:
                                new_variant_columns[table_ref] = []
                                self.logger.info(f"Found first new VARIANT column in table {table_ref}")

                            new_variant_columns[table_ref].append(col_name)
                            self.logger.info(
                                f"New VARIANT column detected - "
                                f"Column: {col_name}, "
                                f"Table: {table_ref}, "
                                f"Schema: {schema_name}"
                            )

            # Send notification if new VARIANT columns found
            if new_variant_columns:
                self.logger.info(
                    f"VARIANT column detection complete - "
                    f"Found {sum(len(cols) for cols in new_variant_columns.values())} new VARIANT columns "
                    f"across {len(new_variant_columns)} tables. "
                    f"(Checked {deel_schemas_checked} DEEL_ columns, "
                    f"found {variant_columns_found} total VARIANT columns)"
                )
                self._send_variant_notification(new_variant_columns, RAW_DB)
            else:
                self.logger.info(
                    f"No new VARIANT columns found "
                    f"(Checked {deel_schemas_checked} DEEL_ columns, "
                    f"found {variant_columns_found} total VARIANT columns)"
                )

        # Create single connection for all threads to use
        with snowflake_connection() as connection:
            # Process tables in parallel using ThreadPoolExecutor
            with ThreadPoolExecutor(max_workers=8) as executor:
                futures = {
                    executor.submit(
                        self._classify_single_table,
                        connection=connection,
                        table_ref=table_ref,
                        table_data=table_data
                    ): table_ref
                    for table_ref, table_data in changes_data["changes"].items()
                }

                # Collect results as they complete
                for future in as_completed(futures):
                    result = future.result()
                    if result["success"]:
                        table_result = result["data"]

                        # Only include tables that have classified columns
                        if table_result["columns"]:
                            table_ref = result["table_ref"]
                            classification_results["tables"][table_ref] = table_result
                            classification_results["summary"]["successful_tables"] += 1
                            classification_results["summary"]["total_columns"] += len(table_result["columns"])
                    else:
                        classification_results["summary"]["failed_tables"] += 1
                        self.logger.error(f"Failed to process {result['table_ref']}: {result['error']}")

        classification_results["summary"]["total_tables"] = (
                classification_results["summary"]["successful_tables"] +
                classification_results["summary"]["failed_tables"]
        )

        total_execution_time = (datetime.now() - start_time).total_seconds()
        self.logger.info(f"Completed classifications in {total_execution_time:.2f} seconds")

        return classification_results

    @staticmethod
    def _parse_classification_result(result: Any) -> Dict[str, Any]:
        """Parse the SYSTEM$CLASSIFY result into a usable format."""
        try:
            # Handle string result
            if isinstance(result, str):
                classify_result = json.loads(result)
            # Handle dictionary result
            elif isinstance(result, dict):
                classify_result = result.get('SYSTEM$CLASSIFY', {})
                if isinstance(classify_result, str):
                    classify_result = json.loads(classify_result)
            else:
                raise SnowflakeServiceError(f"Unexpected classification result type: {type(result)}")

            return classify_result.get('classification_result', {})
        except Exception as e:
            raise SnowflakeServiceError(f"Failed to parse classification result: {str(e)}") from e

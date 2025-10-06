from enum import Enum

from airflow.hooks.base import BaseHook

from deel_custom_packages.utils.snowflake_utils import Snowflake


class FileFormats(Enum):
    PARQUET = 'parquet'


class S3DataImportHook(BaseHook):
    """
    This class is responsible for handling the Snowflake
    data import operations for data stored in S3.

    Args:
        snowflake_warehouse (str): Snowflake warehouse to process the
            data import.
        snowflake_role (str): Snowflake role to execute the data import.
        snowflake_target_database (str): Snowflake target import database.
        snowflake_target_schema (str): Snowflake target import schema.
    Returns:
        S3DataImportHook: An instance of S3DataImportHook.
    """

    def __init__(
        self,
        snowflake_warehouse: str,
        snowflake_role: str,
        snowflake_target_database: str,
        snowflake_target_schema: str,
        snowflake_environment: str
    ):
        self.snowflake_warehouse = snowflake_warehouse
        self.snowflake_role = snowflake_role
        self.snowflake_target_database = snowflake_target_database
        self.snowflake_target_schema = snowflake_target_schema
        self.snowflake_environment = snowflake_environment

        self.file_formats: dict = {
            "parquet": {
                "file_format_name": "import_parquet_file_format",
                "create_statement": f"""
                    CREATE FILE FORMAT IF NOT EXISTS {self.snowflake_target_database}.{self.snowflake_target_schema}.import_parquet_file_format
                    TYPE = PARQUET;
                """  # noqa: E501
            }
        }

        self.snowflake = Snowflake(snowflake_environment)

    def __create_file_format(self, file_format: FileFormats) -> str:
        """
        This function is responsible for creating the Snowflake file format
        before inserting data into the destination table.

        Args:
            file_format (FileFormats): An Enum value referencing the desired
                file format to be imported.

        Returns:
            str: A string containing the Snowflake file format name.
        """

        self.log.info(f"Creating Snowflake File Format for {file_format.value}")

        create_file_format_statement: dict = (
            self.file_formats.get(file_format.value, None)
        )

        if not create_file_format_statement:
            raise RuntimeError(
                f"The file format {file_format.value} is not avilable, please contact the library maintainer."
            )

        self.snowflake.execute_query(
            query=create_file_format_statement.get("create_statement"),
            warehouse=self.snowflake_warehouse,
            role=self.snowflake_role
        )

        return create_file_format_statement.get("file_format_name")

    def __create_snowflake_table(
        self,
        snowflake_table: str,
        snowflake_stage: str,
        snowflake_file_format: str,
        snowflake_stage_file_path: str,
        overwrite: bool = False
    ) -> str:
        """
        This function create the Snowflake table if it doesn't exist
        in the target database.schema.

        Args:
            snowflake_table (str): Snowflake target table name.
            snowflake_stage (str): Snowflake source stage name.
            snowflake_file_format (str): Snowflake file format name.
            snowflake_stage_file_path (str): Snowflake stage relative file path.
            overwrite (bool): A boolean flag which when true recreates the Snowflake target table.

        Returns:
            str: A string containing the created table fully qualified name.
        """

        table_qualified_name: str = f"{self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_table}"

        self.log.info(f"Creating Snowflake Table {table_qualified_name} based on source file template.")

        create_table_statement: str = f"""
            CREATE {'OR REPLACE' if overwrite else ''} TABLE {'IF NOT EXISTS' if not overwrite else ''} {table_qualified_name}
            USING TEMPLATE (
                SELECT
                    ARRAY_AGG(OBJECT_CONSTRUCT(*))
                FROM TABLE (
                    INFER_SCHEMA(
                        LOCATION => '@{self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_stage}/{snowflake_stage_file_path}',
                        FILE_FORMAT => '{self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_file_format}'
                    )
                )
            )
        """  # noqa: E501

        self.snowflake.execute_query(
            query=create_table_statement,
            role=self.snowflake_role,
            warehouse=self.snowflake_warehouse
        )

        return table_qualified_name

    def __is_data_available(
        self,
        snowflake_stage: str,
        snowflake_stage_file_path: str,
        snowflake_file_format: str
    ) -> bool:
        """
        This function queries Snowflake staging are using the given path
        and staging info parameters and verifies if there is data available in
        the staging area to prevent empty overwrites.

        Args:
            snowflake_stage (str): Snowflake source stage name.
            snowflake_stage_file_path (str): The file relative path within the Snowflake stage.
            snowflake_file_format (str): Snowflake file format full file name.

        Returns:
            bool: A boolean flag which is true when at least one record is returned by the query.
        """

        staging_query_statement: str = f"""
            select
                count(*) as record_count
            from @{self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_stage} (
                pattern => '.*.{snowflake_stage_file_path}.*.',
                file_format => '{self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_file_format}'
            )
        """

        query_results: list[dict] = self.snowflake.execute_query(
            query=staging_query_statement,
            warehouse=self.snowflake_warehouse,
            role=self.snowflake_role,
            returns_results=True
        )

        return query_results[0]["RECORD_COUNT"] > 0

    def load(
        self,
        snowflake_table: str,
        snowflake_stage: str,
        snowflake_stage_file_path: str,
        file_format: FileFormats,
        overwrite: bool = False
    ) -> bool:
        """
        This function executes the Snowflake data import steps, including
        table creation, file format creation and data load.

        Args:
            snowflake_table (str): Snowflake target table name.
            snowflake_stage (str): Snowflake source stage name.
            snowflake_stage_file_path (str): The file relative path within the Snowflake stage.
            file_format (FileFormats): Source file format.

        Returns:
            bool: A boolean flag which is true whent the operation is successfully executed.
        """

        target_table_qualified_name: str = (
            f"{self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_table}"
        )

        self.log.info(
            f"Importing data into {target_table_qualified_name}. "
            f"Overwrite: {overwrite}. File Format: {file_format.value}. Stage File Path: {snowflake_stage_file_path}."
        )

        if not overwrite:
            raise RuntimeError(
                "Incremental load is not suported by this feature yet, please contact the Data Platform team."
            )

        snowflake_file_format: str = self.__create_file_format(
            file_format=file_format
        )

        if not self.__is_data_available(
            snowflake_stage=snowflake_stage,
            snowflake_stage_file_path=snowflake_stage_file_path,
            snowflake_file_format=snowflake_file_format
        ):
            self.log.warning(
                f"There is no data in the staging area, skipping data import for {target_table_qualified_name}"
            )

            return False

        snowflake_table: str = self.__create_snowflake_table(
            snowflake_table=snowflake_table,
            snowflake_stage=snowflake_stage,
            snowflake_file_format=snowflake_file_format,
            snowflake_stage_file_path=snowflake_stage_file_path,
            overwrite=overwrite
        )

        snowflake_copy_statement: str = f"""
            COPY INTO {target_table_qualified_name}
            FROM @{self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_stage}
            PATTERN = '.*.{snowflake_stage_file_path}.*.'
            MATCH_BY_COLUMN_NAME = CASE_INSENSITIVE
            FORCE = {str(overwrite).upper()}
        """

        self.snowflake.execute_query(
            query=snowflake_copy_statement,
            role=self.snowflake_role,
            warehouse=self.snowflake_warehouse
        )

        self.log.info(
            f"Data was successfully imported to {target_table_qualified_name}. "
            f"Overwrite: {overwrite}. File Format: {file_format.value}. Stage File Path: {snowflake_stage_file_path}."
        )

        return True

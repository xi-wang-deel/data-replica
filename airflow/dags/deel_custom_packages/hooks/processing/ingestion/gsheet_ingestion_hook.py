from airflow.hooks.base import BaseHook
from deel_custom_packages.hooks.api.gsheet_hook import GoogleSheetClient
from deel_custom_packages.utils.snowflake_utils import SnowflakeLoader, Snowflake
from deel_custom_packages.utils.aws_utils import S3Interface
import json
import os


class GSheetIngestionHook(BaseHook):
    def __init__(
            self,
            sheet_name: str,
            sheet_url: str,
            named_range: str,
            database: str,
            schema: str,
            service_account_info: dict,
            scopes=None,
            role: str = None,
            *args,
            **kwargs,
            ):
        self.gsheet_client = GoogleSheetClient(service_account_info=service_account_info, scopes=scopes)
        self.sheet_name = sheet_name.replace(" ", "_").lower()
        self.sheet_url = sheet_url
        self.named_range = named_range
        self.s3_interface = S3Interface()
        self.database = database
        self.schema = schema
        self.table_name = sheet_name.replace(" ", "_").lower()
        self.stage = f"@{self.database}.{self.schema}.airflow"
        self.role = role
        self.file_format = "google_sheet_ingestion_json_format"

    def create_file_format(self) -> None:
        conn = Snowflake(snowflake_env="prod")
        main_query = f"""
            USE DATABASE {self.database};
            USE SCHEMA {self.schema};
            CREATE OR REPLACE FILE FORMAT {self.file_format}
            TYPE = 'JSON'
            STRIP_OUTER_ARRAY = TRUE
            STRIP_NULL_VALUES = FALSE
            COMPRESSION = AUTO
            ENABLE_OCTAL = FALSE
            ALLOW_DUPLICATE = FALSE
            IGNORE_UTF8_ERRORS = FALSE
            NULL_IF = ('NULL', 'NUL', '')
        """

        return conn.execute_query(query=main_query.split(";"), role=self.role)

    def get_named_range_records(self) -> dict:
        """
        Returns all rows from the named range as list of dictionaries.
        """
        self.gsheet_client.connect()
        data = self.gsheet_client.get_data_from_named_range(sheet_url=self.sheet_url, named_range=self.named_range)
        filepath = f"tmp/google_sheets/{self.table_name}.json"
        dirpath = os.path.dirname(filepath)
        os.makedirs(dirpath, exist_ok=True)

        with open(filepath, "w") as file:
            json.dump(data, file, indent=4)

        self.log.info(f"Data from the sheet {self.sheet_name} and named range {self.named_range} saved to {filepath}.")

        return filepath

    def ingest_via_snowflake_stage(self) -> dict:
        """
        Ingests data from the named range.
        """
        filepath = self.get_named_range_records()
        self.create_file_format()
        sf_stage_loader = SnowflakeLoader(
            filepath=filepath,
            full_table_name=f"{self.database}.{self.schema}.{self.table_name}",
            stage=f"{self.stage}/{self.table_name}",
            file_format="JSON",
            add_audit_cols=True,
            is_delta_load=False,
            role=self.role,
        )
        stage_filepath = sf_stage_loader.load_stage()
        sf_stage_loader.create_table(stage_file_path=stage_filepath)
        sf_stage_loader.load_table(stage_file_path=stage_filepath, file_format=self.file_format)
        self.log.info(f"Sheet {self.sheet_name} and named range {self.named_range} data ingested to Snowflake.")

        try:
            os.remove(filepath)
            self.log.info(f"Temporary file {filepath} deleted.")
        except Exception as e:
            self.log.error(f"Error deleting temporary file {filepath}: {e}")

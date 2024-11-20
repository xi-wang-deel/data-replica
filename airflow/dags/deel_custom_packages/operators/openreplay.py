import os
import logging
from typing import Any, Dict
from airflow.models.baseoperator import BaseOperator

from deel_custom_packages.utils.snowflake_utils import get_table_column_names
from deel_custom_packages.utils.aws_utils import S3Interface, Secrets, prep_copy_file
from deel_custom_packages.utils.airflow_utils import make_request, write_dict_csv


class OpenReplayOpperator(BaseOperator):

    tables = {}
    base_url = "https://openreplay-new.deel.tools/api/v1"
    project_key = "3AJc63x4yDtP2iazpygW"

    def execute(self, context: dict):
        self.raw_db = os.getenv("SNOWFLAKE_RAW_DB")
        self.missing_cols: Dict[str, set] = {}
        self._get_assist_sessions()

        if not self.tables:
            logging.info("There is no new data to process")
            return

        s3 = S3Interface()
        csv_files = [
            write_dict_csv(f"{name}.csv", data) for name, data in self.tables.items()
        ]

        [
            logging.warning(
                "******** Ignoring this list of new columns from table {}: ********"
                "\n{}".format(table, "\n".join(missing))
            )
            for table, missing in self.missing_cols.items()
        ]

        # Upload files to S3 and remove them from local storage
        query = prep_copy_file(s3, csv_files, "openreplay", wipe_local_files=True)

        return query

    def _get_assist_sessions(self):
        token = Secrets.get_secret("OPENREPLAY_AUTH_HEADER")
        headers = {"Authorization": token}
        table_name = "openreplay_api_assist_sessions"
        self.existing_columns = get_table_column_names(self.raw_db, "api", table_name)

        endpoint_url = f"{self.base_url}/{self.project_key}/assist/sessions"
        logging.info(f"Calling URL {endpoint_url}")
        rsl: Dict[str, Any] = make_request(endpoint_url, headers=headers).json()
        logging.info("Api results:")
        logging.info(rsl)
        r: Dict[str, Any] = rsl.get("data")
        for result in r.get("sessions", []):
            result: Dict[str, Any] = result
            self._holder(table_name, result)
        return

    def _holder(self, table_name: str, data: dict):
        if not data:
            return

        self.tables.setdefault(table_name, {"headers": set(), "rows": []})[
            "headers"
        ].update(data.keys())
        self.tables[table_name]["rows"].append(data)
        return

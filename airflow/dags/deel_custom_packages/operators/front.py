import os
from datetime import datetime
import time
from airflow.models.baseoperator import BaseOperator
from deel_custom_packages.hooks.front import FrontHook
from deel_custom_packages.utils.aws_utils import S3Interface, prep_copy_file
from deel_custom_packages.utils.airflow_utils import log


BASE_URL = "https://api2.frontapp.com/analytics/exports"


class FrontApiOperator(BaseOperator):

    tables = {}

    def __init__(
        self,
        report_type: str,
        columns_list: list[str],
        data_interval_start: str,
        data_interval_end: str,
        wait_time_seconds: int,
        max_api_retry: int,
        **kwargs,
    ):
        super().__init__(**kwargs)

        self.report_type = report_type
        self.columns_list = columns_list
        self.data_interval_start = datetime.strptime(
            data_interval_start, "%Y-%m-%d"
        ).timestamp()
        self.data_interval_end = datetime.strptime(
            data_interval_end, "%Y-%m-%d"
        ).timestamp()
        self.payload = {
            "columns": columns_list,
            "type": report_type,
            "start": int(
                datetime.strptime(data_interval_start, "%Y-%m-%d").timestamp()
            ),
            "end": int(datetime.strptime(data_interval_end, "%Y-%m-%d").timestamp()),
        }
        self.headers = {
            "accept": "application/json",
            "content-type": "application/json",
            "authorization": "",
        }
        self.wait_time_seconds = wait_time_seconds
        self.max_api_retry = max_api_retry

    def execute(self, context: dict):
        self.hook = FrontHook(**context)
        return self._fetch_records(endpoint=self.report_type)

    def _get_file_link(self, url):
        log.info(f"Calling URL {url}")
        done = False
        tries = 0
        while not done and tries < self.max_api_retry:
            response = self.hook.get(endpoint=url, is_full_url=True)
            if response.get("status") == "done":
                done = True
            else:
                tries += 1
                time.sleep(self.wait_time_seconds)
        return response.get("url")

    def _fetch_records(self, endpoint):
        table_name = f"t_front_{endpoint}_api_data"
        log.info(f"Calling URL {table_name}")
        r = self.hook.post(
            endpoint="analytics/exports",
            json=self.payload,
        )
        file_link = self._get_file_link(r.get("_links")["self"])
        return self._make_copy_command(file_link, table_name)

    def _make_copy_command(self, csv_url: str, table_name: str):
        if not csv_url:
            return
        s3 = S3Interface()
        response_generator = self.hook.get(endpoint=csv_url, output_type="text", is_full_url=True, stream=True)
        file_path = os.path.join("/tmp", f"{table_name}.csv")

        csv_headers = next(response_generator).replace(".", "_")
        log.info(f"Writing CSV file to: {file_path}")
        with open(file_path, "w") as f:
            f.write(csv_headers + "\n")
            for line in response_generator:
                f.write(line + "\n")

        # Upload files to S3 and remove them from local storage
        query = prep_copy_file(
            s3,
            [file_path],
            "front",
            do_truncate=True,
            add_column_quotes=True,
            wipe_local_files=True
        )
        return query

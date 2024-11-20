import os
from datetime import datetime
import time
import logging
import requests
from airflow.models.baseoperator import BaseOperator

from deel_custom_packages.utils.aws_utils import S3Interface, Secrets, prep_copy_file
from deel_custom_packages.utils.airflow_utils import make_request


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
        return self._fetch_records(endpoint=self.report_type)

    def _create_export(self):
        response = requests.post(BASE_URL, json=self.payload, headers=self.headers)

        return response

    def _get_file_link(self, url):
        logging.info(f"Calling URL {url}")
        response = make_request(url=url, headers=self.headers).json()
        tries = 1
        while response["status"] != "done":
            if tries > self.max_api_retry:
                break
            logging.info(f"Try : {tries}")
            tries += 1
            time.sleep(self.wait_time_seconds)
            response = make_request(url=url, headers=self.headers).json()
        print(response)
        return response.get("url")

    def _fetch_records(self, endpoint):
        token = Secrets.get_secret("FRONT_API_TOKEN_AIRFLOW")
        self.headers["authorization"] = f"Bearer {token}"

        table_name = f"t_front_{endpoint}_api_data"

        logging.info(f"Calling URL {table_name}")
        r = self._create_export().json()
        file_link = self._get_file_link(r.get("_links")["self"])
        return self._make_copy_command(file_link, table_name)

    def _make_copy_command(self, csv_url: str, table_name: str):
        if not csv_url:
            return
        s3 = S3Interface()
        response = make_request(url=csv_url, headers=self.headers)
        file_path = os.path.join("/tmp", f"{table_name}.csv")
        if response.status_code == 200:
            with open(file_path, "wb") as f:
                f.write(response.content)
            print("CSV file downloaded successfully")
        else:
            print("Failed to download CSV file. Status code:", response.status_code)

        print(file_path)

        # Upload files to S3 and remove them from local storage
        query = prep_copy_file(
            s3,
            [file_path],
            "front",
            do_truncate=True,
            add_column_quotes=True,
            wipe_local_files=True
        )
        print(query)
        return query

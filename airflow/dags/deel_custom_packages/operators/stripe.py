import os
import logging
import urllib.parse
import time
from typing import Dict
from airflow.exceptions import AirflowException
from airflow.models import SkipMixin
from airflow.models.baseoperator import BaseOperator
from datetime import datetime, timezone
from deel_custom_packages.hooks.stripe import StripeHook
from deel_custom_packages.utils.snowflake_utils import (
    get_last_updated_at,
    get_table_column_names,
)
from deel_custom_packages.utils.aws_utils import S3Interface, prep_copy_file
from deel_custom_packages.utils.airflow_utils import (
    write_dict_csv,
    write_generator_object,
)


log = logging.getLogger("airflow.task")


class StripeOperator(BaseOperator):

    tables = {}

    def execute(self, context: dict):
        self.hook = StripeHook(**context)
        self.missing_cols: Dict[str, set] = {}
        self._fetch_records(endpoint="disputes")
        self._fetch_records(endpoint="charges")

        if not self.tables:
            logging.info("There is no new data to process")
            return "use schema raw.api;"

        table_headers = {name: data["headers"] for name, data in self.tables.items()}
        ti = context["ti"]
        ti.xcom_push(key="table_headers", value=table_headers)

        s3 = S3Interface()
        csv_files = [
            write_dict_csv(f"{name}.csv", data) for name, data in self.tables.items()
        ]

        copy_sql = prep_copy_file(s3, csv_files, "stripe", do_truncate=False)
        ti.xcom_push(
            key="copy_sql",
            value=copy_sql,
        )
        return

    def _fetch_records(self, endpoint):
        table_name = f"stripe_{endpoint}_api_data"
        self.existing_columns = get_table_column_names(
            os.getenv("SNOWFLAKE_RAW_DB"), "api", table_name
        )

        last_created_at = get_last_updated_at(
            os.getenv("SNOWFLAKE_RAW_DB"),
            "api",
            table_name,
            date_col="created",
        )
        endpoint = f"/v1/{endpoint}"
        params = {
            "limit": 100,
        }
        if last_created_at:
            params["created[gt]"] = last_created_at
        self.existing_columns = get_table_column_names(
            os.getenv("SNOWFLAKE_RAW_DB"), "api", table_name
        )
        has_more = True
        while has_more:
            r = self.hook.get(
                endpoint=endpoint, params=params, actual_data_keypath="data"
            )
            has_more = r.get("has_more")
            result = r.get("data")
            if (
                not result
            ):  # If no more disputes are available, the resulting array will be empty.
                break
            last_record_id = result[-1].get("id")
            params["starting_after"] = last_record_id
            for rsl in result:
                self._holder(table_name, rsl)
        return

    def _holder(self, table_name: str, data: dict):
        if not data:
            return
        self.tables.setdefault(table_name, {"headers": set(), "rows": []})[
            "headers"
        ].update(data.keys())
        self.tables[table_name]["rows"].append(data)
        return


class StripeReportsOperator(BaseOperator, SkipMixin):
    """
    This is a helper class to fetch reports from stripe.
    Reports in stripe have a 3 step process to access
    - POST request to create the report
    - GET request to check the status of the report
    - GET request to get the report data
    """

    def __init__(
        self,
        report_name: str,
        start_date: str,
        end_date: str,
        columns: list = None,
        *args,
        **kwargs,
    ):
        self.report_name = report_name
        self.start_date = start_date
        self.end_date = end_date
        self.table_name = self.report_name.replace(".", "_")
        self.columns = columns
        super().__init__(*args, **kwargs)

    def execute(self, context: dict):
        self.hook = StripeHook(**context)
        log.info(
            f"Creating report {self.report_name} for dates from {self.start_date} to {self.end_date}"
        )
        report_id = self._create_report()
        report_file_url = self._get_report_status(report_id)
        if report_file_url:
            return self._get_report_data(report_file_url, context)

    def _str_to_unix(self, date: str):
        date_object = datetime.strptime(date, "%Y-%m-%d")
        date_object = date_object.replace(tzinfo=timezone.utc)
        unix_timestamp = int(date_object.timestamp())

        return unix_timestamp

    def _create_report(self) -> str:
        """
        Creates a report in stripe using the report name and start and end date parameters.
        The POST cannot accept params, so they had to be pre-prepared in the URL
        """
        start_date = self._str_to_unix(self.start_date)
        end_date = self._str_to_unix(self.end_date)

        params = {
            "report_type": self.report_name,
            "parameters[interval_start]": start_date,
            "parameters[interval_end]": end_date,
        }
        # We cannot pass params as a dict due to the square brackets in the URL. We need to correctly parse them.
        # Also, there are keys that repeat (see below), therefore we cannot construct a dict.
        query_string = urllib.parse.urlencode(params, safe="[]")
        if self.columns:
            for col in self.columns:
                query_string += f"&parameters[columns][]={col}"

        endpoint = f"/v1/reporting/report_runs?{query_string}"
        report_id = self.hook.post(endpoint=endpoint, data_keypath="id")

        return report_id

    def _get_report_status(self, report_id: str) -> str:
        """
        Get the report status using the report ID.
        We wait for 5 minutes before checking the status again.
        """
        endpoint = f"/v1/reporting/report_runs/{report_id}"
        status = "pending"
        report_file_url = None
        while status == "pending":
            r = self.hook.get(endpoint=endpoint)
            status = r["status"]

            if status == "succeeded":
                report_file_url = r["result"]["url"]
                has_more = r["result"]["links"]["has_more"]
                if has_more:
                    raise AirflowException(
                        "Report has more files to download, check on how to handle that!"
                    )
            else:
                log.info(
                    f"status is {status}. Waiting 5 minutes before checking again starting at {datetime.now()}"
                )
                time.sleep(60 * 5)

        return report_file_url

    def _get_report_data(self, report_file_url: str, context: dict = None):
        """
        Get the report data using the report file URL.
        The report data is in csv format.
        """
        url = report_file_url
        filename = f"{self.table_name}_delta.csv"
        results = self.hook.get(endpoint=url, is_full_url=True, output_type="text")
        write_results = write_generator_object(
            filename=filename, data_generator=results
        )

        if write_results["rows"]:
            s3 = S3Interface()
            sql_copy = prep_copy_file(
                s3,
                [write_results["file_path"]],
                self.table_name,
                do_truncate=False,
                wipe_local_files=True,
            )
            context["ti"].xcom_push(key="sql_copy", value=sql_copy)
            context["ti"].xcom_push(key="csv_headers", value=write_results["headers"])

        else:
            raise AirflowException("No data in report, skipping downstream tasks")

        return

import csv
import os
import logging
import urllib.parse
import time
from typing import Dict
from airflow.exceptions import AirflowException
from airflow.models import SkipMixin
from airflow.models.baseoperator import BaseOperator
from datetime import datetime, timezone
from deel_custom_packages.utils.snowflake_utils import get_last_updated_at, get_table_column_names
from deel_custom_packages.utils.aws_utils import S3Interface, Secrets, prep_copy_file
from deel_custom_packages.utils.airflow_utils import make_request, write_dict_csv, write_csv_object
from io import StringIO


log = logging.getLogger("airflow.task")


class StripeOperator(BaseOperator):

    tables = {}
    base_url = (
        "https://api.stripe.com/v1/{endpoint}?limit=100{created_dict}{starting_after}"
    )

    def execute(self, context: dict):
        self.missing_cols: Dict[str, set] = {}
        self._fetch_records(endpoint="disputes")
        self._fetch_records(endpoint="charges")

        if not self.tables:
            logging.info("There is no new data to process")
            return "use schema raw.api;"

        s3 = S3Interface()
        csv_files = [
            write_dict_csv(f"{name}.csv", data) for name, data in self.tables.items()
        ]

        copy_sql = prep_copy_file(s3, csv_files, "stripe", do_truncate=False)

        return copy_sql if copy_sql else "use schema raw.api;"

    def _fetch_records(self, endpoint):
        token = Secrets.get_secret("STRIPE_API_TOKEN")
        headers = {"Authorization": f"Bearer {token}"}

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
        created_dict = f"&created[gt]={last_created_at}" if last_created_at else ""
        starting_after = ""
        endpoint_url = self.base_url.format(
            created_dict=created_dict, starting_after=starting_after, endpoint=endpoint
        )
        logging.info("endpoint url -> " + endpoint_url)
        self.existing_columns = get_table_column_names(
            os.getenv("SNOWFLAKE_RAW_DB"), "api", table_name
        )
        has_more = True
        while has_more:
            logging.info(f"Calling URL {endpoint_url}")
            r = make_request(endpoint_url, headers=headers).json()
            has_more = r.get("has_more")
            result = r.get("data")
            if len(result) < 1:
                break
            last_record_id = result[-1].get("id")
            starting_after = "&starting_after={last_record_id}".format(
                last_record_id=last_record_id
            )
            endpoint_url = self.base_url.format(
                created_dict=created_dict,
                starting_after=starting_after,
                endpoint=endpoint,
            )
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

    def __init__(self, report_name: str, start_date: str, end_date: str, columns: list = None, *args, **kwargs):
        self.report_name = report_name
        self.start_date = start_date
        self.end_date = end_date
        self.table_name = self.report_name.replace(".", "_")
        self.columns = columns
        self.base_url = "https://api.stripe.com/v1/reporting/report_runs"
        self.api_key = Secrets.get_secret("STRIPE_API_KEY")
        self.headers = {
            "Authorization": "Bearer {}".format(self.api_key),
            "Content-Type": "application/x-www-form-urlencoded",
        }
        super().__init__(*args, **kwargs)

    def execute(self, context: dict):
        log.info(f"Creating report {self.report_name} for dates from {self.start_date} to {self.end_date}")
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
        query_string = urllib.parse.urlencode(params, safe="[]")
        if self.columns:
            for col in self.columns:
                query_string += f"&parameters[columns][]={col}"

        url = f"{self.base_url}?{query_string}"
        log.info(f"Creating report {url}")
        try:
            r = make_request(url=url, headers=self.headers, request_type="POST")
            r.raise_for_status()
            report_id = r.json()["id"]
        except Exception as e:
            error_message = f"Error in creating the report: {e}"
            if 'r' in locals() and hasattr(r, 'json'):
                error_message += f", Response: {r.json()}"
            raise AirflowException(error_message)

        return report_id

    def _get_report_status(self, report_id: str) -> str:
        """
        Get the report status using the report ID.
        We wait for 5 minutes before checking the status again.
        """
        url = self.base_url + "/" + report_id
        status = "pending"
        report_file_url = None
        while status == "pending":
            try:
                r = make_request(url=url, headers=self.headers)
                r.raise_for_status()
                status = r.json()["status"]
            except Exception as e:
                raise AirflowException(f"Error in creating the report: {r.json()}, {e}")

            if status == "succeeded":
                report_file_url = r.json()["result"]["url"]
                has_more = r.json()["result"]["links"]["has_more"]
                if has_more:
                    raise AirflowException("Report has more files to download, check on how to handle that!")
                break
            log.info(f"Report status is {status}. Waiting 5 minutes before checking again starting at {datetime.now()}")
            time.sleep(60*5)

        return report_file_url

    def _get_report_data(self, report_file_url: str, context: dict = None):
        """
        Get the report data using the report file URL.
        The report data is in csv format.
        """
        url = report_file_url
        try:
            r = make_request(url=url, headers=self.headers)
            r.raise_for_status()
            results = r.text
        except Exception as e:
            raise AirflowException(f"Error in creating the report: {r.json()}, {e}")

        csv_reader = csv.reader(StringIO(results))
        try:
            csv_headers = next(csv_reader)
            has_data = bool(next(csv_reader, None))
        except StopIteration:
            csv_headers = None
            has_data = False

        if has_data:
            csv_files = [
                write_csv_object(
                    filename=f"{self.table_name}_delta.csv",
                    csv_data=results
                )
            ]
            log.info(csv_files)
            s3 = S3Interface()
            sql_copy = prep_copy_file(s3, csv_files, self.table_name, do_truncate=False)
            context["ti"].xcom_push(key="sql_copy", value=sql_copy)
            context["ti"].xcom_push(key="csv_headers", value=csv_headers)

        else:
            log.info("No data in report, skipping downstream tasks")
            downstream_tasks = context["task"].get_flat_relatives(upstream=False)
            self.skip(context["dag_run"], context["ti"].execution_date, downstream_tasks)

        return

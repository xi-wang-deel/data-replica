from datetime import datetime, timedelta
from airflow import AirflowException
from airflow.exceptions import AirflowSkipException
from airflow.models.baseoperator import BaseOperator
from deel_custom_packages.hooks.airwallex import AirwallexHook
from deel_custom_packages.utils.airflow_utils import write_dict_csv, log
from deel_custom_packages.utils.aws_utils import S3Interface, prep_copy_file
from typing import List, Tuple


class AirwallexOperator(BaseOperator):
    """
    Gets data from Airwallex endpoint
    """
    def __init__(self, dataset: str, start_date: str, end_date: str, *args, **kwargs):
        self.table_name = dataset
        self.start_date = start_date
        self.end_date = end_date
        super().__init__(*args, **kwargs)

    def execute(self, context: dict):
        self.hook = AirwallexHook(**context)
        if self.table_name == "airwallex_balances_history":
            copy_query = self._get_data(
                endpoint="api/v1/balances/history",
                context=context,
            )
        else:
            raise AirflowException(f"Dataset {self.table_name} is not supported")

        return copy_query

    def _get_token(self):
        """
        Get the token from the API
        """
        results = self.hook.post(endpoint="api/v1/authentication/login", data={})
        return results["token"]

    def _get_data(self, endpoint: str, context: dict):
        """
        Get the data from the API and store it as a CSV in S3
        """

        merged_data = []
        self.hook.headers["Authorization"] = f"Bearer {self._get_token()}"
        for from_post_at, to_post_at in self._get_weekly_date_ranges(self.start_date, self.end_date):
            params = {
                "page_size": 2000,
                "from_post_at": from_post_at,
                "to_post_at": to_post_at,
                "page": None,
            }
            has_more = True
            while has_more:
                results = self.hook.get(endpoint=endpoint, actual_data_keypath="items", params=params)
                if results:
                    log.info(f"Retrieved {len(results)} records")
                    merged_data += results["items"]
                    if results["has_more"]:
                        params["page"] = results["page_after"]
                    else:
                        has_more = False

                else:
                    has_more = False

        if not merged_data:
            raise AirflowSkipException("No data to process, skipping downstream tasks")

        csv_headers = list({key for dat in merged_data for key in dat.keys()})
        csv_files = [
            write_dict_csv(
                f"{self.table_name}_delta.csv",
                {"headers": csv_headers, "rows": merged_data}
                )
            ]
        log.info(csv_files)
        s3 = S3Interface()
        # Upload files to S3 and remove them from local storage
        sql_copy = prep_copy_file(s3, csv_files, self.table_name, do_truncate=False, wipe_local_files=True)
        context["ti"].xcom_push(key="sql_copy", value=sql_copy)
        context["ti"].xcom_push(key="csv_headers", value=csv_headers)
        return sql_copy

    def _get_weekly_date_ranges(self, start_date: str, end_date: str) -> List[Tuple[str, str]]:
        """
        The API can only get data for 7 days at a time, so we need to break up the date range into 7 day chunks
        The last day is exclusive, so the last day of the first chunk is the first day of the second chunk
        """
        start = datetime.strptime(start_date, '%Y-%m-%d')
        end = datetime.strptime(end_date, '%Y-%m-%d')

        if start > end:
            raise ValueError("Start date must be before or equal to end date")

        ranges = []
        current_start = start

        while current_start < end:
            current_end = current_start + timedelta(days=7)
            if current_end > end:
                current_end = end
            ranges.append((
                current_start.strftime('%Y-%m-%d'),
                current_end.strftime('%Y-%m-%d')
            ))

            if current_end >= end:
                break
            current_start = current_end
        return ranges

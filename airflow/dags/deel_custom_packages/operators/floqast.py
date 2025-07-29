from datetime import datetime, date
from dateutil.relativedelta import relativedelta
from airflow import AirflowException
from airflow.exceptions import AirflowSkipException
from airflow.models.baseoperator import BaseOperator
from deel_custom_packages.hooks.floqast import FloqastHook
from deel_custom_packages.utils.airflow_utils import write_dict_csv, log
from deel_custom_packages.utils.aws_utils import S3Interface, prep_copy_file
import urllib.parse


class FloqastOperator(BaseOperator):
    """
    Gets data from Floqast endpoint
    """
    def __init__(self, dataset: str, *args, **kwargs):
        self.table_name = dataset
        super().__init__(*args, **kwargs)

    def execute(self, context: dict):
        self.hook = FloqastHook(**context)
        if self.table_name == "floqast_reconciliations":
            copy_query = self._get_data(
                endpoint="api/v1/reconciliations",
                context=context,
            )
        elif self.table_name == "floqast_checklists":
            copy_query = self._get_data(
                endpoint="api/v1/checklists",
                context=context,
            )
        else:
            raise AirflowException(f"Dataset {self.table_name} is not supported")

        return copy_query

    def _get_data(self, endpoint: str, context: dict):
        """
        Get the data from the API and store it as a CSV in S3
        """

        merged_data = []
        for month, year in self._generate_month_year_combinations():
            has_more = True
            while has_more:
                params = {
                    "filter[month]": month,
                    "filter[year]": year,
                }
                query_params = urllib.parse.urlencode(params, safe="[]")
                full_endpoint = f"{endpoint}?{query_params}"
                results = self.hook.get(endpoint=full_endpoint, data_keypath="data")
                if results:
                    log.info(f"Retrieved {len(results)} records")
                    merged_data += results
                    if "links" in results:
                        raise AirflowException("API has links in response, not supported")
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

    def _generate_month_year_combinations(self, start_date: str = "2024-01-01") -> list[tuple[int, int]]:
        """
        Generate all month-year combinations from start_date to current date
        Defaults to 2024-01-01, the date we started using Floqast
        Args:
            start_date (str): Start date in YYYY-MM-DD format (default: "2024-01-01")

        Returns:
            list: List of tuples containing (month, year) combinations
        """
        start = datetime.strptime(start_date, "%Y-%m-%d").date()
        current_date = date.today()
        current_month_year = date(start.year, start.month, 1)

        combinations = []
        while current_month_year <= current_date:
            month = current_month_year.strftime('%B').lower()
            year = current_month_year.year
            combinations.append((month, year))
            current_month_year += relativedelta(months=1)

        return combinations

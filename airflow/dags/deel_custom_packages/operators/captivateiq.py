import os
from airflow import AirflowException
from airflow.models import SkipMixin
from airflow.models.baseoperator import BaseOperator
from datetime import datetime
from deel_custom_packages.utils.airflow_utils import make_request, write_dict_csv, log
from deel_custom_packages.utils.aws_utils import S3Interface, Secrets, prep_copy_file
from deel_custom_packages.utils.api_utils import log_api_metadata


class CaptivateiqOperator(BaseOperator, SkipMixin):
    """
    Gets data from CaptivateIQ endpoint
    """
    def __init__(self, dataset: str, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
        self.schema = "api"
        self.table_name = dataset
        self.api_key = f"Token {Secrets.get_secret('CAPTIVATEIQ_AUTH_TOKEN')}"
        self.base_url = "https://api.captivateiq.com/ciq/v1/"

    def execute(self, context):
        if self.table_name == "captivateiq_employees":
            copy_query = self._get_data(
                exact_url="attribute-worksheets/a1af7227-07e6-4a03-9a91-68eb3cabac7c/records/",
                context=context,
            )
        if self.table_name == "captivateiq_assumptions":
            copy_query = self._get_data(
                exact_url="employee-assumptions/",
                context=context,
            )

        return copy_query

    def _get_data(self, exact_url: str, context: dict):
        """
        Get the data from the API and store it as a CSV in S3
        """
        url = self.base_url + exact_url
        headers = {
            "accept": "application/json",
            "Authorization": self.api_key,
        }
        params = {
            "limit": 1000,
            "offset": 0,
        }

        has_more = True
        merged_data = []
        while has_more:
            log.info(f"getting data from url: {url} with params {params}")
            request_started_at = datetime.now()
            response = make_request(url=url, headers=headers, params=params)
            request_ended_at = datetime.now()
            log_api_metadata(
                dag_id=context['dag'].dag_id,
                task_id=context['task_instance'].task_id,
                request_method="GET",
                operator=self.__class__.__name__,
                url=url,
                rows_retrieved=len(response.json()["data"]) if response.status_code == 200 else 0,
                request_started_at=request_started_at,
                request_ended_at=request_ended_at,
                status_code=response.status_code,
                error_message=response.text if response.status_code != 200 else None,
                parameters=params,
            )
            if response.status_code != 200:
                log.error(f"ERROR IN THE API! STATUS CODE: {response.status_code}")
                log.error(f"RESPONSE: {response.text}")
                raise AirflowException(f"Error in Jira the API: {response.text}")

            results = response.json()
            if results["data"]:
                merged_data += results["data"]
                params["offset"] += 1000
            else:
                has_more = False

        if not merged_data:
            downstream_tasks = context["task"].get_flat_relatives(upstream=False)
            log.info(
                f"NO NEW DATA TO BE INSERTED! SKIPPING NEXT STEPS... {downstream_tasks}"
            )
            if downstream_tasks:
                self.skip(
                    context["dag_run"], context["ti"].execution_date, downstream_tasks
                )
            return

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

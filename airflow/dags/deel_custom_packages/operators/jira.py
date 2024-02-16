import os
from airflow import AirflowException
from airflow.models import SkipMixin
from airflow.models.baseoperator import BaseOperator
from datetime import datetime, timedelta
from deel_custom_packages.utils.airflow_utils import make_request, write_dict_csv
from deel_custom_packages.utils.aws_utils import S3Interface, aws_secret, prep_copy_file

import logging


class JiraApiOperator(BaseOperator, SkipMixin):
    def __init__(self, dataset: str, backfill: bool, **kwargs):
        super().__init__(**kwargs)
        self.db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
        self.base_url = "https://letsdeel.atlassian.net/rest/api/3/"
        self.schema = "api"
        self.table_name = dataset
        self.backfill = backfill
        self.email = aws_secret("JIRA_AUTH_EMAIL")
        self.token = aws_secret("JIRA_AUTH_TOKEN")

    def execute(self, context):
        if self.table_name == "jira_audit_logs":
            copy_query = self._get_data(exact_url="auditing/record", backfill=self.backfill, context=context)
            return copy_query

    def _get_data(self, exact_url: str, backfill: bool, context: dict):
        """
        Get the data from the API and store it as a CSV in S3
        """
        last_ds = datetime.strptime(context['ds'], "%Y-%m-%d").date()
        current_ds = last_ds + timedelta(days=1)
        from_ds = last_ds
        to_ds = current_ds

        if backfill:
            logging.info("Backfilling data, running monthly batches")
            last_month_start_ds = last_ds.replace(day=1)
            current_month_start_ds = (last_month_start_ds + timedelta(days=32)).replace(day=1)
            from_ds = last_month_start_ds
            to_ds = current_month_start_ds

        logging.info(f"Getting data from {from_ds} to {to_ds}")
        url = self.base_url + exact_url
        params = {
            "from": from_ds,
            "to": to_ds,
            "offset": 0,
        }
        headers = {
            "Accept": "application/json"
        }
        auth = (self.email, self.token)

        has_more = True
        merged_audit_logs = []
        while has_more:
            logging.info(f"getting data from url: {url} with params: {params}")
            response = make_request(url=url, headers=headers, auth=auth, params=params)
            if response.status_code != 200:
                logging.error(f"ERROR IN THE API! STATUS CODE: {response.status_code}")
                logging.error(f"RESPONSE: {response.text}")
                raise AirflowException(f"Error in SpeedCurve the API: {response.text}")

            results = response.json()

            if results["records"]:
                merged_audit_logs += results["records"]
                params["offset"] += 1000
            else:
                has_more = False

        if not merged_audit_logs:
            downstream_tasks = context["task"].get_flat_relatives(upstream=False)
            logging.info(
                f"NO NEW DATA TO BE INSERTED! SKIPPING NEXT STEPS... {downstream_tasks}"
            )
            if downstream_tasks:
                self.skip(
                    context["dag_run"], context["ti"].execution_date, downstream_tasks
                )
            return

        merged_audit_logs = list(map(lambda d: {**d, 'created': d['created'][:-5] + 'Z'}, merged_audit_logs))
        csv_headers = list({key for dat in merged_audit_logs for key in dat.keys()})
        csv_files = [
            write_dict_csv(
                f"{self.table_name}_delta.csv",
                {"headers": csv_headers, "rows": merged_audit_logs}
                )
            ]
        logging.info(csv_files)
        s3 = S3Interface()
        sql_copy = prep_copy_file(s3, csv_files, self.table_name, do_truncate=False)
        return sql_copy

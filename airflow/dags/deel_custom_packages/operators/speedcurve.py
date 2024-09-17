import logging
import os
import json
from datetime import datetime
from airflow import AirflowException
from airflow.models import Variable, SkipMixin
from airflow.models.baseoperator import BaseOperator
from deel_custom_packages.utils.snowflake_utils import get_table_column_names, get_last_updated_at, add_column
from deel_custom_packages.utils.aws_utils import S3Interface, Secrets, prep_copy_file
from deel_custom_packages.utils.airflow_utils import make_request, write_dict_csv


class SpeedCurveApiOperator(BaseOperator, SkipMixin):
    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.base_url = "https://api.speedcurve.com/v1/urls/{url_id}?days={days}"
        self.db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
        self.schema = "api"
        self.table_name = "speedcurve"
        self.existing_columns = []
        self.missing_columns = []
        self.URL_IDS = Variable.get("speedcurve_urls").split(",")
        self.API_TOKEN = Secrets.get_secret("SPEEDCURVE_AUTH_HEADER")

    def _get_data(self):
        last_date = get_last_updated_at(self.db, self.schema, self.table_name, "day")
        if last_date is None:
            days = 365
        else:
            days = (
                datetime.utcnow().date()
                - datetime.strptime(last_date, "%Y-%m-%d").date()
            ).days
        logging.info(f"Last date: {last_date}, Going back {days} days")
        for url_id in self.URL_IDS:
            logging.info(f"Getting data from API for url_id: {url_id}")
            url = self.base_url.format(url_id=url_id, days=days)
            headers = {
                "accept": "application/json",
                "authorization": f"{self.API_TOKEN}",
            }
            response = make_request(url, headers)
            if response.status_code != 200:
                logging.error(f"ERROR IN THE API! STATUS CODE: {response.status_code}")
                logging.error(f"RESPONSE: {response.text}")
                raise AirflowException(f"Error in SpeedCurve the API: {response.text}")
            logging.info(url)
        return response.json()

    def _stage_data(self, data):
        """Stores data in S3 and returns COPY INTO SQL statements"""
        csv_files = [write_dict_csv("speedcurve_delta.csv", data)]
        logging.info(csv_files)
        s3 = S3Interface()
        return prep_copy_file(s3, csv_files, "speedcurve", do_truncate=False)

    def _transform(self, data: json):

        logging.info("Transforming data")
        today = datetime.utcnow().date().strftime("%Y-%m-%d")
        common_dict = {k: v for k, v in data.items() if k not in ("tests", "url")}
        final_data = [
            {**common_dict, **test} for test in data["tests"] if test["day"] < today
        ]
        # if there's no new data we want to the dag complete gracefully
        if not final_data:
            return {}

        csv_headers = list({key for dat in final_data for key in dat.keys()})

        self.existing_columns = get_table_column_names(
            self.db, self.schema, self.table_name
        )
        self.missing_columns = [
            col for col in csv_headers if col.upper() not in self.existing_columns
        ]

        if self.missing_columns:
            logging.warning(
                f"\n******** The following columns don't exist in "
                f"{self.db}.{self.schema}.{self.table_name}: ********\n"
                + "\n".join(self.missing_columns)
            )

            for column_name in self.missing_columns:
                add_column(self.db, self.schema, self.table_name, column_name)
        return {"headers": csv_headers, "rows": final_data}

    def execute(self, context: dict):
        raw_data = self._get_data()
        final_data = self._transform(raw_data)
        if not final_data:
            downstream_tasks = context["task"].get_flat_relatives(upstream=False)
            logging.info(
                f"NO NEW DATA TO BE INSERTED! SKIPPING NEXT STEPS... {downstream_tasks}"
            )
            if downstream_tasks:
                self.skip(
                    context["dag_run"], context["ti"].execution_date, downstream_tasks
                )
            return
        sql_copy_into = self._stage_data(final_data)
        logging.info(sql_copy_into)
        return sql_copy_into

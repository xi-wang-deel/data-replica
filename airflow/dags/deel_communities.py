import os
import re
import logging
import requests
from datetime import datetime
from airflow import AirflowException
from airflow.models import SkipMixin
from airflow.models.baseoperator import BaseOperator
from aws_utils import S3Interface, aws_secret, prep_copy_file
from airflow_utils import write_dict_csv
from snowflake_utils import get_table_column_names, add_column

"""
Gets deel communities analytics events.
api docs: https://developer.khoros.com/khoroscommunitydevdocs/reference/bulk-data-api-v2
Constraints:
- Only the last 2 years of data are available (Data starts 2023-01-16)
- Can only get 7 days at a time
- Response format can be changed by altering the "Accept" header (text/csv or application/json)
- fromDate and toDate uses this format YYYYmmddHHMM
Destination table: RAW.API.DEEL_COMMUNITIES_BULK_DATA
"""


class DeelCommunitiesOperator(BaseOperator, SkipMixin):
    template_fields = (
        "from_date",
        "to_date",
    )

    def __init__(self, from_date, to_date, **kwargs):
        super().__init__(**kwargs)
        self.url = "https://api.lithium.com/lsi-data/v1/data/export/community/deel.prod"
        self.db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
        self.schema = "API"
        self.table_name = "DEEL_COMMUNITIES_BULK_DATA"
        self.access_token = aws_secret("DEEL_COMMUNITIES_TOKEN")
        self.client_id = aws_secret("DEEL_COMMUNITIES_CLIENT_ID")
        self.from_date = from_date
        self.to_date = to_date
        self.existing_columns = get_table_column_names(
            self.db, self.schema, self.table_name
        )
        self.missing_columns = []

    def execute(self, context: dict):
        data = self.get_data()
        final_data = self.transform(data)
        logging.log(context)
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

    def get_data(self):
        """
        Fetches data from the API
        returns: csv iterator
        """
        logging.info(f"Making request for dates: {self.from_date} to {self.to_date}")
        logging.info("############################################################")
        request_from_date, request_to_date = self.parse_dates()
        headers = {"client-id": self.client_id, "Accept": "application/json"}
        params = {"fromDate": request_from_date, "toDate": request_to_date}
        response = requests.get(
            url=self.url, headers=headers, params=params, auth=(self.access_token, "")
        )
        if response.status_code != 200:
            log_msg = "\n\t\tHTTP STATUS CODE {}: {}\n\t\terror msg: {}\n\t\trequest url: {}".format(
                response.status_code, response.reason, response.text, response.url
            )
            raise AirflowException(log_msg)
        return response.json()

    def parse_dates(self):
        """
        The API accepts only dates in the below formats:
        YYYYMMDDhhmm ||  YYYYMMDD
        """
        #  check if dates came from the  config dict i.e. it's a string.
        if isinstance(self.from_date, str) and isinstance(self.to_date, str):
            return re.sub(r"\D", "", self.from_date), re.sub(r"\D", "", self.to_date)

        elif isinstance(self.from_date, datetime) and isinstance(
            self.to_date, datetime
        ):
            return self.from_date.strftime("%Y%m%d%H%M"), self.to_date.strftime(
                "%Y%m%d%H%M"
            )
        else:
            AirflowException(
                "ERROR: Could not parse date. Make sure the date supplied "
                "is in the format 'YYYY-MM-DD hh:mm'"
            )

    def transform(self, data):
        if not data["records"]:
            return {}
        headers = [col.replace(".", "_") for col in data["records"][0]]
        final_data = {
            "headers": headers,
            "rows": data["records"],
        }
        self.check_columns(csv_headers=headers)
        return final_data

    def _stage_data(self, data):
        """Stores data in S3 and returns COPY INTO SQL statements"""
        csv_files = [write_dict_csv("DEEL_COMMUNITIES_BULK_DATA_DELTA.csv", data)]
        logging.info(csv_files)
        s3 = S3Interface()
        return prep_copy_file(s3, csv_files, "deel_communities", do_truncate=False)

    def check_columns(self, csv_headers):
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

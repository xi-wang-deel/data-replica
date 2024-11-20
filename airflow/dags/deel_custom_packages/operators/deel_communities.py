import os
import logging
import requests
from datetime import datetime
from airflow import AirflowException
from airflow.models.baseoperator import BaseOperator
from deel_custom_packages.utils.aws_utils import S3Interface, Secrets, prep_copy_file
from deel_custom_packages.utils.snowflake_utils import get_table_column_names, add_column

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

#  TODO: Add a Method that will do the backfill batching in chunks of 7 days max.


class DeelCommunitiesOperator(BaseOperator):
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
        self.access_token = Secrets.get_secret("DEEL_COMMUNITIES_TOKEN")
        self.client_id = Secrets.get_secret("DEEL_COMMUNITIES_CLIENT_ID")
        self.from_date = from_date
        self.to_date = to_date
        self.existing_columns = []
        self.missing_columns = []
        self.csv_path = "/tmp/DEEL_COMMUNITIES_BULK_DATA_DELTA.csv"
        logging.info(kwargs)

    def execute(self, context: dict):
        csv_headers = self.get_data()
        self.check_columns(csv_headers=csv_headers)
        sql_copy_into = self._stage_data()
        logging.info(sql_copy_into)
        #  TODO: remove before prod!!
        sql_copy_into = sql_copy_into.replace("@dev_s3_stage", "@s3_stage")
        return sql_copy_into

    def get_data(self):
        """
        Fetches data from the API, and stores it in a file
        returns: csv headers
        """
        logging.info(f"Getting data for dates: {self.from_date} to {self.to_date}")
        logging.info("############################################################")
        request_from_date, request_to_date = self.parse_dates()
        headers = {"client-id": self.client_id, "Accept": "text/csv"}
        params = {"fromDate": request_from_date, "toDate": request_to_date}
        #  streaming data to avoid memory issues
        with requests.get(
            url=self.url,
            headers=headers,
            params=params,
            auth=(self.access_token, ""),
            stream=True,
        ) as response:
            if response.status_code != 200:
                log_msg = "\n\t\tHTTP STATUS CODE {}: {}\n\t\terror msg: {}\n\t\trequest url: {}".format(
                    response.status_code, response.reason, response.text, response.url
                )
                raise AirflowException(log_msg)
            #  capturing the response as an iterator, that only gets consumed when writing to .csv
            response_generator = response.iter_lines(decode_unicode=True)
            csv_headers = next(response_generator).replace(".", "_")
            logging.info(f"Writing CSV file to: {self.csv_path}")
            with open(self.csv_path, "w") as f:
                f.write(csv_headers + "\n")
                for line in response_generator:
                    f.write(line + "\n")
        print(csv_headers)
        return csv_headers.split(",")

    def parse_dates(self):
        """
        The API accepts only dates in the below formats:
        YYYYMMDDhhmm ||  YYYYMMDD
        """
        try:
            return datetime.fromisoformat(self.from_date).strftime(
                "%Y%m%d%H%M"
            ), datetime.fromisoformat(self.to_date).strftime("%Y%m%d%H%M")
        except ValueError:
            raise ValueError(
                f"Bad date format: {self.from_date} and/or {self.to_date} are not correctly formatted"
            )

    def _stage_data(self):
        """Stores data in S3 and returns COPY INTO SQL statements"""
        csv_files = [self.csv_path]
        logging.info(f"Staging file: {csv_files}")
        s3 = S3Interface()
        # Upload files to S3 and remove them from local storage
        return prep_copy_file(s3, csv_files, "deel_communities", do_truncate=False, wipe_local_files=True)

    def check_columns(self, csv_headers):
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
                logging.info(f"Adding column: {column_name}")
                add_column(self.db, self.schema, self.table_name, column_name)

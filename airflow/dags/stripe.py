import os
import logging
from typing import Dict
from airflow.models.baseoperator import BaseOperator

from snowflake_utils import get_last_updated_at, get_table_column_names
from aws_utils import S3Interface, aws_secret, prep_copy_file
from airflow_utils import make_request, write_dict_csv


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
        token = aws_secret("STRIPE_API_TOKEN")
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
        while True:
            logging.info(f"Calling URL {endpoint_url}")
            r = make_request(endpoint_url, headers=headers).json()
            if not r.get("count") or int(r.get("count")) == 0:
                logging.info("No new records found for " + endpoint_url)
                break
            count = int(r.get("count"))
            result = r.get("data")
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
            if count < 100:
                break

        return

    def _holder(self, table_name: str, data: dict):
        if not data:
            return
        self.tables.setdefault(table_name, {"headers": set(), "rows": []})[
            "headers"
        ].update(data.keys())
        self.tables[table_name]["rows"].append(data)
        return

import csv
import os
import json
from io import StringIO
from datetime import datetime, timedelta
from dateutil.parser import parse
import logging
from deel_custom_packages.utils.looker_utils import DeelLooker
from deel_custom_packages.utils.aws_utils import prep_copy_file, S3Interface
from deel_custom_packages.utils.snowflake_utils import (
    get_table_column_names,
    add_column,
    execute_query,
)

log = logging.getLogger(__name__)


def get_max_field_size_limit():
    """Finds the max possible size for the CSV field."""
    import sys

    field_size_limit = sys.maxsize
    while True:
        try:
            old_limit = csv.field_size_limit(field_size_limit)
            log.info(f"Old limit: {old_limit}")
            log.info(f"max field size limit: {field_size_limit}")
            return field_size_limit
        except OverflowError:
            field_size_limit = int(field_size_limit / 10)


csv.field_size_limit(get_max_field_size_limit())
# TODO: Implement Backfill process!


class LookerRunInlineQuery(DeelLooker):
    """
    A specialized class for running Looker API inline queries and handling the transformation
    and loading of the obtained data. It extends the DeelLooker class to inherit common
    functionality for interacting with the Looker API.
    """

    def __init__(self, func, func_kwargs, file_name):
        super().__init__(func, func_kwargs)
        self.file_name = file_name

    def transform(self):
        """
        Transforms the raw data obtained from the Looker API response.
        This method processes the data, cleans the header, and returns the transformed data.
        Note: This implementation assumes CSV format; modification may be needed for JSON.
        """
        data = self.make_request()

        # Data is split into lines for processing
        csv_reader = csv.reader(StringIO(data))

        # Clean the header: replace characters and convert to lowercase with underscores
        headers = [
            header.replace("-", "_")
            .lstrip()
            .replace("(", "")
            .replace(")", "")
            .replace(" ", "_")
            .lower()
            for header in next(csv_reader)
        ]
        return headers, csv_reader

    def _write_csv(self, file_name, headers, data):
        path = f"/tmp/{file_name}.csv"
        with open(path, "w") as f:
            writer = csv.writer(f, escapechar="\\")

            writer.writerow(headers)
            writer.writerows(data)
        return path

    def load(self):
        """
        Stores transformed data in S3.
        Saves the transformed data to a CSV file and then copies it to an S3 bucket.
        Returns the prepared query for the S3 copy operation.
        """
        headers, data = self.transform()

        # Write the transformed data to the CSV file
        path = self._write_csv(self.file_name, headers, data)

        # Prepare the S3 copy query
        qry = prep_copy_file(
            S3Interface(),
            [path],
            "looker_history",
            destination_table="looker_history_delta",
        )
        return {"query": qry, "headers": headers}

    def backfill(self, start_date, end_date, batch_size=7):
        """
        backfills data up to 90 days in batches of 7 days.
        the backfill will write the files a backfill folder in the staging folder.
        This is done in order to no interfere with the normal process.
        We need to review the S3 interface lib to make things a bit more flexible.
        """
        raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
        table_name = self.file_name + "_delta"
        copy_sql = (
            f"use schema {raw_db}.api; truncate table {raw_db}.api.{table_name}; "
        )
        start_date = parse(start_date)
        end_date = parse(end_date)
        min_start_date = datetime.utcnow() - timedelta(days=90)
        qry = self.func_kwargs["body"]
        s3 = S3Interface()
        if min_start_date > start_date:
            start_date = min_start_date
            log.info(f"START DATE > 90 days AGO, NEW START DATE: {start_date}")
        while end_date > start_date:
            curr_end_date = start_date + timedelta(days=batch_size)
            if curr_end_date > end_date:
                curr_end_date = end_date
            qry["filters"][
                "history.created_date"
            ] = f"{start_date.strftime('%Y-%m-%d')} to {curr_end_date.strftime('%Y-%m-%d')}"
            self.func_kwargs["body"] = qry
            log.info(f"Processing batch from {start_date} to {curr_end_date}")
            headers, data = self.transform()
            file_name = f"{self.file_name}_{start_date.strftime('%Y-%m-%d')}_{curr_end_date.strftime('%Y-%m-%d')}"
            path = self._write_csv(file_name, headers, data)

            # TODO: We really need a more flexible s3 lib to allow us to easily write backfill scripts.
            s3.write(
                file_path=path,
                key_folder=f"staging/{self.file_name}_backfill",
                s3_file_name=file_name + ".csv",
            )
            copy_sql += f"""

                copy into {raw_db}.api.{table_name}({",".join(headers)})
                from @s3_stage/{self.file_name}_backfill/{file_name}
                file_format = (format_name = csv_format skip_header = 1
                    FIELD_OPTIONALLY_ENCLOSED_BY = '"');
            """
            start_date = curr_end_date
        return {"query": copy_sql, "headers": headers}


def append_delta_rows(source_table, destination_table, join_key: list):
    """Appends all new rows into the base table"""
    delta_cols = get_table_column_names(*source_table.split("."))
    join_key_enriched = [f"delta.{col} = history.{col}" for col in join_key]
    join_condition = " AND ".join(join_key_enriched)
    sql = f"""
        insert into {destination_table}({','.join(delta_cols)}, inserted_at)
        select {",".join(list(map(lambda x: "delta."+x, delta_cols)))}, current_timestamp() as inserted_at
        from {source_table} as delta
            left join {destination_table} as history on {join_condition}
        where history.{join_key[0]} is null;
    """
    print(sql)
    execute_query(query=sql, role="LOADER", warehouse="LOADING")


def get_query_file():
    query_file_path = os.path.join(
        os.path.dirname(__file__), os.path.pardir, "queries/looker_history.json"
    )
    with open(query_file_path, "r") as f:
        qry = f.read()
    return json.loads(qry)


def prepare_query(query_filter):
    """sets the correct start date and end date"""
    qry = get_query_file()
    qry["filters"]["history.created_date"] = f"{query_filter}"
    return qry


def apply_schema_changes(tables_to_check: list[str], headers: list[str]) -> None:
    """Checks and applies schema changes"""
    for table in tables_to_check:
        print(table)
        table_cols = get_table_column_names(*table.split("."))
        new_cols = [col for col in headers if col.upper() not in table_cols]
        print(new_cols)
        if new_cols:
            log.info(f"Table {table} has new columns: {new_cols}")
            for col in new_cols:
                add_column(*table.split("."), col)
    return

import csv
import os
import json
from io import StringIO
from deel_custom_packages.utils.looker_utils import DeelLooker
from deel_custom_packages.utils.aws_utils import prep_copy_file, S3Interface
from deel_custom_packages.utils.snowflake_utils import snowflake_connection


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

    def load(self):
        """
        Stores transformed data in S3.
        Saves the transformed data to a CSV file and then copies it to an S3 bucket.
        Returns the prepared query for the S3 copy operation.
        """
        headers, data = self.transform()

        # Define the path to the temporary CSV file
        path = f"/tmp/{self.file_name}.csv"

        # Write the transformed data to the CSV file
        with open(path, "w") as f:
            writer = csv.writer(f)
            writer.writerow(headers)
            writer.writerows(data)

        # Prepare the S3 copy query
        qry = prep_copy_file(S3Interface(), [path], "looker_history")
        return qry


def append_delta_rows(source_table, destination_table, join_key: list):
    """Appends all new rows into the base table"""
    join_key_enriched = [f"delta.{col} = history.{col}" for col in join_key]
    join_condition = " AND ".join(join_key_enriched)
    sql = f"""
        insert into {destination_table}
        select delta.*, current_timestamp() as inserted_at
        from {source_table} as delta
            left join {destination_table} as history on {join_condition}
        where history.{join_key[0]} is null;
    """
    print(sql)
    with snowflake_connection() as conn:
        conn.cursor().execute(sql)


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

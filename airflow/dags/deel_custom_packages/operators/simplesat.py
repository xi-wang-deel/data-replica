from airflow.exceptions import AirflowSkipException
from airflow.models import SkipMixin, Variable
from airflow.models.baseoperator import BaseOperator
from datetime import datetime, timezone
from deel_custom_packages.hooks.simplesat import SimplesatHook
from deel_custom_packages.utils.airflow_utils import write_dict_csv
from deel_custom_packages.utils.aws_utils import S3Interface, prep_copy_file
from deel_custom_packages.utils.snowflake_utils import get_last_updated_at, get_table_column_names
import json
import logging
import os


class SimplesatApiOperator(BaseOperator, SkipMixin):
    def __init__(self, dataset: str = None, start_date: str = None, end_date: str = None, **kwargs):
        super().__init__(**kwargs)
        self.table_name = dataset
        self.start_date = start_date
        self.end_date = end_date

    def execute(self, context):
        self.hook = SimplesatHook(**context)
        if self.table_name == "simplesat_api_data":
            self.missing_cols = []
            data = self._get_data()
            csv_files = [write_dict_csv("SIMPLESAT_API_DATA.csv", data)]
            if self.missing_cols:
                logging.warning(
                    "******** Ignoring this list of new columns : ********\n{}".format(
                        "\n".join(self.missing_cols)
                    )
                )
            # Save and load into Snowflake
            s3 = S3Interface()
            sql_command = prep_copy_file(s3, csv_files, "simplesat", do_truncate=False)
            return sql_command
        elif self.table_name == "simplesat_responses":
            endpoint = "api/v1/responses/search"
            return self._get_data_v1(endpoint=endpoint, context=context)

    def flatten_data(self, y):
        out = {}

        def flatten(x, name=""):
            if type(x) is dict:
                for a in x:
                    flatten(x[a], name + a + "_")
            elif type(x) is list:
                i = 0
                for a in x:
                    flatten(a, name + str(i) + "_")
                    i += 1
            else:
                out[name[:-1]] = x

        flatten(y)
        return out

    def _get_data(self):

        if Variable.get("simplesat_api_refresh", "false").lower() == "true":
            logging.info("Getting the full dataset for simplesat")
            last_updated_at = datetime.strptime(
                "2000-01-01T00:00:00.000Z", "%Y-%m-%dT%H:%M:%S.%fZ"
            ).replace(tzinfo=timezone.utc)
        else:
            last_updated_at = get_last_updated_at(
                os.getenv("SNOWFLAKE_RAW_DB"),
                "api",
                "SIMPLESAT_API_DATA",
                date_col="modified",
            )
        last_updated_at = last_updated_at if last_updated_at else ""
        endpoint = "api/answers"
        params = {
            "page": 1,
            "page_size": 1000,
            "modified__gte": last_updated_at,
        }
        has_more = True
        data_list = []
        while has_more:
            results = self.hook.get(endpoint=endpoint, params=params, actual_data_keypath="answers")
            data_list += results["answers"]
            if results.get("next"):
                params["page"] += 1
            else:
                has_more = False

        if not data_list:
            raise AirflowSkipException("No data found for the given parameters, skipping downstream tasks")

        if data_list:
            final_rsl = []
            column_list = []
            for data in data_list:
                flat_data = self.flatten_data(data)
                final_rsl.append(flat_data)
                for k in flat_data.keys():
                    if k not in column_list:
                        column_list.append(k)
            logging.info("Normalizing Json ")

            self.existing_columns = get_table_column_names(
                os.getenv("SNOWFLAKE_RAW_DB"), "api", "SIMPLESAT_API_DATA"
            )
            if self.existing_columns:
                missing_cols = [
                    col
                    for col in column_list
                    if col.upper() not in self.existing_columns
                ]
                for data in final_rsl:
                    [data.pop(col) if col in data else data for col in missing_cols]
                [column_list.remove(col) for col in missing_cols]
                self.missing_cols = missing_cols

            return {"headers": column_list, "rows": final_rsl}

    def _get_data_v1(self, endpoint: str = None, context: dict = None):
        """
        This function gets data from simplesat v1 API.
        The design of the API is a bit unusual, we are making POST requests with the start_date and end_date as the
        json data. The pagination has both page number but no total number of pages. Instead, we get a link to the next
        page, which informs us to increment the page number if it exists.
        """
        # API requires a timestamp in this format
        from_ts = self.start_date + "T00:00:00Z"
        to_ts = self.end_date + "T00:00:00Z"

        payload = json.dumps({
            "start_date": from_ts,
            "end_date": to_ts
        })
        params = {"page": 1}

        has_more = True
        merged_data = []
        while has_more:
            results = self.hook.post(endpoint=endpoint, params=params, data=payload, actual_data_keypath="responses")
            merged_data += results["responses"]
            if results["next"]:
                params["page"] += 1
            else:
                logging.info("All pages successfully accessed and data appended.")
                has_more = False

        if not merged_data:
            raise AirflowSkipException("No data found for the given parameters, skipping downstream tasks")

        csv_headers = list({key for dat in merged_data for key in dat.keys()})
        csv_files = [
            write_dict_csv(
                f"{self.table_name}_delta.csv",
                {"headers": csv_headers, "rows": merged_data}
            )
        ]
        logging.info(csv_files)
        s3 = S3Interface()
        sql_copy = prep_copy_file(s3, csv_files, self.table_name, do_truncate=False)
        context["ti"].xcom_push(key="sql_copy", value=sql_copy)
        context["ti"].xcom_push(key="csv_headers", value=csv_headers)
        return

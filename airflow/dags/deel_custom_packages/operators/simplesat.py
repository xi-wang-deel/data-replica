from airflow import AirflowException
from airflow.models import SkipMixin, Variable
from airflow.models.baseoperator import BaseOperator
from datetime import datetime, timezone, timedelta
from deel_custom_packages.utils.airflow_utils import make_request, write_dict_csv
from deel_custom_packages.utils.aws_utils import S3Interface, aws_secret, prep_copy_file
from deel_custom_packages.utils.snowflake_utils import get_last_updated_at, get_table_column_names
import json
import logging
import os


class SimplesatApiOperator(BaseOperator, SkipMixin):
    def __init__(self, dataset: str = None, backfill: bool = False, **kwargs):
        super().__init__(**kwargs)
        self.SIMPLESAT_TOKEN = aws_secret("SIMPLESAT_TOKEN")
        self.base_url = "https://api.simplesat.io/api/"
        self.headers = {
            "X-Simplesat-Token": self.SIMPLESAT_TOKEN,
            'Content-Type': 'application/json'
        }
        self.table_name = dataset
        self.backfill = backfill

    def execute(self, context):
        if self.table_name == "simplesat_api_data":
            self.missing_cols = []
            data = self.get_data()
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
            url = self.base_url + "v1/responses/search"
            self.get_data_v1(url=url, backfill=self.backfill, context=context)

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

    def get_data(self):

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
        exact_url = self.base_url + "answers?page=1&page_size=1000&modified__gte={modified__gte}"
        results = make_request(
            exact_url.format(modified__gte=last_updated_at), headers=self.headers
        ).json()

        data_list = results.get("answers")
        cnt = 2
        while 1 == 1:
            logging.info("getting Page " + str(cnt))
            try:
                if results.get("next") == "null":
                    break
                results = make_request(results.get("next"), headers=self.headers).json()

                if "detail" in results:
                    break
                if not results.get("answers") and "detail" not in results:
                    continue
                data_list = data_list + results.get("answers")
                cnt += 1

            except:  # noqa: E722
                break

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

    def get_data_v1(self, url: str = None, backfill: bool = False, context: dict = None):
        """
        This function gets data from simplesat v1 API.
        The design of the API is a bit unusual, we are making POST requests with the start_date and end_date as the
        json data. The pagination has both page number but no total number of pages. Instead, we get a link to the next
        page, which informs us to increment the page number if it exists.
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

        def convert_date_to_ts(date_obj):
            custom_format = "%Y-%m-%dT%H:%M:%S%z"
            formatted_datetime = date_obj.strftime(custom_format)
            formatted_datetime = formatted_datetime.replace('T00:00:00', 'T00:00:00Z')

            return formatted_datetime

        payload = json.dumps({
            "start_date": convert_date_to_ts(from_ds),
            "end_date": convert_date_to_ts(to_ds)
        })
        params = {"page": 1}

        has_more = True
        merged_data = []
        while has_more:
            logging.info(f"Making a POST request to url: {url} with params: {params} and data: {payload}")
            response = make_request(url=url, headers=self.headers, params=params, request_type="POST", data=payload)
            if response.status_code != 200:
                logging.error(f"ERROR IN THE API! STATUS CODE: {response.status_code}")
                logging.error(f"RESPONSE: {response.text}")
                raise AirflowException(f"Error in Simplesat API: {response.text}")
            else:
                results = response.json()
                merged_data += results["responses"]

            if results["next"]:
                params["page"] += 1
            else:
                logging.info("All pages successfully accessed and data appended.")
                has_more = False

        if not merged_data:
            downstream_tasks = context["task"].get_flat_relatives(upstream=False)
            logging.info(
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
        logging.info(csv_files)
        s3 = S3Interface()
        sql_copy = prep_copy_file(s3, csv_files, self.table_name, do_truncate=False)
        print(sql_copy)
        return sql_copy

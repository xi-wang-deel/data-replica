from airflow.exceptions import AirflowException
from airflow.models.operator import BaseOperator
from deel_custom_packages.hooks.typeform import TypeformHook
from deel_custom_packages.utils.airflow_utils import write_dict_csv
from deel_custom_packages.utils.aws_utils import S3Interface, prep_copy_file
from deel_custom_packages.utils.snowflake_utils import get_table_column_names
from typing import Dict
import copy
import logging
import os


class TypeformOperator(BaseOperator):
    """
    Gets data from Typeform endpoints
    """

    def __init__(self, dataset: str, endpoints: list, start_date: str = None, end_date: str = None, *args, **kwargs):
        self.dataset = dataset.lower()
        self.endpoints = endpoints
        self.start_date = start_date
        self.end_date = end_date
        super().__init__(*args, **kwargs)

    def execute(self, context):
        self.hook = TypeformHook(**context)
        if self.dataset == "typeform_api_data":
            self.missing_cols: Dict[str, set] = {}
            data = self._fetch_records()

        elif self.dataset == "typeform_questions":
            data = self._get_form_questions()

        else:
            raise AirflowException(f"Dataset {self.dataset} is not supported")

        csv_files = [write_dict_csv(f"{self.dataset}.csv", data)]
        s3 = S3Interface()
        sql_copy = prep_copy_file(s3, csv_files, "typeform")
        csv_headers = data["headers"]

        context["ti"].xcom_push(key="sql_copy", value=sql_copy)
        context["ti"].xcom_push(key="csv_headers", value=csv_headers)

        return

    def _flatten_data(self, y):
        out = {}

        def flatten(x, name=""):
            if type(x) is dict:
                for a in x:
                    if a == "answers":
                        out["answers"] = x[a]
                        continue
                    flatten(x[a], name + a + "_")
            elif type(x) is list:
                i = 0
                for a in x:
                    if a == "answers":
                        out["answers"] = x[a]
                        continue
                    flatten(a, name + str(i) + "_")
                    i += 1
            else:
                out[name[:-1]] = x

        flatten(y)
        return out

    def _normalize_answers(self, rsl_list, column_list):
        final_list = []
        column_list |= {"type", "value", "field_type", "field_id", "field_ref"}
        missing_cols = [
            col for col in column_list if col.upper() not in self.existing_columns
        ]
        logging.info("Missing Columns")
        logging.info(missing_cols)
        [column_list.remove(col) for col in missing_cols]
        self.missing_cols = missing_cols
        for rsl in rsl_list:
            [rsl.pop(col) if col in rsl else rsl for col in missing_cols]
            for x in rsl["answers"]:
                temp_dict = copy.deepcopy(rsl)
                temp_dict["type"] = x["type"]
                temp_dict["value"] = x[x["type"]]
                temp_dict["field_type"] = x["field"]["type"]
                temp_dict["field_id"] = x["field"]["id"]
                temp_dict["field_ref"] = x["field"]["ref"]
                final_list.append(copy.deepcopy(temp_dict))
        return (final_list, column_list)

    def _fetch_records(self):
        final_rsl = []
        column_list = set()
        for endpoint in self.endpoints:
            endpoint = f"forms/{endpoint}/responses"
            params = {
                "page_size": 1000,
                "since": f"{self.start_date}T00:00:00Z",
                "until": f"{self.end_date}T00:00:00Z",
            }
            count = 0
            while count != 1:
                data = self.hook.get(endpoint=endpoint, params=params, actual_data_keypath="items")
                if not data.get("total_items") or int(data.get("total_items")) == 0:
                    break
                items = data.get("items")
                for item in items:
                    item["endpoint"] = endpoint
                final_rsl += items
                count = int(data.get("page_count"))
                next_token = items[-1].get("token")
                params["after"] = next_token

        complete_data = []
        for item in final_rsl:
            flat_data = self._flatten_data(item)

            complete_data.append(flat_data)
            for k in flat_data.keys():
                column_list.add(k)

        self.existing_columns = get_table_column_names(
            os.getenv("SNOWFLAKE_RAW_DB"), "api", "TYPEFORM_API_DATA"
        )

        logging.info("Normalizing Json ")
        logging.info(column_list)
        complete_data, column_list = self._normalize_answers(complete_data, column_list)

        return {"headers": column_list, "rows": complete_data}

    def _get_form_questions(self):
        merged_data = []
        for endpoint in self.endpoints:
            endpoint = f"forms/{endpoint}"
            data = self.hook.get(endpoint=endpoint, data_keypath="fields")
            merged_data += data

        csv_headers = list({key for dat in merged_data for key in dat.keys()})

        return {"headers": csv_headers, "rows": merged_data}

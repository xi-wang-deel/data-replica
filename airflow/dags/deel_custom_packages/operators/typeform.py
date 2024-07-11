import os
import logging
import copy
from typing import Dict
from airflow.models import Variable
from airflow.models.baseoperator import BaseOperator

from deel_custom_packages.utils.snowflake_utils import (
    get_last_updated_at,
    get_table_column_names,
)
from deel_custom_packages.utils.aws_utils import S3Interface, aws_secret, prep_copy_file
from deel_custom_packages.utils.airflow_utils import make_request, write_dict_csv


class TypeformOpperator(BaseOperator):
    base_url = "https://api.typeform.com/forms/{form_id}/responses?page_size=1000&since={since_date}"

    def execute(self, context: dict):
        self.missing_cols: Dict[str, set] = {}
        data = self._fetch_records()

        csv_files = [write_dict_csv("TYPEFORM_API_DATA.csv", data)]

        logging.info(csv_files)
        s3 = S3Interface()

        [
            logging.warning(
                "******** Ignoring this list of new columns from table raw_api_data: ********\n{}".format(
                    "\n".join(missing)
                )
            )
            for missing in self.missing_cols
        ]

        Variable.set(
            "typeform_api_refresh",
            "false",
            'Set to "true" to fully refresh the typeform api dataset',
        )
        return prep_copy_file(s3, csv_files, "typeform")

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
        token = aws_secret("TYPEFORM_API_TOKEN")
        headers = {"Authorization": f"Bearer {token}"}

        table_name = "typeform_api_data"
        self.existing_columns = get_table_column_names(
            os.getenv("SNOWFLAKE_RAW_DB"), "api", table_name
        )

        if Variable.get("typeform_api_refresh", "false").lower() == "true":
            logging.info("Getting the full dataset for endpoint")
            last_updated_at = ""
        else:
            last_updated_at = get_last_updated_at(
                os.getenv("SNOWFLAKE_TRANSFORMATION_DB"),
                "dbt_api_typeform",
                table_name,
                default="2022-01-01T12:48:26Z",
            )
        last_updated_at = last_updated_at if last_updated_at else ""
        final_rsl = []
        column_list = set()
        for endpoint in [
            "mgUwvsKu",
            "dMKUxHlw",
            "fiTacGjM",
            "uCQtcNoh",
            "No8lb4eB",
            "qxOCY3x6",
            "dkXv5BrB",
            "mChFUBrz",
            "LVT4GbZt",
        ]:
            endpoint_url = self.base_url.format(
                form_id=endpoint, since_date=last_updated_at
            )
            logging.info("endpoint url -> " + endpoint_url)
            count = 0
            while count != 1:
                logging.info(f"Calling URL {endpoint_url}")
                r = make_request(endpoint_url, headers=headers).json()
                if not r.get("total_items") or int(r.get("total_items")) == 0:
                    logging.info("No new records found for " + endpoint)
                    break
                count = int(r.get("page_count"))
                result = r.get("items")
                for rsl in result:
                    rsl["endpoint"] = endpoint
                final_rsl = final_rsl + result
                next_token = result[-1].get("token")

                endpoint_url = (
                    self.base_url.format(form_id=endpoint, since_date=last_updated_at)
                    + "&after="
                    + next_token
                )

        complete_data = []
        for item in final_rsl:
            flat_data = self._flatten_data(item)

            complete_data.append(flat_data)
            for k in flat_data.keys():
                column_list.add(k)

        self.existing_columns = get_table_column_names(
            os.getenv("SNOWFLAKE_RAW_DB"), "api", "TYPEFORM_API_DATA"
        )

        complete_data, column_list = self._normalize_answers(complete_data, column_list)
        logging.info(complete_data)

        logging.info("Normalizing Json ")
        logging.info(column_list)

        return {"headers": column_list, "rows": complete_data}

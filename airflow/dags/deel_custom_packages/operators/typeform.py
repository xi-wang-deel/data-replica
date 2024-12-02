import os
import logging
import copy
from typing import Sequence, Dict
from airflow.models.baseoperator import BaseOperator

from deel_custom_packages.utils.snowflake_utils import (
    get_last_updated_at,
    get_table_column_names,
)
from deel_custom_packages.utils.aws_utils import S3Interface, Secrets, prep_copy_file
from deel_custom_packages.utils.airflow_utils import make_request, write_dict_csv


class TypeformOpperator(BaseOperator):
    base_url = "https://api.typeform.com/forms/{form_id}/responses?page_size=1000&since={since_date}"

    template_fields: Sequence[str] = ("date_from", "endpoints", "force_resync")

    def __init__(
        self,
        *,
        dataset: str = None,
        date_from: str = None,
        endpoints: list[str] = None,
        force_resync: bool = False,
        **kwargs,
    ):
        super().__init__(**kwargs)
        self.dataset = dataset
        self.endpoints = endpoints
        self.force_resync = force_resync
        self.date_from = date_from
        token = Secrets.get_secret("TYPEFORM_API_TOKEN")
        self.headers = {"Authorization": f"Bearer {token}"}

    def execute(self, context: dict):
        if self.dataset == "TYPEFORM_API_DATA":
            self.missing_cols: Dict[str, set] = {}
            data = self._fetch_records()

        elif self.dataset == "TYPEFORM_QUESTIONS":
            data = self._get_form_questions()

        csv_files = [write_dict_csv(f"{self.dataset}.csv", data)]

        logging.info(csv_files)
        s3 = S3Interface()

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
        table_name = "typeform_api_data"
        self.existing_columns = get_table_column_names(
            os.getenv("SNOWFLAKE_RAW_DB"), "api", table_name
        )

        if self.force_resync:
            logging.info("Running endpoint in force resync mode")
            last_updated_at = self.date_from
        else:
            last_updated_at = get_last_updated_at(
                os.getenv("SNOWFLAKE_TRANSFORMATION_DB"),
                "dbt_api_typeform",
                table_name,
                default=self.date_from,
            )
        final_rsl = []
        column_list = set()
        for endpoint in self.endpoints:
            endpoint_url = self.base_url.format(
                form_id=endpoint, since_date=last_updated_at
            )
            logging.info("endpoint url -> " + endpoint_url)
            count = 0
            while count != 1:
                logging.info(f"Calling URL {endpoint_url}")
                r = make_request(endpoint_url, headers=self.headers).json()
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

        logging.info("Normalizing Json ")
        logging.info(column_list)
        complete_data, column_list = self._normalize_answers(complete_data, column_list)

        return {"headers": column_list, "rows": complete_data}

    def _get_form_questions(self):
        merged_data = []
        for endpoint in self.endpoints:
            try:
                url = f"https://api.typeform.com/forms/{endpoint}"
                r = make_request(url, headers=self.headers).json()
                merged_data.append(r)
            except Exception as e:
                logging.info(e)

        csv_headers = list({key for dat in merged_data for key in dat.keys()})

        return {"headers": csv_headers, "rows": merged_data}

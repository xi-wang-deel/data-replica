import logging
import requests
from typing import Sequence
from airflow.models.baseoperator import BaseOperator

from deel_custom_packages.utils.aws_utils import S3Interface, aws_secret, prep_copy_file
from deel_custom_packages.utils.airflow_utils import write_dict_csv


BASE_URL = "https://deel.eu.gainsightcloud.com/v2/cockpit/{endpoint}/deleted/list"


class GainsightApiOperator(BaseOperator):

    template_fields: Sequence[str] = ("date_from", "date_to")
    tables = {}

    def __init__(
        self,
        *,
        endpoint_type: str,
        columns_list: list[str],
        date_from: str,
        date_to: str,
        **kwargs,
    ):
        super().__init__(**kwargs)

        self.endpoint_type = endpoint_type
        self.columns_list = columns_list
        self.date_from = date_from
        self.date_to = date_to

        self.headers = {
            "accept": "application/json",
            "content-type": "application/json",
            "accesskey": "",
            "x-gs-host": "GAINSIGHT",
        }

    def execute(self, context: dict):
        self.payload = {
            "select": self.columns_list,
            "pageSize": 1000,
            "pageNumber": 1,
            "where": {
                "conditions": [
                    {
                        "fieldName": "ModifiedDate",
                        "value": [self.date_from, self.date_to],
                        "alias": "A",
                        "operator": "BTW",
                    }
                ],
                "expression": "A",
            },
        }
        table_name = f"t_gainsight_{self.endpoint_type}_api_data"
        data = self._fetch_records(table_name=table_name)

        csv_files = write_dict_csv(f"{table_name}.csv", data)
        query = prep_copy_file(
            S3Interface(), [csv_files], "gainsight", do_truncate=False
        )
        return query

    def _get_export(self):
        response = requests.post(
            BASE_URL.format(endpoint=self.endpoint_type),
            json=self.payload,
            headers=self.headers,
        )

        return response

    def _make_headers(self, main_list, data):
        for r in data:
            [main_list.add(x) for x in r.keys()]
        return main_list

    def _update_column_names(self, data, col_list):
        new_data = []
        for r in data:
            temp_dict = {}
            for col in col_list:
                new_col = col.replace(".", "_")
                temp_dict[new_col] = r.get(col, "")
                # if new_col == col:
                #     r[new_col] = r.get(col, "")
                #     del r[col]
            new_data.append(temp_dict)
        new_col = [x.replace(".", "_") for x in col_list]
        return new_col, new_data

    def _fetch_records(self, table_name):
        token = aws_secret("GAINSIGHT_API_KEY")
        self.headers["accesskey"] = token

        logging.info(f"Calling URL {table_name}")
        last_page = False
        result_json = []
        column_list = set()
        while not last_page:
            # print(self.payload)
            r = self._get_export().json()
            # print(r)
            last_page = False if "nextPageNum" in r else True
            self.payload["pageNumber"] = r.get("nextPageNum")
            if r.get("data"):
                result_json = result_json + r.get("data")
                column_list = self._make_headers(column_list, r.get("data"))
            # print(r.get("nextPageNum"))
        column_list, result_json = self._update_column_names(result_json, column_list)
        return {"headers": column_list, "rows": result_json}

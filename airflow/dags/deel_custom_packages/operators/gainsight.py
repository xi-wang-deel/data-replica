import requests
import logging

from typing import Sequence, List, Tuple, Dict, Any, Set
from airflow.models.baseoperator import BaseOperator

from deel_custom_packages.utils.aws_utils import S3Interface, Secrets, prep_copy_file
from deel_custom_packages.utils.airflow_utils import write_dict_csv


BASE_URL = "https://deel.eu.gainsightcloud.com/v2{cockpit}/{endpoint}/deleted/list"
ACTIVITY_URL = "https://deel.eu.gainsightcloud.com/v1/ant/es/activity/deleted?page={page}&size={size}"


class GainsightApiOperator(BaseOperator):

    template_fields: Sequence[str] = ("date_from", "date_to", "page_size")
    tables = {}

    def __init__(
        self,
        *,
        endpoint_type: str,
        columns_list: list[str],
        date_from: str,
        date_to: str,
        page_size: int = 1000,
        **kwargs,
    ):
        super().__init__(**kwargs)

        self.custom_logger = logging.getLogger(__name__)

        self.endpoint_type = endpoint_type
        self.columns_list = columns_list
        self.date_from = date_from
        self.date_to = date_to
        self.page_size = page_size
        self.req_timeout = 60

        self.headers = {
            "accept": "application/json",
            "content-type": "application/json",
            "accesskey": "",
            "x-gs-host": "GAINSIGHT",
        }

        self.activity_payload = {
            "filter": {
                "dateFilter": {
                    "dateLiteral": "CUSTOM",
                }
            },
        }

    def execute(self, context: dict) -> str:
        """
        Execute the task, fetching data from Gainsight's API, storing it in CSV files, and
        returning a query to load the data into Redshift.

        :param context: The Airflow context dictionary
        :return: The SQL query to load the data
        """

        table_name = f"t_gainsight_{self.endpoint_type}_api_data"
        data = (
            self._fetch_activity_timeline()
            if self.endpoint_type == "activity"
            else self._fetch_records()
        )

        if data.get("rows", []) != []:
            csv_files = write_dict_csv(f"{table_name}.csv", data)
            # Upload files to S3 and remove them from local storage
            return prep_copy_file(
                S3Interface(), [csv_files], "gainsight", do_truncate=False, wipe_local_files=True
            )
        else:
            self.custom_logger.info(f"No data found from {self.endpoint_type}")
            return None

    def _get_export(self):
        response = requests.post(
            BASE_URL.format(
                endpoint=self.endpoint_type,
                cockpit="" if self.endpoint_type == "successPlan" else "/cockpit",
            ),
            json=self.payload,
            headers=self.headers,
            timeout=self.req_timeout,
        )
        return response

    def _get_activity_export(self, page: int) -> requests.Response:
        """Get a page of Gainsight activity export data.

        Args:
            page: Page number to fetch

        Returns:
            Requests response object
        """
        response = requests.post(
            ACTIVITY_URL.format(page=page, size=self.page_size),
            json=self.activity_payload,
            headers=self.headers,
            timeout=self.req_timeout,
        )

        return response

    def _make_headers(
        self, main_list: Set[str], data: List[Dict[str, Any]]
    ) -> Set[str]:
        """Make a set of column names from Gainsight API data.

        Args:
            main_list: Set of column names to update
            data: List of dictionaries containing Gainsight data

        Returns:
            Set of column names from Gainsight data
        """
        for r in data:
            [main_list.add(x) for x in r.keys()]
        return main_list

    def _update_column_names(
        self, data: List[Dict[str, Any]], col_list: Set[str]
    ) -> Tuple[List[str], List[Dict[str, Any]]]:
        """Update column names to replace dots with underscores.

        Args:
            data: list of dictionaries containing Gainsight data
            col_list: list of column names to update

        Returns:
            list of updated column names and list of dictionaries with updated column names
        """
        new_data = []
        for r in data:
            temp_dict: Dict[str, Any] = {}
            for col in col_list:
                new_col = col.replace(".", "_")
                temp_dict[new_col] = r.get(col, "")
            new_data.append(temp_dict)
        new_col = [x.replace(".", "_") for x in col_list]
        return new_col, new_data

    def _fetch_records(
        self,
    ) -> Dict[str, List[Dict[str, Any]]]:
        """Fetch Gainsight records from API endpoint.

        Returns:
            Dictionary with headers and rows.
        """
        self.payload = {
            "select": self.columns_list,
            "pageSize": self.page_size,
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
        self.headers["accesskey"] = Secrets.get_secret("GAINSIGHT_API_KEY")
        last_page = False
        result_json: List[Dict[str, Any]] = []
        column_list: Set[str] = set()
        while not last_page:
            r = self._get_export().json()
            last_page = False if "nextPageNum" in r else True
            self.payload["pageNumber"] = r.get("nextPageNum")
            if r.get("data"):
                result_json = result_json + r.get("data")
                column_list = self._make_headers(column_list, r.get("data"))
        column_list, result_json = self._update_column_names(result_json, column_list)
        return {"headers": column_list, "rows": result_json}

    def _fetch_activity_timeline(
        self, page: int = 0
    ) -> Dict[str, List[Dict[str, Any]]]:
        """Fetch Gainsight activity timeline from API endpoint.

        Args:
            page: The page number to fetch. Start is 0.

        Returns:
            Dictionary with headers and rows.
        """
        self.headers["accesskey"] = Secrets.get_secret("GAINSIGHT_API_KEY")
        self.activity_payload["filter"]["dateFilter"]["values"] = [
            self.date_from + "T00:00:00.000+00:00",
            self.date_to + "T00:00:00.000+00:00",
        ]
        last_page = False
        result_json: List[Dict[str, Any]] = []
        column_list: Set[str] = set()
        while not last_page:
            r = self._get_activity_export(page=page).json()
            page += 1
            if r.get("data"):
                data = r.get("data")
                last_page = data.get("last")
                if data.get("content"):
                    result_json = result_json + data.get("content")
                    column_list = self._make_headers(column_list, data.get("content"))
            else:
                break
        return {"headers": column_list, "rows": result_json}

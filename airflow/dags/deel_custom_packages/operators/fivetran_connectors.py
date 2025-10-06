import logging
import os
import requests
from airflow import AirflowException
from airflow.models import SkipMixin
from airflow.models.baseoperator import BaseOperator
from deel_custom_packages.utils.aws_utils import S3Interface, prep_copy_file, Secrets
from deel_custom_packages.utils.airflow_utils import write_dict_csv
import json


SCHEMA_META_HEADERS = ["connector_id", "id", "name_in_source", "name_in_destination"]

TABLE_META_HEADERS = [
    "connector_id",
    "id",
    "parent_id",
    "name_in_source",
    "name_in_destination",
]

COLUMN_META_HEADERS = [
    "connector_id",
    "id",
    "parent_id",
    "name_in_source",
    "name_in_destination",
    "type_in_source",
    "type_in_destination",
    "is_primary_key",
    "is_foreign_key",
]

CONNECTOR_HEADERS = [
    "id",
    "group_id",
    "service",
    "service_version",
    "schema",
    "connected_by",
    "created_at",
    "paused",
    "sync_frequency",
    "daily_sync_time",
    "schedule_type",
    "status",
]


class FivetranApiOperator(BaseOperator, SkipMixin):
    """Collects data about current Fivetran connectors
    Connectors
    Connector Schemas
    Connector Details
    """

    def __init__(
            self,
            group_id: str,
            method: str = None,
            connector_id: str = None,
            request_body_task: str = None,
            **kwargs
    ):
        super().__init__(**kwargs)
        self.base_url = "https://api.fivetran.com/v1"
        self.group_id = group_id
        self.method = method
        self.connector_id = connector_id
        self.request_body_task = request_body_task
        self.session = ""
        self.db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
        self.existing_columns = []
        self.missing_columns = []

    def _start_requests_session(self):
        """creates a session to issue get requests"""
        api_key = Secrets.get_secret("FIVETRAN_API_KEY")
        api_secret = Secrets.get_secret("FIVETRAN_API_SECRET")
        self.session = requests.session()
        self.session.auth = (api_key, api_secret)

    def _get_data(self, url, headers=None, params=None):
        next_page = True
        result_list = []
        while next_page:
            with self.session.get(url, headers=headers, params=params) as r:
                r.raise_for_status()
                res = r.json()
                next_page = res["data"].get("next_cursor", False)
                if next_page:
                    params["cursor"] = next_page
                result_list += res["data"]["items"]
        return result_list

    def _update_config(self, request_method, url, headers=None, body=None):
        """
        update the tables synced in a schema.
        """
        request = getattr(self.session, request_method.lower())
        body_json = json.dumps(body)
        logging.info(f"making a {request_method.upper()} request to url: {url} with body: {body_json}")
        with request(url=url, headers=headers, data=body_json) as response:
            status_code = response.status_code

            if status_code != 200:
                error_message = f"{request_method} request failed with status code {status_code}: {response.text}"
                raise AirflowException(error_message)
        logging.info("request successful")
        return response.json()

    def _get_connectors(self):
        endpoint = f"{self.base_url}/groups/{self.group_id}/connectors"
        return self._get_data(endpoint)

    def _get_connector_schema_meta(self, connector_id):
        endpoint = f"{self.base_url}/metadata/connectors/{connector_id}/schemas"
        headers = {"Accept": "application/json;version=2"}
        return self._get_data(endpoint, headers)

    def _get_connector_tables_meta(self, connector_id):
        endpoint = f"{self.base_url}/metadata/connectors/{connector_id}/tables"
        headers = {"Accept": "application/json;version=2"}
        return self._get_data(endpoint, headers)

    def _get_connector_columns_meta(self, connector_id):
        endpoint = f"{self.base_url}/metadata/connectors/{connector_id}/columns"
        headers = {"Accept": "application/json;version=2"}
        return self._get_data(endpoint, headers)

    def _stage_data(self, data, file_name):
        """Stores data in S3 and returns COPY INTO SQL statements"""
        csv_files = [write_dict_csv(file_name, data)]  # File_name is .csv
        logging.info(csv_files)
        s3 = S3Interface()
        # Upload files to S3 and remove them from local storage
        return prep_copy_file(s3, csv_files, archive=False, do_truncate=True, wipe_local_files=True)

    def _process_and_store(self):
        logging.info("getting connector data...")
        return_dict = {}
        create_table_dict = {}
        connectors = self._get_connectors()
        connector_ids = [
            connector["id"] for connector in connectors if not connector["paused"]
        ]
        connector_csv_dict = {
            "headers": CONNECTOR_HEADERS,
            "rows": [
                {header: row[header] for header in CONNECTOR_HEADERS}
                for row in connectors
            ],
        }
        columns = [f"{col} VARCHAR" for col in CONNECTOR_HEADERS]
        create_table_dict["create_tables"] = (
            f"CREATE TABLE IF NOT EXISTS "
            f"{self.db}.data_observability.fivetran_connectors("
            f"{','.join(columns)}); "
        )
        logging.info("Staging connector data...")
        return_dict["fivetran_connectors"] = self._stage_data(
            connector_csv_dict, "fivetran_connectors"
        )
        endpoints_dict = {
            "fivetran_schemas": {
                "method": self._get_connector_schema_meta,
                "headers": SCHEMA_META_HEADERS,
            },
            "fivetran_tables": {
                "method": self._get_connector_tables_meta,
                "headers": TABLE_META_HEADERS,
            },
            "fivetran_columns": {
                "method": self._get_connector_columns_meta,
                "headers": COLUMN_META_HEADERS,
            },
        }
        for table, obj in endpoints_dict.items():
            logging.info(f"Getting data for table: {table}...")
            csv_dict = {
                "headers": obj["headers"],
                "rows": [
                    {"connector_id": connector_id, **data}
                    for connector_id in connector_ids
                    for data in obj["method"](connector_id)
                ],
            }
            columns = [f"{col} VARCHAR" for col in obj["headers"]]
            create_table_dict["create_tables"] += (
                f"CREATE TABLE IF NOT EXISTS "
                f"{self.db}.data_observability.{table}("
                f"{','.join(columns)}); "
            )
            return_dict[table] = self._stage_data(csv_dict, table)

        return {**create_table_dict, **return_dict}

    def _reload_connector_schema(self, connector_id):
        """
        Reload fivetran schema to pick up new tables added to the publication or schema changes such as adding a table.
        """
        endpoint = f"{self.base_url}/connectors/{connector_id}/schemas/reload"
        headers = {'Content-Type': 'application/json'}
        return self._update_config(request_method="post", url=endpoint, headers=headers)

    def _sync_connector_tables(self, connector_id, body):
        """
        Sync tables. They must be first published in prod DB
        """
        endpoint = f"{self.base_url}/connectors/{connector_id}/schemas/"
        headers = {'Content-Type': 'application/json'}
        return self._update_config(request_method="patch", url=endpoint, headers=headers, body=body)

    def execute(self, context: dict):
        self._start_requests_session()
        if self.method == "get_schemas":
            return self._get_connector_schema_meta(connector_id=self.connector_id)
        elif self.method == "get_tables":
            return self._get_connector_tables_meta(connector_id=self.connector_id)
        elif self.method == "reload_schema":
            return self._reload_connector_schema(connector_id=self.connector_id)
        elif self.method == "sync_tables":
            body = context['ti'].xcom_pull(task_ids=self.request_body_task)
            return self._sync_connector_tables(connector_id=self.connector_id, body=body)
        copy_dict = self._process_and_store()
        return copy_dict

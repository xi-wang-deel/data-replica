import os
import logging
from datetime import datetime, timezone
from typing import Any, Dict, List, Tuple
from airflow.models import Variable
from airflow.models.baseoperator import BaseOperator

from deel_custom_packages.utils.snowflake_utils import get_last_updated_at, get_table_column_names
from deel_custom_packages.utils.aws_utils import S3Interface, Secrets, prep_copy_file
from deel_custom_packages.utils.airflow_utils import make_request, write_dict_csv


class VitallyOperator(BaseOperator):
    tables = {}
    base_url = "https://rest.vitally.io/resources"

    def execute(self, context: dict):
        self.raw_db = os.getenv("SNOWFLAKE_RAW_DB")
        self.missing_cols: Dict[str, set] = {}
        [
            self._fetch_records(endpoint)
            # for endpoint in ["conversations", "tasks", "accounts", "notes", "users"]
            for endpoint in [
                "conversations",
                "tasks",
                "accounts",
                "notes",
                "admins",
                "projects",
            ]
        ]

        [
            self._fetch_records(endpoint, archived_flag=True)
            for endpoint in ["tasks", "notes", "projects"]
        ]

        if not self.tables:
            logging.info("There is no new data to process")
            return

        s3 = S3Interface()
        csv_files = [
            write_dict_csv(f"{name}.csv", data) for name, data in self.tables.items()
        ]

        [
            logging.warning(
                "******** Ignoring this list of new columns from table {}: ********"
                "\n{}".format(table, "\n".join(missing))
            )
            for table, missing in self.missing_cols.items()
        ]

        Variable.set(
            "vitally_api_refresh",
            "false",
            'Set to "true" to fully refresh the vitally api dataset',
        )
        Variable.set(
            "vitally_api_refresh_notes",
            "false",
            'Set to "true" to fully refresh the vitally api dataset',
        )
        query = prep_copy_file(s3, csv_files, "vitally")

        # Add api notes if not in the list - (This is needed to avoid sending
        # repeated termination ontes notifications)
        return query.replace(
            "use schema RAW.api;",
            f"use schema {self.raw_db}.api; "
            f"truncate table {self.raw_db}.api.vitally_api_notes;",
        )

    def _fetch_records(self, endpoint: str, archived_flag=False):
        headers = {"Authorization": Secrets.get_secret("VITALLY_AUTH_HEADER")}
        archived_str = "_archived" if archived_flag else ""
        table_name = f"vitally_api_{endpoint}{archived_str}"
        self.existing_columns = get_table_column_names(self.raw_db, "api", table_name)
        cursor = ""
        # updated_at_col = "createdAt" if endpoint == "projects" else "updatedAt"
        last_updated_at = datetime.strptime(
            "2000-01-01T00:00:00.000Z", "%Y-%m-%dT%H:%M:%S.%fZ"
        ).replace(tzinfo=timezone.utc)
        if Variable.get("vitally_api_refresh", "false").lower() == "true" or (
            endpoint == "notes"
            and Variable.get("vitally_api_refresh_notes", "false").lower() == "true"
        ):
            logging.info(f"Getting the full dataset for enpont {endpoint}")
            last_updated_at = datetime.strptime(
                "2000-01-01T00:00:00.000Z", "%Y-%m-%dT%H:%M:%S.%fZ"
            ).replace(tzinfo=timezone.utc)
        else:
            if endpoint.lower() not in ("admins"):
                last_updated_at = get_last_updated_at(
                    os.getenv("SNOWFLAKE_TRANSFORMATION_DB"),
                    "dbt_api_vitally",
                    table_name,
                )

        request_timeout = 30 if endpoint == "users" else 60
        while cursor is not None:
            status_str = "&status=activeOrChurned" if endpoint == "accounts" else ""
            archivee_status_str = "&archived=true" if archived_flag else ""
            endpoint_url = f"{self.base_url}/{endpoint}?limit=100{status_str}{archivee_status_str}{cursor}"
            logging.info(f"Calling URL {endpoint_url}")

            r: Dict[str, Any] = make_request(
                endpoint_url, headers=headers, req_timeout=request_timeout
            ).json()
            cursor = r.get("next")
            cursor = f"&from={cursor}" if cursor is not None else None

            for result in r.get("results", []):
                result: Dict[str, Any] = result
                if endpoint.lower() not in ("admins"):
                    updated_at = datetime.strptime(
                        result["updatedAt"], "%Y-%m-%dT%H:%M:%S.%fZ"
                    )
                    if last_updated_at >= updated_at.replace(tzinfo=timezone.utc):
                        cursor = None
                        break

                table_names = self._get_tables(list(result.keys()))
                if endpoint.lower() not in ("projects"):
                    [
                        self._holder(
                            f"vitally_api_{table}{archived_str}", result.pop(table)
                        )
                        if table.lower()
                        not in ["assignedto", "completedby", "author", "account"]
                        else result.pop(table)
                        for table in table_names
                    ]

                self._holder(table_name, result)
        return

    def _get_tables(self, source_keys: List[str]) -> List[str]:
        tables, keys = [], []
        for key in source_keys:
            if key in keys:
                continue

            for val in source_keys:
                if val == key:
                    continue

                if val.startswith(key) and val.lower().endswith("id"):
                    tables.append(key)
                    keys.append(val)
                    break

        return tables

    def _holder(self, table_name: str, data: dict):
        if not data:
            return

        table_name, data = self._process_endpoint(table_name, data)

        self.tables.setdefault(table_name, {"headers": set(), "rows": []})[
            "headers"
        ].update(data.keys())
        self.tables[table_name]["rows"].append(data)
        return

    def _process_endpoint(
        self, endpoint_name: str, data: Dict[str, Any]
    ) -> Tuple[str, Dict[str, Any]]:
        short_ep = endpoint_name.replace("vitally_api_", "")
        short_ep = endpoint_name.replace("_archived", "")
        dup_cols = ["mrr", "name"]

        if short_ep in ("account", "notes"):
            traits = (
                data.pop("traits") if "traits" in data and short_ep == "account" else {}
            )
            [d.pop(col) for d in [data, traits] for col in dup_cols if col in d]
            data = {**data, **traits}

            if self.existing_columns:
                missing_cols = [
                    col for col in data if col.upper() not in self.existing_columns
                ]
                [data.pop(col) for col in missing_cols]
                self.missing_cols.setdefault(endpoint_name, set()).update(missing_cols)

            return endpoint_name, data

        if short_ep.lower() in ("assignedto", "completedby", "author"):
            return "vitally_api_user", data

        else:
            return endpoint_name, data

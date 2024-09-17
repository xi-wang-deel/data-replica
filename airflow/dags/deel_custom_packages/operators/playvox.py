import os
import time
import logging
from typing import List
from airflow.models import Variable
from airflow.models.baseoperator import BaseOperator
from snowflake.connector.errors import ProgrammingError

from deel_custom_packages.utils.snowflake_utils import (
    get_table_column_names,
    snowflake_connection,
)
from deel_custom_packages.utils.aws_utils import S3Interface, Secrets, prep_copy_file
from deel_custom_packages.utils.airflow_utils import make_request, write_dict_csv


class PlayvoxOperator(BaseOperator):
    def __init__(self, **kwargs):
        super().__init__(**kwargs)

        self.base_url = "https://{platform}.playvox.com/api/v1/"
        self.tables = dict()

    def execute(self, context):
        endpoints = [
            "evaluations",
            "users",
            "scorecards",
            "workloads",
            "workload/assignments",
            "teams",
        ]
        [self._hold_endpoint(endpoint_name=endpoint) for endpoint in endpoints]
        [
            self._hold_endpoint(endpoint_name=endpoint, platform="deel2")
            for endpoint in endpoints
        ]

        if not self.tables:
            logging.info("There is no new data to process")
            return

        s3 = S3Interface()
        csv_files = []
        for name, data in self.tables.items():
            if len(data["rows"]) > 0 and data["rows"][0]:
                csv_files.append(write_dict_csv(f"{name}.csv", data))

        logging.info(csv_files)

        # csv_files = [write_dict_csv(f'{name}.csv', data) for name, data in self.tables.items()]
        Variable.set("playvox_reload_tables", "")

        return prep_copy_file(s3, csv_files, "playvox")

    def _holder(self, key_name: str, data: dict, platform="deel"):
        if self.existing_columns:
            logging.info("CSV COLUMNS")
            for col in data:
                logging.info(col)

            missing_cols = [
                col for col in data if col.upper() not in self.existing_columns
            ]
            logging.info("Missing Columns")
            logging.info(missing_cols)
            [data.pop(col) for col in missing_cols]
            logging.warning(
                "******** Ignoring this list of new columns from table {}: ********\n{}".format(
                    key_name, "\n".join(missing_cols)
                )
            )
            self.existing_columns = None
        data["platform_type"] = platform
        self.tables.setdefault(key_name, {"headers": set(), "rows": []})[
            "headers"
        ].update(data.keys())
        self.tables[key_name]["rows"].append(data)
        return

    def _hold_endpoint(self, endpoint_name: str, platform="deel"):
        user = Secrets.get_secret("PLAYVOX_USER")
        key = Secrets.get_secret("PLAYVOX_KEY")
        if platform == "deel2":
            user = Secrets.get_secret("PLAYVOX_USER_2")
            key = Secrets.get_secret("PLAYVOX_KEY_2")
        where_clause = f""" where platform = '{platform}'"""
        table_name = endpoint_name.split("/")[-1]
        last_update_date = self._get_last_updated_date(table_name, where_clause)
        self.existing_columns = get_table_column_names(
            os.getenv("SNOWFLAKE_RAW_DB"), "api", f"playvox_{table_name}"
        )
        logging.info("Fetched Existing Columns")
        logging.info(self.existing_columns)
        next_page = 1

        while next_page:
            custom_url = self.base_url.format(platform=platform)
            endpoint = (
                f"{custom_url}{endpoint_name}?page={next_page}"
                + '&query={"updated_at":{"$gt":"'
                + str(last_update_date)
                + '"}}'
            )
            logging.info(f"Fetching data from {endpoint}")

            resuts = make_request(endpoint, auth=(user, key)).json()
            if resuts["success"] is False:
                raise Exception(
                    "The API request to {} failed. {}".format(endpoint, resuts["error"])
                )

            next_page = resuts.get("next_page")
            resuts = resuts.get("result")

            for result in resuts:
                if endpoint_name == "workload/assignments" and "users" in result:
                    resuts.extend(
                        self._pre_process_workload(
                            result, table_name, platform=platform
                        )
                    )
                    continue

                if "sections" in result:
                    sections = result.pop("sections")
                    parent_id_name = (
                        table_name[:-1] if table_name[-1] == "s" else table_name
                    ) + "_id"
                    extra_ids = {parent_id_name: result["_id"]}
                    self._hold_sections(
                        extra_ids, sections, table_name, "sections", platform=platform
                    )

                self._holder(f"playvox_{table_name}", result, platform=platform)

            time.sleep(0.5)
        return

    def _hold_sections(
        self,
        ids: dict,
        sections: List[dict],
        parent_name: str,
        child_name: str,
        filename: str = None,
        platform: str = "deel",
    ):
        if not sections:
            return

        if filename is None:
            filename = f"playvox_{parent_name}_{child_name}"
        else:
            filename += f"_{child_name}"

        child_id_name = (
            child_name[:-1] if child_name[-1] == "s" else child_name
        ) + "_id"

        for section in sections:
            extra_ids = {**ids, **{child_id_name: section.get("_id", "")}}

            for field in ["answers", "custom_fields", "questions"]:
                if field not in section:
                    continue

                if len(section.get(field)) > 0:
                    for s in section[field]:
                        self._hold_sections(
                            ids=extra_ids,
                            sections=[{**extra_ids, **s}],
                            parent_name=child_name,
                            child_name=field,
                            filename=filename,
                            platform=platform,
                        )
                del section[field]

            self._holder(filename, {**ids, **section}, platform=platform)
        return

    def _get_last_updated_date(self, table_name: str, where_clause="") -> str:
        rerun_tables = Variable.get("playvox_reload_tables", None)

        if rerun_tables and table_name in rerun_tables:
            logging.info(f"Reloading data for {table_name}")
            return "2010-01-01T00:01:00Z"

        target_db = os.getenv("SNOWFLAKE_TRANSFORMATION_DB")
        qry = f"""
            select
                to_varchar(ifnull(max(updated_at), '2010-01-01'), 'yyyy-mm-ddThh:mm:ssZ')
            from {target_db}.dbt_playvox.playvox_api__{table_name}
            {where_clause};
        """
        con = snowflake_connection()
        try:
            max_date = con.cursor().execute(qry).fetchone()[0]
        except ProgrammingError as e:
            if e.errno == 2003:
                logging.error(e)
                max_date = "2010-01-01T00:01:00Z"
            else:
                raise e
        finally:
            con.close()

        logging.info(
            f"Using max updated date {max_date} from playvox_api__{table_name}"
        )
        return max_date

    def _pre_process_workload(
        self, workload: dict, table_name: str, platform="deel"
    ) -> List[dict]:
        if "users" not in workload:
            return [workload]

        assignment_id = workload.get("_id")
        users = workload.pop("users")

        for user in users:
            user["user_id"] = user.pop("_id")
            custom_data = user.pop("custom_data")
            ids = {"assignment_id": assignment_id, "parent_user_id": user["user_id"]}

            for key in custom_data:
                if not custom_data[key]:
                    continue

                if type(custom_data[key]) == list:
                    if type(custom_data[key][0]) == dict:
                        [
                            self._holder(
                                f"playvox_{table_name}_{key}",
                                {**ids, **v},
                                platform=platform,
                            )
                            for v in custom_data[key]
                        ]

                    elif type(custom_data[key][0]) == str:
                        workload[key] = custom_data[key]

                elif type(custom_data[key]) == dict:
                    self._holder(
                        f"playvox_{table_name}_{key}",
                        {**ids, **custom_data[key]},
                        platform=platform,
                    )

                else:
                    logging.warning(
                        f"Workload custom data is of unknown data type\n{custom_data}"
                    )

        return [{**workload, **user} for user in users]

import os
from airflow import AirflowException
from airflow.exceptions import AirflowSkipException
from airflow.models.baseoperator import BaseOperator
from deel_custom_packages.hooks.captivateiq import CaptivateIQHook
from deel_custom_packages.utils.airflow_utils import write_dict_csv, log
from deel_custom_packages.utils.aws_utils import S3Interface, prep_copy_file


class CaptivateiqOperator(BaseOperator):
    """
    Gets data from CaptivateIQ endpoint
    """
    def __init__(self, dataset: str, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
        self.schema = "api"
        self.table_name = dataset

    def execute(self, context):
        self.hook = CaptivateIQHook(**context)
        if self.table_name == "captivateiq_employees":
            copy_query = self._get_data(
                endpoint="/ciq/v1/attribute-worksheets/a1af7227-07e6-4a03-9a91-68eb3cabac7c/records/",
                context=context,
            )
        elif self.table_name == "captivateiq_assumptions":
            copy_query = self._get_data(
                endpoint="/ciq/v1/employee-assumptions/",
                context=context,
            )

        else:
            raise AirflowException(f"Dataset {self.table_name} is not supported")

        return copy_query

    def _get_data(self, endpoint: str, context: dict):
        """
        Get the data from the API and store it as a CSV in S3
        """
        params = {
            "limit": 1000,
            "offset": 0,
        }

        has_more = True
        merged_data = []
        while has_more:
            results = self.hook.get(endpoint=endpoint, params=params, data_keypath="data")
            if results:
                log.info(f"Retrieved {len(results)} records")
                merged_data += results
                params["offset"] += 1000
            else:
                has_more = False

        if not merged_data:
            raise AirflowSkipException("No data to process, skipping downstream tasks")

        csv_headers = list({key for dat in merged_data for key in dat.keys()})
        csv_files = [
            write_dict_csv(
                f"{self.table_name}_delta.csv",
                {"headers": csv_headers, "rows": merged_data}
                )
            ]
        log.info(csv_files)
        s3 = S3Interface()
        # Upload files to S3 and remove them from local storage
        sql_copy = prep_copy_file(s3, csv_files, self.table_name, do_truncate=False, wipe_local_files=True)
        context["ti"].xcom_push(key="sql_copy", value=sql_copy)
        context["ti"].xcom_push(key="csv_headers", value=csv_headers)
        return sql_copy

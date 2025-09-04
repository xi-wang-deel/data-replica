from datetime import datetime
from airflow import AirflowException
from airflow.exceptions import AirflowSkipException
from airflow.models.baseoperator import BaseOperator
from deel_custom_packages.hooks.figma import FigmaHook
from deel_custom_packages.utils.airflow_utils import write_dict_csv, log
from deel_custom_packages.utils.aws_utils import S3Interface, prep_copy_file


class FigmaOperator(BaseOperator):
    """
    Gets data from Figma endpoint
    """
    def __init__(self, dataset: str, start_date: str, end_date: str, library_file_key: str, *args, **kwargs):
        self.table_name = dataset
        self.start_date = start_date
        self.end_date = end_date
        self.library_file_key = library_file_key
        super().__init__(*args, **kwargs)

    def execute(self, context: dict):
        self.hook = FigmaHook(**context)
        component_actions_endpoint = f"v1/analytics/libraries/{self.library_file_key}/component/actions"
        component_usage_endpoint = f"v1/analytics/libraries/{self.library_file_key}/component/usages"
        component_actions_params = {
            "start_date": self.start_date,
            "end_date": self.end_date,
        }
        component_usage_params = {}

        if self.table_name == "figma_component_actions_by_component":
            component_actions_params["group_by"] = "component"
            copy_query = self._get_data(
                endpoint=component_actions_endpoint,
                params=component_actions_params,
                context=context,
            )

        elif self.table_name == "figma_component_actions_by_team":
            component_actions_params["group_by"] = "team"
            copy_query = self._get_data(
                endpoint=component_actions_endpoint,
                params=component_actions_params,
                context=context,
            )

        elif self.table_name == "figma_component_usage_by_component":
            component_usage_params["group_by"] = "component"
            copy_query = self._get_data(
                endpoint=component_usage_endpoint,
                params=component_usage_params,
                context=context,
            )

        elif self.table_name == "figma_component_usage_by_file":
            component_usage_params["group_by"] = "file"
            copy_query = self._get_data(
                endpoint=component_usage_endpoint,
                params=component_usage_params,
                context=context,
            )

        else:
            raise AirflowException(f"Dataset {self.table_name} is not supported")

        return copy_query

    def _get_data(self, endpoint: str, params: dict, context: dict):
        """
        Get the data from the API and store it as a CSV in S3
        """

        merged_data = []
        has_more = True
        while has_more:
            results = self.hook.get(endpoint=endpoint, actual_data_keypath="rows", params=params)
            if results:
                log.info(f"Retrieved {len(results)} records")
                for row in results["rows"]:
                    row["file_date"] = datetime.now().strftime('%Y-%m-%d')
                merged_data += results["rows"]
                if results["next_page"]:
                    params["cursor"] = results["cursor"]
                else:
                    has_more = False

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

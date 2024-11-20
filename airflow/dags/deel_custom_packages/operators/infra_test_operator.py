from airflow.models import SkipMixin
from airflow.models.baseoperator import BaseOperator
from deel_custom_packages.utils.airflow_utils import write_dict_csv
from deel_custom_packages.utils.aws_utils import S3Interface, prep_copy_file
from datetime import datetime
import pytz


class InfraTestOperator(BaseOperator, SkipMixin):
    def __init__(self, dataset, *args, **kwargs):
        self.table_name = dataset
        super().__init__(*args, **kwargs)

    def execute(self, context):
        if self.table_name == "test_infra_table":
            return self._get_data(context=context)

    def _get_data(self, context: dict = None):
        """
        This function creeates some dummy data and prepares it to be stored in S3
        """
        timezone = pytz.timezone('UTC')
        timestamp_with_tz = datetime.now(timezone)
        sample_data = [
            {
                "id": 1,
                "name": "John",
                "age": 30,
                "refreshed_at": timestamp_with_tz,
            },
            {
                "id": 2,
                "name": "Jane",
                "age": 25,
                "refreshed_at": timestamp_with_tz,
            },
            {
                "id": 3,
                "name": "Bob",
                "age": 40,
                "refreshed_at": timestamp_with_tz,
            }
        ]
        csv_headers = list({key for dat in sample_data for key in dat.keys()})
        csv_files = [
            write_dict_csv(
                f"{self.table_name}_delta.csv",
                {"headers": csv_headers, "rows": sample_data}
            )
        ]
        s3 = S3Interface()
        # Upload files to S3 and remove them from local storage
        sql_copy = prep_copy_file(s3, csv_files, self.table_name, do_truncate=False, wipe_local_files=True)
        context["ti"].xcom_push(key="sql_copy", value=sql_copy)
        context["ti"].xcom_push(key="csv_headers", value=csv_headers)
        return

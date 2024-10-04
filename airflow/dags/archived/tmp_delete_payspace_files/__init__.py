import logging
from datetime import datetime
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.aws_utils import S3Interface

log = logging.getLogger("airflow.task")
default_args = {
    "owner": get_owner("data_platform"),
}


@dag(
    dag_id=get_current_folder_name(),
    schedule=None,
    start_date=datetime(2024, 10, 4),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="delete Payspace data from s3",
)
def main():
    @task
    def delete_payspace_files():
        log.info("Deleting files from s3")
        # september24_customer_stats.csv
        # september24_revenue_line_stats.csv
        s3 = S3Interface(bucket_name="deel-data-import")
        s3.remove_files(
            [
                "payspace/september24_customer_stats.csv",
                "payspace/september24_revenue_line_stats.csv",
            ]
        )

    delete_payspace_files()


main()

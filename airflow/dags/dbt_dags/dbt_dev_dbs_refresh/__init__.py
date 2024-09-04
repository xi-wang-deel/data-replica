import os
import logging
from airflow.models import Variable
from airflow.decorators import dag, task
from airflow.exceptions import AirflowException
from dag_owners.owners import get_owner
from dbt.cli.main import dbtRunner, dbtRunnerResult
from datetime import datetime
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.os_utils import (
    get_current_folder_name,
    create_directory,
)
from deel_custom_packages.utils.aws_utils import S3Interface

log = logging.getLogger("airflow.task")


def get_latest_manifest_version(bucket, prefix, file_name) -> str:
    """Get the latest version of the manifest.json file in the target S3 directory"""
    s3 = S3Interface()
    obj_versions = s3.get_conn().list_object_versions(
        Bucket=bucket, Prefix=f"{prefix}{file_name}"
    )
    for version in obj_versions["Versions"]:
        if version["IsLatest"]:
            return version["VersionId"]
    raise FileNotFoundError(f"{prefix}{file_name} not found in S3")


def run_dbt(dbt_command: list[str]) -> None:
    """
    Run dbt command
    """
    res: dbtRunnerResult = dbtRunner().invoke(dbt_command)
    # print(res)

    if not res.success:
        if res.result:
            raise AirflowException(res.result)
        else:
            raise AirflowException(res.exception)


def set_environment_variables():
    """
    Set environment variables to use development databases instead of production ones.
    This is needed to run the dbt build in the development environment, as it will use the correct
    databases for the development environment.
    """
    os.environ["SNOWFLAKE_TRANSFORMATION_DB"] = "DEV_TRANSFORMATION"
    os.environ["SNOWFLAKE_ANALYTICS_DB"] = "DEV_ANALYTICS"
    os.environ["SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB"] = "DEV_OUTBOUND_INTEGRATIONS"
    os.environ["SNOWFLAKE_PEOPLE_ANALYTICS_DB"] = "DEV_PEOPLE_ANALYTICS"


default_args = {
    "owner": get_owner("data_platform"),
}


@dag(
    dag_id=get_current_folder_name(),
    schedule="12 * * * *",
    start_date=datetime(2024, 8, 26),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    description="Applies the most recent dbt changes to the development environment.",
    default_args=default_args,
)
def main():

    @task
    def refresh_modified_models_on_dev():
        """
        Download the latest manifest.json from S3 using the version ID from Airflow Variable.
        This is used to refresh the models on the development environment after a deployment.
        """
        dest_dir = "/tmp/dbt_prod_manifest/"
        prefix = "airflow/dags/dbt/target/"
        file_name = "manifest.json"
        s3_bucket = Variable.get("s3_bucket")
        s3 = S3Interface()
        latest_version = get_latest_manifest_version(s3_bucket, prefix, file_name)
        version_id = Variable.get("s3_manifest_version_id")
        extra_args = {"VersionId": version_id if version_id else latest_version}
        dbt_command = [
            "action",
            "--select",
            "state:modified",
            "--state",
            dest_dir,
            "--target",
            "dev_refresh",
        ]
        dbt_actions = ["run", "seed", "snapshot"]
        set_environment_variables()
        create_directory(dest_dir)
        log.info(f"Latest Manifest version: {latest_version}")
        log.info(f"Downloading manifest with version: {extra_args.get('VersionId')}")
        s3.get_conn().download_file(
            s3_bucket, prefix + file_name, dest_dir + file_name, ExtraArgs=extra_args
        )
        for action in dbt_actions:
            try:
                dbt_command[0] = action
                log.info(f"Running: dbt {' '.join(dbt_command)} ...")
                run_dbt(dbt_command)
            except Exception as e:
                log.error(f"Error running dbt: {e}")
                continue
        Variable.set("s3_manifest_version_id", latest_version)

    refresh_modified_models_on_dev()


main()

import os
import logging
from airflow.models import Variable
from airflow.exceptions import AirflowException
from deel_custom_packages.utils.aws_utils import S3Interface
from deel_custom_packages.utils.os_utils import create_directory
from deel_custom_packages.utils.dbt_utils import add_dbt_to_path
from deel_custom_packages.hooks.dbt import DbtCoreHook

log = logging.getLogger(__name__)

DEST_DIR = "/tmp/dbt_prod_manifest/"

DEV_ENVIRONMENT_VARIABLES: dict = {
    "SNOWFLAKE_TRANSFORMATION_DB": "DEV_TRANSFORMATION",
    "SNOWFLAKE_ANALYTICS_DB": "DEV_ANALYTICS",
    "SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB": "DEV_OUTBOUND_INTEGRATIONS",
    "SNOWFLAKE_PEOPLE_ANALYTICS_DB": "DEV_PEOPLE_ANALYTICS",
    "SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB": "DEV_CUSTOMER_ANALYTICS_REPORTING"
}


def run_dbt(dbt_command: list[str], manifest=None):
    """Executes a dbt command using the dbtRunner interface.
    Args:
        dbt_command (list[str]): A list of strings representing the dbt command to execute.
        manifest (Optional[Manifest]): An optional dbt Manifest object to provide context for the command.
    Returns:
        Any: The result of the dbt command execution. This may include the Manifest object if applicable.
    Raises:
        AirflowException: If the dbt command fails, an exception is raised with the error details.
    """

    add_dbt_to_path()

    from dbt.cli.main import dbtRunner, dbtRunnerResult

    log.info(f"Running dbt command: {dbt_command}")

    runner = dbtRunner(manifest=manifest)
    res: dbtRunnerResult = runner.invoke(dbt_command)

    if res.success:
        return res.result  # This will include the Manifest object if applicable
    else:
        raise AirflowException(
            res.exception or "Unknown error occurred while running dbt."
        )


def set_environment_variables():
    """
    Set environment variables to use development databases instead of production ones.
    This is needed to run the dbt build in the development environment, as it will use the correct
    databases for the development environment.
    """

    for environment_variable, value in DEV_ENVIRONMENT_VARIABLES.items():
        logging.info(
            f"Setting the value {value} to the environment variable {environment_variable}."
        )

        os.environ[environment_variable] = value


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


def download_manifest():
    """
    Download the latest manifest from S3 using the version ID from Airflow Variable.
    This is used to refresh the models on the development environment after a deployment.
    """
    log.info("Downloading manifest")

    prefix = "airflow/dags/dbt/target/"
    file_name = "manifest.json"
    s3_bucket = Variable.get("s3_bucket")
    s3 = S3Interface()
    latest_version = get_latest_manifest_version(s3_bucket, prefix, file_name)
    version_id = Variable.get("s3_manifest_version_id")
    extra_args = {"VersionId": version_id if version_id else latest_version}

    log.info(f"Latest Manifest version on s3: {latest_version}")
    log.info(f"Downloading state manifest... s3 version: {extra_args.get('VersionId')}")

    create_directory(DEST_DIR)
    s3.get_conn().download_file(
        s3_bucket, prefix + file_name, DEST_DIR + file_name, ExtraArgs=extra_args
    )
    log.info(
        f"State manifest downloaded to {DEST_DIR}. s3 version: {extra_args.get('VersionId')}"
    )

    return latest_version


def run_comparison(context):
    """
    Runs a comparison between current vs a previous manifest state.
    Returns a dictionary with the following keys:
        - run: list of models that need to be run
        - seed: list of seeds that need to be run
        - snapshot: list of snapshots that need to be run
        - s3_manifest_version_id: the latest version id of the manifest on s3
    """
    import json

    s3_manifest_version_id = download_manifest()
    comparison_command = [
        "dbt",
        "ls",
        "--resource-types",
        "model",
        "snapshot",
        "seed",
        "-q",
        "--select",
        "state:modified",
        "--state",
        DEST_DIR,
        "--target",
        "dev_refresh",
        "--output",
        "json",
        "--output-keys",
        "name",
        "resource_type",
    ]

    changed_nodes = DbtCoreHook().run_dbt_command(" ".join(comparison_command), context=context)
    changed_nodes = [
        json.loads(line)
        for line in changed_nodes["dbt_command_output"].splitlines()
        if line
    ]

    snaphots = []
    seeds = []
    models = []

    for node in changed_nodes:
        if node["resource_type"] == "model":
            models.append(node["name"])
        elif node["resource_type"] == "seed":
            seeds.append(node["name"])
        elif node["resource_type"] == "snapshot":
            snaphots.append(node["name"])
        else:
            log.warning(f"Unknown resource type: {node['resource_type']}")
    log.info(
        f"Found {len(models)} models, {len(seeds)} seeds, and {len(snaphots)} snapshots"
    )
    return {
        "run": models,
        "seed": seeds,
        "snapshot": snaphots,
        "s3_manifest_version_id": s3_manifest_version_id,
    }

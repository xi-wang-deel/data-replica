import json
import os

from collections import namedtuple
from collections.abc import Iterable
from typing import Optional, List, Tuple, Union

from airflow import DAG
from airflow.models import Variable, TaskInstance
from airflow.models.dag import DagContext
from airflow.utils.task_group import TaskGroup
from airflow.models.taskmixin import TaskMixin
from airflow.models.baseoperator import BaseOperator
from airflow.exceptions import AirflowException
from deel_custom_packages.utils.airflow_utils import log
from deel_custom_packages.utils.dbt_log_parser import DBTLogParser
from deel_custom_packages.utils.aws_utils import S3Interface, download_file_from_s3
from deel_custom_packages.operators.bash import CustomBashOperator
from deel_custom_packages.utils.os_utils import OSUtils

DBT_HOME = Variable.get("dbt_home", None)
DBT_CONFIG = f"--profiles-dir {DBT_HOME} --project-dir {DBT_HOME}"


def add_dbt_to_path():
    """
    Adds the dbt virtual environment's site-packages directory to the Python path.

    This function ensures that dbt commands can be executed by modifying the
    `sys.path` to include the site-packages directory of the virtual environment
    where dbt is installed. It retrieves the virtual environment path from the
    `DBT_VENV_PATH` environment variable.

    Raises:
        AirflowException: If the `DBT_VENV_PATH` environment variable is not set.

    Logs:
        Logs the addition of the virtual environment's site-packages directory
        to the Python path.
    """

    import sys

    venv_path = os.getenv("DBT_VENV_PATH")
    if not venv_path:
        raise AirflowException("DBT_VENV_PATH environment variable is not set.")

    # Add the virtual environment's site-packages to sys.path
    venv_site_packages = f"{venv_path}/lib/python{sys.version_info.major}.{sys.version_info.minor}/site-packages"
    log.info(f"Inserting {venv_site_packages} to sys.path")

    if venv_site_packages not in sys.path:
        sys.path.insert(0, venv_site_packages)


def get_manifest():
    """
    Get manifest json
    """
    manifest_path = DBT_HOME + "/target/manifest.json"
    with open(manifest_path) as manifest_file:
        data = json.load(manifest_file)

    return data


def get_snapshot_tables_from_manifest():
    """
    Parses dbt's manifest.json file and finds all
    snapshot tables and keys.
    """
    manifest = get_manifest()
    dbt_snapshot_keys = {}
    for key, val in manifest["nodes"].items():
        if val["config"].get("materialized", "-") != "snapshot":
            continue
        table_name = val["name"]
        schema = val["schema"]
        database = val["database"]
        # full_table_name = f"{val['database']}.{val['schema']}.{val['name']}"
        unique_key = val["unrendered_config"]["unique_key"]
        dbt_snapshot_keys[table_name] = {
            "schema": schema,
            "database": database,
            "unique_key": unique_key,
        }
    return dbt_snapshot_keys


def dbt_post_execution_callback(
    context,
    send_failure_alerts: bool = True,
    wipe_target_path: bool = True,
    dbt_target_path: str = None,
):
    """
    A callback function which is invoked after DbtCore Operator executions
    this method will call the send_dbt_failures method from Slack utils package
    as well as remove the dbt target path assets.

    Args:
        send_failure_alerts (bool): When true invoke the send_dbt_failures method.
        wipe_target_path (bool): When true clean the assets generated in the dbt target folder.
        dbt_target_path (str): The custom dbt target path, when not set it will be replaced by
                               {os.getenv("DBT_TARGET_PATH")}/{ti.dag_id}.

    Returns:
        None
    """
    # Imported inner method due to circular references, these classes must be reviewed
    from deel_custom_packages.utils.slack_utils import slack

    log.info("Executing dbt post execution callback.")

    ti: TaskInstance = context["task_instance"]
    dbt_target_path = (
        dbt_target_path
        if dbt_target_path
        else f'{os.getenv("DBT_TARGET_PATH")}/{ti.dag_id}/{ti.task_id}'
    )

    if send_failure_alerts:
        log.info(
            "Calling dbt post execution send_dbt_failure_alert function form slack utils."
        )

        slack.send_dbt_failure_alert(
            context=context,
            use_custom_dbt_target_path=True,
            custom_dbt_target_path=dbt_target_path,
        )

    if wipe_target_path:
        log.info(f"Cleaning dbt outputs after execution from {dbt_target_path}.")

        OSUtils.remove_directory(path=dbt_target_path)


class DbtTaskGenerator(TaskMixin):
    """
    A Task that uses the dbt manifest.json file to map all the task dependencies.

    :param dag: a parent Airflow DAG where the dbt taks belong.
    :type dag: Airflow DAG.

    :param tag: one or more dbt tags.
    :type tag: string or list[str].

    :param execution_timeout: time for the execution to timeout.
    :type execution_timeout: time_delta.
    """

    parent_ui_color = "#DBE0E6"
    wanted_objects = set(["model", "snapshot"])
    dbt_command = "build -s"

    def __init__(
        self,
        dag: Optional[DAG] = None,
        tag: Optional[Union[str, Iterable]] = None,
        **kwargs,
    ):
        super().__init__()
        self.dag = dag or DagContext.get_current_dag()
        self.tag = (
            tag
            if isinstance(tag, Iterable) and not isinstance(tag, str)
            else tag.split()
        )
        self.kwargs = kwargs

        self.data = get_manifest()
        self.nodes = self._filter_nodes()
        self.dbt_tasks = self._prep_tasks()

    def __call__(
        self,
        upstream: Union[BaseOperator, dict] = None,
        downstream: BaseOperator = None,
    ) -> None:
        return self.map_tasks(upstream, downstream)

    def map_tasks(
        self,
        upstream: Union[BaseOperator, dict] = None,
        downstream: BaseOperator = None,
    ) -> None:
        """
        Creates all of the DAG's mappings

        :param upstream: upstream tasks to the dbt models.
        :type dag: Airflow Task or a dict(dbt_tag: task).
            This param also takes a list of upstream tasks for a given dbt tag -> dict(dbt_tag: [tasks]).

        :param downstream: downstream task to the dbt models.
        :type dag: Airflow Task.
        """

        if downstream:
            dependencies = set()
        node_names = set(n.name for n in self.nodes)

        for node in self.nodes:
            # Set all model -> model dependencies
            upstream_nodes = self.data["nodes"][node.name]["depends_on"]["nodes"]

            for upstream_node in upstream_nodes:
                if (
                    upstream_node.split(".")[0] in self.wanted_objects
                    and upstream_node in node_names
                ):
                    self.dbt_tasks[upstream_node] >> self.dbt_tasks[node.name]

                    if downstream:
                        dependencies.add(upstream_node)

            # Set upstream nodes
            if upstream and not [up for up in upstream_nodes if up in node_names]:
                if isinstance(upstream, dict):
                    upstream >> self.dbt_tasks[node.name]
                elif isinstance(upstream.get(node.tag), Iterable):
                    [up >> self.dbt_tasks[node.name] for up in upstream.get(node.tag)]
                else:
                    upstream.get(node.tag) >> self.dbt_tasks[node.name]

        # Set downstream nodes
        if downstream:
            for node in self.nodes:
                if node.name not in dependencies:
                    self.dbt_tasks[node.name] >> downstream

        return

    def _make_dbt_task(self, node: str, dbt_cmd: str) -> CustomBashOperator:
        """Returns an Airflow operator build an individual object"""
        obj_name = node.split(".")[-1]

        return CustomBashOperator(
            task_id=node.replace(".snowflake", ""),
            bash_command=f"dbt --use-experimental-parser --no-write-json {dbt_cmd} {obj_name} {DBT_CONFIG}",
            dag=self.dag,
            **self.kwargs,
        )

    def _prep_tasks(self) -> dict:
        """Returns a dict containing the dbt operators"""
        with TaskGroup(
            group_id="dbt_" + ("-".join(self.tag) + "_" if self.tag else "") + "group",
            dag=self.dag,
            ui_color=self.parent_ui_color,
        ) as self.parent_group:
            return {
                node.name: self._make_dbt_task(node.name, self.dbt_command)
                for node in self.nodes
            }

    def _filter_nodes(self) -> List[Tuple[str, str]]:
        """Filter wanted dbt objects based on the tags"""
        nodes = namedtuple("nodes", "name tag")
        wanted_nodes = []

        for node in self.data["nodes"].keys():
            if node.split(".")[0] in self.wanted_objects:
                if not self.tag:
                    wanted_nodes.append(nodes(node, ""))
                else:
                    [
                        wanted_nodes.append(nodes(node, tag))
                        for tag in self.tag
                        if tag in self.data["nodes"][node]["tags"]
                    ]

        return wanted_nodes


def parse_dbt_run_log(dbt_target):
    """
    finds errors in dbt run log
    Keyword arguments:
    dbt_target: Location where the dbt jsons will be written. should be a location in the tmp/ in MWAA.
    Returns: A pandas data frame containing failed models and respective slack channel.
    """

    manifest_file_path = f"{dbt_target}/manifest.json"
    run_results_file_path = f"{dbt_target}/run_results.json"
    parser = DBTLogParser(manifest_file_path, run_results_file_path)
    data = parser.dbt_log_parser()
    return data


def upload_dbt_log_to_s3(dbt_log_path: str):
    """
    This function takes the dbt log file path in Airflow and writes the dbt.log file to S3 on run-end
    """
    try:
        s3 = S3Interface()
        s3.write(file_path=dbt_log_path + "/dbt.log", key_folder="/staging/dbt_logs")

        return log.info("dbt.log file successfully written to S3")

    except Exception as e:
        log.error(f"Error writing dbt.log to S3: {str(e)}")
        return False


def get_manifest_generated_timestamp(manifest_path):

    if os.path.exists(manifest_path):
        log.info("manifest exists, opening the file...")
        try:
            with open(manifest_path, "r") as file:
                manifest = json.load(file)
        except json.JSONDecodeError as e:
            log.info(f"Error decoding JSON: {e}")
            return None
        except Exception as e:
            log.info(f"An error occurred: {e}")
            return None

        log.info(
            f"The {manifest_path} file was generated at: {manifest.get('metadata', {}).get('generated_at')}"
        )

    else:
        log.info(f"manifest.json was not found in {manifest_path}")


def download_latest_manifest():
    """
    Downloads the latest manifest from S3 to DBT_TARGET_PATH, replacing the current version if exists.

    """
    dbt_path = os.getenv("DBT_TARGET_PATH")
    s3_path = "airflow/dags/dbt/target/"
    local_path = dbt_path + "/"
    file_name = "manifest.json"
    local_file = local_path + file_name
    get_manifest_generated_timestamp(local_file)
    log.info(f"downloading {file_name} from {s3_path} to {local_path}")
    download_file_from_s3(s3_path=s3_path, local_path=local_path, file_name=file_name)
    get_manifest_generated_timestamp(local_file)

import subprocess
import logging
import yaml
import os

import deel_custom_packages.utils.os_utils as os_utils

from datetime import datetime, timezone


class EstuaryFlowHook():
    """
    This is an Airflow Hook created to interact with Estuary Flow, through Estuary
    Flow CLI. This class is bash based because currently Estuary has only a CLI based
    intgration.

    To make it work you must have the Estuary CLI installed and configured to your Airflow
    environment, following the official document. Link: https://docs.estuary.dev/concepts/flowctl/
    you also must have the environment variable set FLOW_AUTH_TOKEN and it's value must be a Estuary
    refresh token, which can be generated in your Estuary's interface going to Admin > CLI > Refresh Token.

    Args:
        None
    """

    def __init__(self):
        self.logger = logging.getLogger("airflow.task")

    def __create_temporary_directory(self) -> str:
        """
        This function returns a temporary path at /tmp that will stores the Estuary connectors'
        specs after creating the directory at the returned path.

        Returns:
            str: Returns a string containing the Temporary path to store connector specs.
        """
        self.logger.info("EstuaryFlowHook.__create_temporary_directory Creating Estuary Flow temporary directory.")

        temp_directory_path = (
            f"/tmp/estuary-flow/info/collection-specs/{datetime.now(timezone.utc).strftime('%Y%M%d%H%m%s%f')}"
        )

        os_utils.create_directory(temp_directory_path)

        return temp_directory_path

    def __execute_command(self, estuary_flow_command: str, silent: bool = False) -> bool:
        """
        This function is responsible for handling the flowctl commands
        and giving the right feedback according to the execution results.

        Args:
            estuary_flow_command (str): Estuary Flow flowctl command line.
            silent (bool): A boolean flag which when set to false will make the pipeline to print
                                the flowctl command output.

        Returns:
            bool: Returns a boolean flag which is true when the operation was successfully executed.
        """

        if not os.environ.get("FLOW_AUTH_TOKEN", None):
            raise RuntimeError(
                "The required environment variable FLOW_AUTH_TOKEN was not set, please, check it and try again."
            )

        if not estuary_flow_command.startswith("flowctl"):
            raise AttributeError(
                f"The flowctl command must starts with flowctl. Actual command: {estuary_flow_command}."
            )

        process = subprocess.Popen(
            args=estuary_flow_command,
            shell=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE
        )

        if not silent:
            for stdout_line in iter(process.stdout.readline, b''):
                self.logger.info(stdout_line.decode('utf-8').strip())

        error_message = process.stderr.read().decode('utf-8').strip()
        return_code = process.wait()

        if return_code:
            raise RuntimeError(
                "There was an error during the Flow ctl command execution. "
                f"Details: Error Code: {return_code} - {error_message}"
            )

        return True

    def __pull_estuary_objects_spec(self, flow_objects_prefixes: list[str]) -> tuple[dict, dict]:
        """
        This function is responsible for pulling Estuary's assets informations through Estuary's connector.

        Args:
            flow_objects_prefixes (str): The Estuary flow object prefixes.

        Returns:
            tuple[dict, dict]: A tuple of dictionaries containing collections and materializations info.
        """

        try:
            self.logger.info(f"Pulling info from Estuary assets. Flow objects prefix filter: {flow_objects_prefixes}.")

            collection_specs_temporary_path = self.__create_temporary_directory()

            flow_objects_prefixes = (
                f"--prefix {' --prefix '.join(flow_objects_prefixes)}" if flow_objects_prefixes else ''
            )

            pull_collection_spec_command = f"""
                flowctl catalog pull-specs --flat --collections true --materializations true --overwrite --target {collection_specs_temporary_path}/flow.yaml {flow_objects_prefixes}  # noqa: E501
            """

            self.__execute_command(
                estuary_flow_command=pull_collection_spec_command.strip()
            )

            with open(f"{collection_specs_temporary_path}/flow.yaml", mode='rb') as file:
                collections_config = yaml.safe_load(stream=file)

            if not collections_config:
                return {}, {}

            return collections_config.get("collections", {}), collections_config.get("materializations")

        except Exception as ex:
            raise RuntimeError(
                "EstuaryFlowHook.__pull_estuary_objects_info "
                f"There was an error in the Estuary collections spec pull. Details: {ex}."
            )
        finally:
            os_utils.delete_files(["*"], directory=collection_specs_temporary_path)

    def get_collection_primary_keys(self, collection_prefix: str, materialization_prefix: str) -> dict:
        """
        This function returns the estuary collection primary keys according to the specified
        collection and materialization prefixes.

        Args:
            collection_prefix (str): The target collection prefix to reduce estuary searching range.
            materialization_prefix (str): The targer materialization prefix to reduce estuary searching range.

        Returns:
            dict: A dictionary containing estuary's collections primary keys.
        """

        self.logger.info("EstuaryFlowHook.get_collection_primary_keys Getting Estuary collections primary Keys.")

        estuary_primary_keys: dict = {}

        try:
            estuary_collections, estuary_materializatons = self.__pull_estuary_objects_spec(
                flow_objects_prefixes=[
                    collection_prefix,
                    materialization_prefix
                ]
            )

            snowflake_materialization_bindings = (
                [
                    binding
                    for materialization in estuary_materializatons.values()
                    for binding in materialization["bindings"]
                ]
            )

            for binding in snowflake_materialization_bindings:

                materialization_schema = binding.get("resource", {}).get("schema", "").upper()
                materialization_table = binding.get("resource", {}).get("table", "").upper()

                materialization_source = binding.get("source", {})

                # This if exists because sometimes Estuary's CLI returns dicts and sometimes strings for this attribute
                if isinstance(materialization_source, dict):
                    materialization_source = materialization_source.get("name", "")

                materialization_primary_keys = estuary_collections.get(materialization_source, {}).get("key", [])

                if materialization_schema not in estuary_primary_keys.keys():
                    estuary_primary_keys[materialization_schema] = {}

                estuary_primary_keys[materialization_schema][materialization_table] = materialization_primary_keys
        except Exception as ex:
            raise RuntimeError(
                f"Error when getting Estuary collection Primary Keys. Details: {ex}"
            )

        return estuary_primary_keys

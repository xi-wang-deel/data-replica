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

        self.deel_default_data_plane = "ops/dp/private/deel/aws-eu-west-1-c1"

    def __load_yaml_file(self, path: str, read_mode: str = 'rb') -> dict:
        """
        This functions reads yaml files and returns
        objects according to the yaml files content.

        Args:
            path (str): The target Yaml File Path.
            read_mode (str): The yaml file reading mode.

        Returns:
            dict: A dicitonary containing the YAML file content.
        """

        with open(path, mode=read_mode) as file:
            file_content: dict = yaml.safe_load(stream=file)

        return file_content

    def __create_temporary_directory(self, subpath: str) -> str:
        """
        This function returns a temporary path at /tmp that will stores the Estuary connectors'
        specs after creating the directory at the returned path.

        Returns:
            str: Returns a string containing the Temporary path to store connector specs.
        """

        temp_directory_path = (
            f"/tmp/estuary-flow/info/{subpath}/{datetime.now(timezone.utc).strftime('%Y%M%d%H%m%s%f')}"
        )

        self.logger.info(
            "EstuaryFlowHook.__create_temporary_directory Creating Estuary Flow temporary directory. "
            f"Path: {temp_directory_path}."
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
        self.logger.info(
            f"Executing Estuary flowctl command: {estuary_flow_command}."
        )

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

    def __pull_estuary_objects_spec(
        self,
        temporary_path: str,
        flow_objects_prefixes: list[str],
        include_collections: bool = True,
        include_materializations: bool = True,
        include_captures: bool = True
    ) -> tuple[dict, dict, dict]:
        """
        This function is responsible for pulling Estuary's assets informations through Estuary's connector.

        Args:
            temporary_path (str): The temporary path where the pulled specs will be stored.
            flow_objects_prefixes (str): The Estuary flow object prefixes.
            include_collections (bool): A boolean value which when true retrieves
                                        the Estuary collections in the object specs.
            include_materializations (bool): A boolean value which when true retrieves the
                                             Estuary materializations in the object specs.
            include_captures (bool): A boolean value which when true retrieves the Estuary
                                     captures in the object specs.

        Returns:
            tuple[dict, dict, dict]: A tuple of dictionaries containing capture, materializations and collections info.
        """

        try:
            self.logger.info(f"Pulling info from Estuary assets. Flow objects prefix filter: {flow_objects_prefixes}.")

            flow_objects_prefixes = (
                f"--prefix {' --prefix '.join(flow_objects_prefixes)}" if flow_objects_prefixes else ''
            )

            normalized_include_captures = str(include_captures).lower()
            normalized_include_collections = str(include_collections).lower()
            normalized_include_materializations = str(include_materializations).lower()

            pull_collection_spec_command = f"""
                flowctl catalog pull-specs --flat --captures {normalized_include_captures} --collections {normalized_include_collections} --materializations {normalized_include_materializations} --overwrite --target {temporary_path}/flow.yaml {flow_objects_prefixes}  # noqa: E501
            """

            self.__execute_command(
                estuary_flow_command=pull_collection_spec_command.strip()
            )

            connector_specs: dict = self.__load_yaml_file(
                path=f"{temporary_path}/flow.yaml",
                read_mode="rb"
            )

            if not connector_specs:
                return {}, {}, {}

            captures: dict = connector_specs.get("captures", {})
            materializations: dict = connector_specs.get("materializations", {})
            collections: dict = connector_specs.get("collections", {})

            return captures, materializations, collections

        except Exception as ex:
            raise RuntimeError(
                "EstuaryFlowHook.__pull_estuary_objects_info "
                f"There was an error in the Estuary collections spec pull. Details: {ex}."
            )

    def get_connector_configurations(self, estuary_connector_name: str) -> dict:
        """
        This function retrieves the Estuary connector configurations according to the
        specified connector name.

        Args:
            estuary_connector_name (str): The Estuary connector name.

        Returns:
            dict: A dictionary containing the Estuary connector configurations
        """
        try:
            self.logger.info(f"Getting Estuary connector configurations. Connector Prefix: {estuary_connector_name}.")

            collection_specs_temporary_path: str = self.__create_temporary_directory(
                subpath="connector-specs"
            )

            captures, materializations, _ = self.__pull_estuary_objects_spec(
                temporary_path=collection_specs_temporary_path,
                flow_objects_prefixes=[estuary_connector_name],
                include_collections=False,
                include_materializations=False,
                include_captures=True
            )

            all_connectors: dict = {**captures, **materializations}

            for connector_name in all_connectors.keys():

                connector_config_path: str = (
                    all_connectors.get(connector_name, {}).get("endpoint", {}).get("connector", {}).get("config", None)
                )

                if connector_config_path:
                    self.logger.info(f"Loading Connector configuration file. Connector Prefix: {connector_name}.")

                    all_connectors[connector_name]["endpoint"]["connector"]["config"] = (
                        self.__load_yaml_file(
                            path=f"{collection_specs_temporary_path}/{connector_config_path}"
                        )
                    )

            return all_connectors
        except Exception as ex:
            raise ex
        finally:
            self.logger.info(f"Removing temporary files from {collection_specs_temporary_path}.")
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
            collection_specs_temporary_path: str = self.__create_temporary_directory(
                subpath="connector-specs"
            )

            _, materializatons, collections = self.__pull_estuary_objects_spec(
                temporary_path=collection_specs_temporary_path,
                flow_objects_prefixes=[
                    collection_prefix,
                    materialization_prefix
                ]
            )

            snowflake_materialization_bindings = (
                [
                    binding
                    for materialization in materializatons.values()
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

                materialization_primary_keys = collections.get(materialization_source, {}).get("key", [])

                if materialization_schema not in estuary_primary_keys.keys():
                    estuary_primary_keys[materialization_schema] = {}

                estuary_primary_keys[materialization_schema][materialization_table] = materialization_primary_keys
        except Exception as ex:
            raise RuntimeError(
                f"Error when getting Estuary collection Primary Keys. Details: {ex}"
            )
        finally:
            self.logger.info(f"Removing temporary files from {collection_specs_temporary_path}.")
            os_utils.delete_files(["*"], directory=collection_specs_temporary_path)

        return estuary_primary_keys

    def publish_estuary_connector(
        self,
        estuary_connector_name: str,
        connector_specs: dict,
        is_capture: bool = False,
        is_materialization: bool = False
    ) -> bool:
        """
        This function applies a Estuary connector configuration
        to Estuary's platform.

        Args:
            estuary_connector_name (str): The name to be set to the destination estuary connector.
            connector_specs (dict): A dicionary containing Estuary connector
                                specificaitons.
            is_capture (boolean): A boolean flag which when true means that the connector
                                that's being created is a capture connector.
            is_materialization (boolean): A boolean flag which when true means that the connector
                                  that's being created is a materialization connector.

        Returns:
            bool: A boolean value which is true when the operation is successfully executed.
        """

        self.logger.info(
            "Publishing Estuary connector changes. "
            f"Is Capture: {is_capture}. Is materialization: {is_materialization}."
        )

        try:
            collection_specs_temporary_path: str = self.__create_temporary_directory(
                subpath="connector-specs"
            )

            specifications_to_publish: dict = {
                "captures" if is_capture else "materializations": {
                    estuary_connector_name: connector_specs
                }
            }

            with open(f"{collection_specs_temporary_path}/flow.yaml", mode="+x", encoding="utf-8") as file:
                yaml.dump(
                    data=specifications_to_publish,
                    stream=file,
                    default_flow_style=False,
                    allow_unicode=True
                )

            flow_publish_command = f"""
                flowctl catalog publish \
                --source "{collection_specs_temporary_path}/flow.yaml" \
                --auto-approve \
                --default-data-plane {self.deel_default_data_plane} \
                --output json
            """

            return self.__execute_command(
                estuary_flow_command=flow_publish_command.strip()
            )
        except Exception as ex:
            raise RuntimeError(
                f"Error when publishing Estuary connector changes. Details: {ex}."
            )
        finally:
            self.logger.info(f"Removing temporary files from {collection_specs_temporary_path}.")
            os_utils.delete_files(["*"], directory=collection_specs_temporary_path)

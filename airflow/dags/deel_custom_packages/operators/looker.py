import os
import json

import deel_custom_packages.utils.snowflake_utils as snowflake

from datetime import datetime, timezone

from deel_custom_packages.hooks.looker_sdk_hook import LookerSDKHook
from deel_custom_packages.hooks.looker_sdk_hook import LookerDatasets

from deel_custom_packages.utils.os_utils import OSUtils

from airflow.models.baseoperator import BaseOperator

from concurrent.futures import ThreadPoolExecutor, as_completed


class LookerIngestionOperator(BaseOperator):
    """
        An Airflow operator responsible for handling
        Looker Data Ingestion Operations.

        Args:
            looker_base_url (str): Looker Instance base url.
            looker_credentials_client_id (str): Looker client id from looker auth credentials.
            looker_credentials_client_secret (str): Looker client secret from looker auth.

        Returns:
            LookerIngestionOperator: An instance of LookerIngestionOperator
    """

    template_fields = [
        "snowflake_database",
        "snowflake_schema",
        "snowflake_role",
        "snowflake_warehouse",
        "target_dataset",
        "temp_local_storage",
        "looker_requests_parameters",
        "overwrite"
    ]

    def __init__(
        self,
        looker_base_url: str,
        looker_credentials_client_id: str,
        looker_credentials_client_secret: str,
        snowflake_database: str,
        snowflake_schema: str,
        target_dataset: LookerDatasets,
        aws_staging_bucket: str = "deel-data",
        looker_requests_parameters: dict = {"timeout": 900},
        snowflake_role: str = "DEVELOPER",
        snowflake_warehouse: str = "DEV",
        temp_local_storage: str = "/tmp",
        overwrite: bool = True,
        **kwargs
    ):
        super().__init__(**kwargs)

        self.snowflake_tables = {
            LookerDatasets.ALL_DASHBOARDS: "looker_dashboards",
            LookerDatasets.DASHBOARD_ELEMENTS: "looker_dashboard_elements",
            LookerDatasets.ALL_BOARDS: "looker_boards",
            LookerDatasets.ALL_BOARD_SECTIONS: "looker_board_sections",
            LookerDatasets.ALL_BOARD_ITEMS: "looker_board_items",
            LookerDatasets.CONTENT_VALIDATION: "looker_content_validation"
        }

        self.target_dataset = target_dataset
        self.temp_local_storage = temp_local_storage

        self.snowflake_role = snowflake_role
        self.snowflake_warehouse = snowflake_warehouse

        self.snowflake_table_name = self.snowflake_tables[target_dataset]
        self.snowflake_schema = snowflake_schema
        self.snowflake_database = snowflake_database

        self.overwrite = overwrite

        self.__looker_hook = LookerSDKHook(
            looker_base_url=looker_base_url,
            looker_credentials_client_id=looker_credentials_client_id,
            looker_credentials_client_secret=looker_credentials_client_secret
        )

        self.looker_requests_parameters = looker_requests_parameters

        self.aws_staging_bucket = aws_staging_bucket

    def __write_temp_file(self, data: dict, file_name: str, target_directory: str) -> str:
        """
            A private method responsible for writing the temporary files on Airflow's local
            storage.

            Args:
                data (dict): A dictionary containing the handled data.
                file_name (str): The target local file name.
                target_directory (str): The target local directory name.

            Returns:
                str: A string containing the local file full path.
        """

        file_timestamp = datetime.now(timezone.utc).strftime("%Y%m%d%H%M%S%s%f")

        file_name = f"{file_name}_{file_timestamp}.json"
        file_path = os.path.join(target_directory, file_name)

        self.log.debug(f"Writing files to the temporary directory. File: {file_path}")

        with open(file=file_path, mode="w") as file:
            json.dump(data, file)

        self.log.debug(f"The files have been written successfully to {file_path}")

        return file_path

    def __upload_files_to_snowflake(self, files: list[str], default_parallelism: int = 10) -> list[str]:
        """
            A private method responsible for uploading local data files to Snowflake
            internal stage.

            Args:
                files (list[str]): A list of strings containing the local data files location.
                default_parallelism (int): An integer value that defines how many upload threads
                                           we are going to release.

            Returns:
                list[str]: A list of Snowflake stage files path.
        """
        snowflake_stage_paths: list[str] = []

        def upload(local_file_path: str):
            self.log.info(
                f"Uploading temporary dashboard data files to Snowflake local stage. Files: {local_file_path}"
            )

            snowflake_staging_file_path = snowflake.put_file(
                local_file_path=local_file_path
            )

            self.log.info(f"File {local_file_path} successfully uploaded to Snowflake, cleaning local storage.")

            if os.path.exists(local_file_path):
                OSUtils.remove_file(local_file_path)

            return snowflake_staging_file_path

        with ThreadPoolExecutor(max_workers=default_parallelism) as staging_job:
            tasks = [
                staging_job.submit(
                    upload,
                    local_file_path=local_file_path
                )
                for local_file_path in files
            ]

            for staging_task in as_completed(tasks):
                if staging_task.exception():
                    self.log.warning(
                        "Error on uploading file to Snowflake Stage."
                    )

                    staging_job.shutdown(wait=True, cancel_futures=True)

                    for local_file_path in files:
                        self.log.info(f"Removing Files from local after ingestion fail. File: {local_file_path}.")

                        if os.path.exists(local_file_path):
                            OSUtils.remove_file(local_file_path)

                    self.__remove_files_from_snowflake(
                        snowflake_staging_files=snowflake_stage_paths,
                        default_parallelism=default_parallelism
                    )

                    raise RuntimeError(
                        "Error on uploading data to Snowflake staging stopping ingestion workers."
                        f"Details: {staging_task.exception()}"
                    )
                else:
                    snowflake_stage_paths.append(staging_task.result())

        return snowflake_stage_paths

    def __remove_files_from_snowflake(self, snowflake_staging_files: list[str], default_parallelism: int = 10) -> None:
        """
            A private method responsible for removing files from Snowflake internal Stage.

            Args:
                snowflake_staging_files (list[str]): A list of strings containing the Snowflake data files location.
                default_parallelism (int): An integer value that defines how many upload threads
                                           we are going to release.

            Returns:
                None
        """

        self.log.info("Removing files from Snowflake Staging area.")

        with ThreadPoolExecutor(max_workers=default_parallelism) as staging_job:
            for snowflake_staging_file in snowflake_staging_files:
                staging_job.submit(
                    snowflake.remove_file_from_stage,
                    filepath=snowflake_staging_file
                )

        staging_job.shutdown(wait=True)

        self.log.info("Staging files were successfully removed from Snowflake.")

    def __load_snowflake_data(
        self,
        snowflake_staging_files: list[str],
        file_format: str = "JSON",
        drop_first: bool = False
    ) -> None:
        """
            A private method responsible for loading the local cached data to Snowflake.

            Args:
                snowflake_staging_files (list[str]): A list of strings containing Snowflake staging files path.
                file_format (str): A string containing Snowflake's target file format.
                drop_first (bool): A boolean flag when true recreates the Snowflake table before loading data.

            Retutns:
                None
        """

        self.log.info(
            f"Creating Snowflake table {self.snowflake_database}.{self.snowflake_schema}.{self.snowflake_table_name}"
        )

        try:
            snowflake.create_table(
                db=self.snowflake_database,
                schema=self.snowflake_schema,
                table_name=self.snowflake_table_name,
                drop_first=drop_first,
                file_location=snowflake_staging_files[0],
                file_type="JSON",
                role=self.snowflake_role,
                warehouse=self.snowflake_warehouse,
            )

            files_to_copy = [
                os.path.basename(snowflake_staging_file) for snowflake_staging_file in snowflake_staging_files
            ]
            files_to_copy = "','".join(files_to_copy)

            snowflake_copy_statement = f"""
                --looker_ingestion_operator
                COPY INTO {self.snowflake_database}.{self.snowflake_schema}.{self.snowflake_table_name}
                FROM @~
                FILES = ('{files_to_copy}')
                FILE_FORMAT = (FORMAT_NAME = '{file_format}')
                MATCH_BY_COLUMN_NAME='CASE_INSENSITIVE'
            """

            result_statement = snowflake.execute_query(
                query=snowflake_copy_statement,
                role=self.snowflake_role,
                warehouse=self.snowflake_warehouse,
                returns_results=True
            )

            result_statement = result_statement[0]  # Get Snowflake Copy Into Results record

            if result_statement.get("status") == "LOADED":
                self.log.info(
                    "The data was successfully loaded to Snowflake."
                )
            else:
                raise RuntimeError(
                    "Error on loading data to Snowflake. Details: Snowflake COPY INTO statement status"
                    f"- {result_statement.get('status', 'UNKNOWN ERROR')}"
                )
        except Exception as e:
            raise e
        finally:
            self.log.info("Removing files from Snowflake Stage.")
            self.__remove_files_from_snowflake(
                snowflake_staging_files=snowflake_staging_files,
                default_parallelism=5
            )

    def __store_looker_data(
        self,
        data: dict
    ) -> None:
        """
            A private wrapper method responsible for executing the following operations:
            store ingested data locally, upload the data to Snowflake, persist data to
            Snowflake.

            Args:
                data (dict): A dictionary containing the ingested data.

            Returns:
                None
        """

        try:
            local_file_path = self.__write_temp_file(
                data=data,
                file_name=self.snowflake_table_name,
                target_directory=self.temp_local_storage
            )

            snowflake_staging_files = self.__upload_files_to_snowflake(
                files=[local_file_path]
            )

            self.__load_snowflake_data(
                snowflake_staging_files=snowflake_staging_files,
                file_format=f"{self.snowflake_database}.{self.snowflake_schema}.JSON_FORMAT_STRIP_ARRAY",
                drop_first=True
            )
        except Exception as e:
            self.log.warning(f"Failed to extract looker dashboards data. Details: {e}")

            if os.path.exists(local_file_path):
                self.log.info(
                    f"Removing temporary files after Looker Dashboards data Ingestion. File {local_file_path}."
                )
                OSUtils.remove_file(local_file_path)

            raise e

    def __get_persisted_looker_dashboards(self) -> list[str]:
        """
            A private function that queries Looker Dashboards persisted to
            Snowflake and return their IDs.

            Returns:
                list[str]: A list of strings containing looker's dashboards ids.
        """

        query: str = f"""
            -- looker_ingestion_operator
            SELECT ID
            FROM {self.snowflake_database}.{self.snowflake_schema}.{self.snowflake_table_name}
            ORDER BY ID;
        """

        results = snowflake.execute_query(
            query=query,
            returns_results=True,
            role=self.snowflake_role,
            warehouse=self.snowflake_warehouse
        )

        if len(results) > 0:
            return list(
                filter(
                    lambda value: value, [result["ID"] if str(result["ID"]).isdigit() else None for result in results]
                )
            )

        return results

    def __extract_looker_dashboards_data(self, timeout: int = 900) -> list[str]:
        """
            Extract looker Dashboards data through looker sdk hook
            which connects to looker through offical looker python
            sdk.

            Args:
                timeout (int): Looker requests timeout.

            Returns:
                list[str]: A list of persisted looker dashboards.
        """

        dashboards_data: dict = self.__looker_hook.get_dashboards(
            timeout=timeout
        )

        self.__store_looker_data(data=dashboards_data)

        return self.__get_persisted_looker_dashboards()

    def __cache_dashboard_elements_data(
        self,
        dashboards: list[int],
        current_batch: int = 0,
        total_batches: int = 0,
        timeout: int = 900
    ) -> str:
        """
            Extract Looker Dashboards elements through looker sdk hook
            which connects to looker through offical looker python
            sdk.

            Args:
                dashboards (int): A list of looker dashboards to extract elements data.
                current_batch (int): An integer value used for logging purposes that represents the
                                     current data chunk being processed.
                total_batches (int): An integer value used for logging purposes that represents the
                                     total data chunks to be processed.
                timeout (int): The looker request timeout in seconds.

            Returns:
                str: A string containing local temporary files path.
        """

        try:
            self.log.info(f"Caching looker dashboards elements data locally. File {current_batch} of {total_batches}.")

            dashboards_elements_data: dict = self.__looker_hook.get_dashboard_elements(
                dashboards=dashboards,
                timeout=timeout
            )

            local_file_path = self.__write_temp_file(
                data=dashboards_elements_data,
                file_name=self.snowflake_table_name,
                target_directory=self.temp_local_storage
            )

            self.log.info(f"Data was successfully cached on locally. File {current_batch} of {total_batches}.")

            return local_file_path

        except Exception as e:
            self.log.warning(f"Failed to extract looker dashboards data. Details: {e}")
            raise e

    def __extract_looker_dashboard_elements_data(
        self,
        dashboards: list[str],
        default_parallelist: int = 5,
        batch_size: int = 10,
        timeout: int = 900
    ) -> None:
        """
            A private funcion responsible for extracting and processing looker dashboards elements data.

            Args:
                dashboards (int): A list of looker dashboards to extract elements data.
                default_parallelist (int): The number of parallel processes to be released during
                                           dashboard elements ingestion and processing.
                batch_size (int): Amount of records to be queried on each chunk of data collection.
                timeout (int): The looker request timeout in seconds.

            Returns:
                None
        """

        # List of dashboards manually removed due to structural problems, this list must have temporary values,
        # to solve problems like Dashboard performance issues
        dashboards_blacklist = [3202]

        dashboards = eval(str(dashboards))
        dashboards = [dasboard_id for dasboard_id in dashboards if dasboard_id not in dashboards_blacklist]

        ready_files = []

        dashboard_batches = [
            ",".join(dashboards[batch : batch + batch_size]) for batch in range(0, len(dashboards) + 1, batch_size)
        ]

        with ThreadPoolExecutor(max_workers=default_parallelist) as thread:
            tasks = [
                thread.submit(
                    self.__cache_dashboard_elements_data,
                    dashboards=batch,
                    timeout=timeout,
                    total_batches=len(dashboard_batches),
                    current_batch=dashboard_batches.index(batch) + 1
                )
                for batch in dashboard_batches
            ]

            for cache_task in as_completed(tasks):

                if cache_task.exception():
                    self.log.warning(
                        "Error on ingesting Looker Dashboards elements data stopping ingestion workers."
                    )

                    thread.shutdown(wait=True, cancel_futures=True)

                    for file in ready_files:
                        self.log.info(f"Removing Files after dashboard elements ingestion fail. File: {file}.")
                        OSUtils.remove_file(file)

                    raise RuntimeError(
                        "Error on ingesting Looker Dashboards elements data stopping ingestion workers."
                        f"Details: {cache_task.exception()}"
                    )
                else:
                    ready_files.append(cache_task.result())

        if len(ready_files) > 0:

            snowflake_staging_files = self.__upload_files_to_snowflake(
                files=ready_files
            )

            self.__load_snowflake_data(
                snowflake_staging_files=snowflake_staging_files,
                file_format=f"{self.snowflake_database}.{self.snowflake_schema}.JSON_FORMAT_STRIP_ARRAY",
                drop_first=True
            )
        else:
            self.log.info("There are no files to load to Snowflake. Finishing execution.")

    def __extract_looker_boards_data(self, timeout: int = 900, **kwargs) -> None:
        """
            A private method responsible for extracing and processing
            looker boards data.

            Args:
                timeout (int): The looker request timeout in seconds.

            Returns:
                None
        """

        boards_data: dict = self.__looker_hook.get_all_boards(timeout=timeout, **kwargs)

        return self.__store_looker_data(data=boards_data)

    def __extract_looker_board_sections_data(self, timeout: int = 900, **kwargs) -> None:
        """
            A private method responsible for extracing and processing
            looker board sections data.

            Args:
                timeout (int): The looker request timeout in seconds.

            Returns:
                None
        """

        board_sections_data: dict = self.__looker_hook.get_all_board_sections(timeout=timeout, **kwargs)

        return self.__store_looker_data(data=board_sections_data)

    def __extract_looker_board_items_data(self, timeout: int = 900, **kwargs):
        """
            A private method responsible for extracing and processing
            looker board items data.

            Args:
                timeout (int): The looker request timeout in seconds.

            Returns:
                None
        """

        board_items_data: dict = self.__looker_hook.get_all_board_items(timeout=timeout, **kwargs)
        return self.__store_looker_data(data=board_items_data)

    def __extract_looker_content_validation_data(self, timeout: int = 900):
        """
            A private method responsible for extracing and processing
            looker content validation data.

            Args:
                timeout (int): The looker request timeout in seconds.

            Returns:
                None
        """

        content_validation_data: dict = self.__looker_hook.get_content_validation(timeout=timeout)

        return self.__store_looker_data(data=content_validation_data)

    def execute(self, context: dict):

        self.__looker_hook.looker_sdk_initialize()

        if self.target_dataset == LookerDatasets.ALL_DASHBOARDS:
            return self.__extract_looker_dashboards_data(**self.looker_requests_parameters)
        elif self.target_dataset == LookerDatasets.DASHBOARD_ELEMENTS:
            return self.__extract_looker_dashboard_elements_data(**self.looker_requests_parameters)
        elif self.target_dataset == LookerDatasets.ALL_BOARDS:
            return self.__extract_looker_boards_data(**self.looker_requests_parameters)
        elif self.target_dataset == LookerDatasets.ALL_BOARD_ITEMS:
            return self.__extract_looker_board_items_data(**self.looker_requests_parameters)
        elif self.target_dataset == LookerDatasets.ALL_BOARD_SECTIONS:
            return self.__extract_looker_board_sections_data(**self.looker_requests_parameters)
        elif self.target_dataset == LookerDatasets.CONTENT_VALIDATION:
            return self.__extract_looker_content_validation_data(**self.looker_requests_parameters)

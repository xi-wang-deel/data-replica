import re
import json

import hashlib as hs

from enum import Enum

from io import StringIO
from datetime import datetime

from airflow.hooks.base import BaseHook

from deel_custom_packages.hooks.services.slack.slack_sdk_hook import (
    SlackSDKHook
)

from deel_custom_packages.utils.aws_utils import S3Interface
from deel_custom_packages.utils.snowflake_utils import Snowflake
from deel_custom_packages.utils.snowflake_utils import execute_lazy_query


class ExtractMethods(Enum):
    FULL = 'full'
    INCREMENTAL = 'incremental'


class LoadMethods(Enum):
    FULL = 'full'
    APPEND = 'append'


class SlackIngestionHook(BaseHook):

    def __init__(
        self,
        slack_app_token: str,
        slack_app_signing_secret: str,
        snowflake_target_database: str,
        snowflake_target_schema: str,
        snowflake_role: str,
        snowflake_warehouse: str,
        snowflake_environment: str,
        slack_ingestion_start_date: datetime = datetime(2025, 1, 1, 0, 0, 0),
    ):
        """
        This Airflow Hook is responsible or ingesting Slack Data and Store it
        to Snowflake.

        Args:
            slack_app_token (str): Slack App Token for authentication.
            slack_app_signing_secret (str): Slack App Signing Secret for verification.
            snowflake_target_database (str): Snowflake target database.
            snowflake_target_schema (str): Snowflake target schema.
            slack_ingestion_start_date (datetime): Reference data ingestion start date for slack messages.
        Returns:
            SlackIngestionHook: An instance of the class SlackIngestionHook.
        """

        self.snowflake_connection = Snowflake(snowflake_env=snowflake_environment)
        self.snowflake_target_database = snowflake_target_database
        self.snowflake_target_schema = snowflake_target_schema
        self.snowflake_role = snowflake_role
        self.snowflake_warehouse = snowflake_warehouse
        self.snowflake_environment = snowflake_environment

        self.slack_app_token: str = slack_app_token
        self.slack_app_signing_secret: str = slack_app_signing_secret
        self.slack_default_oldest_message_timestamp: float = slack_ingestion_start_date.timestamp()
        self.slack_default_latest_message_timestamp: float = datetime.now().timestamp()

        self.channel_id_hash_salt: str = "SlackIngestionHook"

        self.staging_base_path: str = 'staging/slack'

        self.s3_interface: S3Interface = S3Interface()

        self.slack_sdk_hook: SlackSDKHook = SlackSDKHook(
            token=slack_app_token,
            signing_secret=slack_app_signing_secret
        )

    def __get_data_schema(self, collection_name: str) -> dict:
        """
        This function returns the staging file inferred schema

        Args:
            collection_name (str): The name of the slack collection.

        Returns:
            dict: A dicitionary containing the file fields and their respective types.
        """

        try:

            infer_schema_statement = f"""
                -- Airflow.SlackIngestionHook.__get_data_schema
                select
                    upper(column_name) as column_name,
                    upper(type) as column_type
                from table (
                    infer_schema(
                        location => '@{self.snowflake_target_database}.{self.snowflake_target_schema}.slack_api_stage/{collection_name}',
                        file_format => '{self.snowflake_target_database}.{self.snowflake_target_schema}.slack_api_json_format'
                    )
                )
            """  # noqa: E501

            results = self.snowflake_connection.execute_query(
                query=infer_schema_statement,
                returns_results=True,
                role=self.snowflake_role,
                warehouse=self.snowflake_warehouse
            )

            return {column['COLUMN_NAME']: column['COLUMN_TYPE'] for column in results}
        except Exception as ex:
            raise RuntimeError(
                f"Error while getting Staging data schema. Details: {ex}."
            )

    def __create_target_table_if_not_exists(self, snowflake_table: str, table_columns: dict) -> bool:
        """
        This function is responsible for creating the target Snowflake table if it not exists.

        Args:
            snowflake_table (str): The Snowflake target table name.
            table_columns (dict): The Snowflake target table columns.
        """

        try:

            table_columns_statement = map(lambda column: f"{column[0]} {column[1]}", table_columns.items())
            table_columns_statement = ",".join(table_columns_statement)

            create_table_statement = f"""
                -- Airflow.SlackIngestionHook.__create_target_table_if_not_exists
                create table if not exists {self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_table} (
                    {table_columns_statement}
                )
            """  # noqa: E501

            self.snowflake_connection.execute_query(
                query=create_table_statement,
                role=self.snowflake_role,
                warehouse=self.snowflake_warehouse
            )

            return True
        except Exception as ex:
            raise RuntimeError(
                f"Error when creating target Snowflake table. Details: {ex}."
            )

    def __delete_slack_messages(self, snowflake_target_table: str, channel_list: list[str]) -> bool:
        """
        This function deletes all slack messages from the
        the channels present in the provided channel list
        this function can be used for messages and threads
        data.

        Args:
            snowflake_target_table (str): Target Snowflake table from where
                the messages will be deleted.
            channel_list (list[str]): A list of slack channels to be wiped.

        Returns:
            bool: A boolean flag which is true when the operation is successfully
                executed.
        """
        try:

            channel_list_filter: list = map(
                lambda channel: f"'{channel['channel_id']}'", channel_list
            )

            channel_deletion_statement: str = f"""
                DELETE FROM {self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_target_table}
                WHERE channel_id in ({','.join(channel_list_filter)})
            """

            self.snowflake_connection.execute_query(
                query=channel_deletion_statement,
                role=self.snowflake_role,
                warehouse=self.snowflake_warehouse
            )

            return True
        except Exception as ex:
            raise RuntimeError(
                f"Error when deleting slack messages from Snowflake table {snowflake_target_table}. Details: {ex}."
            )

    def __add_missing_columns(self, snowflake_table: str, staging_columns: dict) -> bool:
        """
        This function adds new columns to the Snowflake target table if a new column is added
        to the dataset.

        Args:
            snowflake_table (str): The name of the target Snowflake table.
            staging_columns (dict): A dictionary containing the stage stored columns schema.

        Returns:
            bool: A boolean value which is true when the operation is successfully executed.
        """

        try:

            get_table_columns_statement = f"""
                -- Airflow.SlackIngestionHook.__add_missing_columns
                select
                    column_name,
                    data_type as column_type
                from {self.snowflake_target_database}.information_schema.columns
                where upper(table_name) = '{snowflake_table.upper()}'
                and upper(table_schema) = '{self.snowflake_target_schema.upper()}'
            """

            table_columns_result: list[dict] = self.snowflake_connection.execute_query(
                query=get_table_columns_statement,
                returns_results=True,
                role=self.snowflake_role,
                warehouse=self.snowflake_warehouse
            )

            tale_columns: dict = {column["COLUMN_NAME"]: column["COLUMN_TYPE"] for column in table_columns_result}

            missing_columns = staging_columns.keys() - tale_columns.keys()

            if len(missing_columns) == 0:
                self.log.info(
                    "There are no columns to add to "
                    f"{self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_table}."
                )
                return True

            for column in missing_columns:
                self.log.info(
                    f"Adding Snowflake Column {column} to the Snowflake table "
                    f"{self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_table}."
                )

                add_column_statement = f"""
                    -- Airflow.SlackIngestionHook.__add_missing_columns
                    alter table {self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_table}
                    add column if not exists {column} {staging_columns[column]};
                """

                self.snowflake_connection.execute_query(
                    query=add_column_statement,
                    role=self.snowflake_role,
                    warehouse=self.snowflake_warehouse
                )

            return True
        except Exception as ex:
            raise RuntimeError(
                f"Error on adding columns to the table "
                f"{self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_table}.  Details: {ex}."
            )

    def __copy_data_into_snowflake_table(
        self,
        snowflake_table: str,
        snowflake_stage: str,
        staging_pattern_expression: str,
        load_method: LoadMethods
    ) -> bool:
        """
        This function is responsible for copying the staged data into Snowflake.

        Args:
            snowflake_table (str): The name of the target Snowflake table.
            snowflake_stage (str): The name of the target Snowflake stage.
            collection_name (str): The name of the slack collection.
            load_method (LoadMethods): Load method used to push data to Snowflake.

        Returns:
            bool: A boolean value which is true when the operation was successfully executed.
        """

        try:
            self.log.info(
                "Copying data into Snowflake table "
                f"{self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_table}"
            )

            copy_into_statement = f"""
                -- Airflow.SlackIngestionHook.__copy_data_into_snowflake_table
                copy into {self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_table}
                from @{self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_stage}
                pattern = '{staging_pattern_expression}'
                match_by_column_name = CASE_INSENSITIVE
                force = {load_method == LoadMethods.FULL}
            """

            self.snowflake_connection.execute_query(
                query=copy_into_statement,
                role=self.snowflake_role,
                warehouse=self.snowflake_warehouse
            )

            return True
        except Exception as ex:
            raise RuntimeError(
                f"Error while copying data to Snowflake. Details: {ex}."
            )

    def __send_data_to_S3(self, data: list[dict], s3_prefix: str, file_name: str) -> str:
        """
        This function loads Slack staging data to S3 and returns the full path of the stored object.

        Args:
            data (list[dict]): A dictionary list containing the data to be copied to S3.
            s3_prefix (str): The target S3 Path Prefix.
            file_name (str): The target S3 file name.

        Returns:
            str: A string containing the stored object full path.
        """

        try:
            file_path: str = f"{self.staging_base_path}/{s3_prefix}"
            content_buffer: StringIO = StringIO()

            content_buffer.write(json.dumps(data))

            self.s3_interface.write_from_buffer(
                content=content_buffer,
                key_folder=file_path,
                file_name=file_name
            )

            return f"{file_path}/{file_name}"
        except Exception as ex:
            raise RuntimeError(
                f"Erro when uploading file to S3. Details: {ex}."
            )

    def __get_conversation_history_reference_timestamps(self, channel_list: list[str]) -> list[dict]:
        """
        This function is responsible for querying Snowflake to get the latest timestamp
        ingested for each Slack channel to work as reference for the ingestion processs.

        Args:
            channel_filter (str): Slack Ingestion Channel filter.

        Returns:
            list[dict]: A the list of last timestamps per channel.
        """
        self.log.info(f"Getting Slack Conversation History Reference Timestamps. Channel List: {channel_list}")

        normalized_channel_list = map(lambda channel: f"'{channel['channel_name']}'", channel_list)
        normalized_channel_list = ','.join(normalized_channel_list)

        snowflake_query: str = f"""
            select
                cm.channel_id,
                max(cm.ts) as oldest_reference,
                extract(
                    epoch_second from date_trunc('hour', current_timestamp() - INTERVAL '1 HOUR')::timestamp_tz
                ) as latest_reference
            from {self.snowflake_target_database}.{self.snowflake_target_schema}.messages cm
            where cm.channel_id in ({normalized_channel_list})
            group by cm.channel_id, latest_reference
        """

        return self.snowflake_connection.execute_query(
            query=snowflake_query,
            role=self.snowflake_role,
            warehouse=self.snowflake_warehouse,
            returns_results=True
        )

    def __get_conversations_replies_reference_timestamps(self, channel_list: list[str]):
        """
        This function returns a lazy generator containing channel conversations
        to look for replies including oldest and latest message references.

        Args:
            channel_list (list[str]): A list of string containing Slack channels.

        Returns:
            Generator: A generator containing query results.
        """
        self.log.info(f"Getting Slack Conversations Replies Reference Timestamps. Channel List: {channel_list}")

        normalized_channel_list = map(lambda channel: f"'{channel['channel_id']}'", channel_list)
        normalized_channel_list = ','.join(normalized_channel_list)

        snowflake_query: str = f"""
            with message_stats as (
                select
                    channel_id,
                    ts as thread_ts,
                    coalesce(reply_count, 0) as replies
                from {self.snowflake_target_database}.{self.snowflake_target_schema}.messages cm
            ),
            thread_stats as (
                select
                    channel_id,
                    thread_ts,
                    max(ts) as oldest_reference,
                    -- Subtract 1 to not consider the original message which is retrieved as well
                    count(*) - 1 as replies
                from {self.snowflake_target_database}.{self.snowflake_target_schema}.threads th
                group by 1, 2
            )

            select
                ms.channel_id,
                ms.thread_ts,
                ms.replies,
                coalesce(
                    ts.oldest_reference, '{self.slack_default_oldest_message_timestamp}'::float
                ) as oldest_reference,
                extract(
                    epoch_second from date_trunc('hour', current_timestamp() - INTERVAL '1 HOUR')::timestamp_tz
                ) as latest_reference,
            from message_stats ms
            left join thread_stats ts
                on ms.channel_id = ts.channel_id
                and ms.thread_ts = ts.thread_ts
            where ms.channel_id in ({normalized_channel_list})
            and coalesce(ms.replies, 0) > coalesce(ts.replies, 0)
        """

        yield from execute_lazy_query(
            snowflake_query=snowflake_query,
            snowflake_role=self.snowflake_role,
            snowflake_warehouse=self.snowflake_warehouse,
            environment=self.snowflake_environment,
            fetch_size=100
        )

    def get_slack_app_channels(
        self,
        channel_types: list[str] = ['public_channel'],
        channel_filter: str = None,
        discover_new_channels: bool = True
    ) -> list[dict]:
        """
        This function is reponsible for getting the Slack channels to which the slack App has
        joined.

        Args:
            channel_types (list[str]): A list of channel types to filter the channels.
                Default is ['public_channel'] which retrieves public channels.
            channel_filter (str): A regex expression used to filter the retrieved channels by name.

        Returns:
            list[dict]: A list of Slack channel names and ids to which the Slack App is a member.
        """
        self.log.info(
            f"Getting Slack Channels for the Given Slack APP. Channel Types: {channel_types}."
        )

        channels, _ = self.slack_sdk_hook.get_user_conversations(
            conversation_types=channel_types,
            exclude_archived=True,
            limit=100,
            get_all_results=True
        )

        if len(channels) == 0:
            self.log.warning(
                "There are no Slack Channels for the Given Slack APP. "
                f"Channel Types: {channel_types}. Returning an Empty Object."
            )
            return []

        channel_list: list[str] = list(
            map(
                lambda channel: {'channel_id': channel.get('id'), 'channel_name': channel.get('name_normalized')},
                channels
            )
        )

        self.log.info(
            f"Retrieved {len(channel_list)} Slack Channels for the Given Slack APP. Channel Types: {channel_types}."
        )

        if channel_filter:
            self.log.info(
                f"Applying channel pattern filtering to available Slack Channels. Pattern: {channel_filter}."
            )

            channel_list = list(
                filter(
                    lambda channel: re.search(channel_filter, channel['channel_name']),
                    channel_list
                )
            )

        if discover_new_channels:
            new_slack_channels: list[dict] = self.join_to_new_channels(
                current_user_channels=channel_list,
                channel_types=channel_types,
                channel_filter=channel_filter
            )

            channel_list.extend(new_slack_channels)

        self.log.info(
            f"Retrieved {len(channel_list)} Slack Channels for the Given Slack APP after filter apply."
            f" Channel Types: {channel_types}."
        )

        return channel_list

    def join_to_new_channels(
        self,
        current_user_channels: list[str],
        channel_types: list[str] = ['public_channel'],
        channel_filter: str = None
    ) -> list[dict]:
        """
        This function joins to the slack channels to which the user has access but is not in yet.

        Args:
            current_user_channels (list[str]): A list of channels on which the user is currently in.
            channel_types (list[str]): A list of channel types to check if the user is in.
                Default: ['public_channel'].
            channel_filter (str): Slack Ingestion Channel filter.

        Returns:
            list[dict]: A list of channels to which the user has joined.
        """

        self.log.info("Joining to the new Slack Channels.")

        channels, _ = self.slack_sdk_hook.get_conversations_list(
            conversation_types=channel_types,
            get_all_results=True
        )

        available_slack_channels: list[str] = list(
            map(
                lambda channel: {'channel_id': channel.get('id'), 'channel_name': channel.get('name_normalized')},
                channels
            )
        )

        if channel_filter:
            self.log.info(
                f"Applying channel pattern filtering to available Slack Channels. Pattern: {channel_filter}."
            )

            available_slack_channels = list(
                filter(
                    lambda channel: re.search(channel_filter, channel['channel_name']),
                    available_slack_channels
                )
            )

        new_channels: list[dict] = [
            channel for channel in available_slack_channels if channel not in current_user_channels
        ]

        if len(new_channels) == 0:
            self.log.info(
                "There are no new Slack channels to join. All good."
            )

            return []

        for new_channel in new_channels:
            self.log.info(f"Joining to slack channel {new_channel['channel_name']}")

            self.slack_sdk_hook.join_conversation(
                channel_id=new_channel['channel_id']
            )

        self.log.info(f"The user joined to {len(new_channels)} new Slack channels.")

        return new_channels

    def extract_conversations_history(
        self, channel_list: list[dict],
        extract_method: ExtractMethods = ExtractMethods.FULL
    ) -> str:
        """
        This function collects the slack messages from slack channels
        specified in the channel_list parameters. The slack App must be in
        the channels from where we are pulling the messages.

        Args:
            channel_list (list[dict]): Target Slack channels list from where the messages will be consumed.

        Returns:
            str: Returns a string containing the Snowflake file filter expression for the currently ingested data.
        """

        self.log.info(
            f"Starting the conversations history Ingestion process for {len(channel_list)} Slack channels. "
            f"Extract Method: {extract_method.value}."
        )

        is_incremental: bool = extract_method == ExtractMethods.INCREMENTAL
        stored_starting_intervals: set[str] = set()

        try:

            if is_incremental:
                conversations_reference_timestamps: list[dict] = (
                    self.__get_conversation_history_reference_timestamps(
                        channel_list=channel_list
                    )
                )

            for channel in channel_list:
                oldest_timestamp: float = self.slack_default_oldest_message_timestamp
                latest_timestamp: float = self.slack_default_latest_message_timestamp

                if is_incremental:
                    channel_reference_timestamps = list(
                        filter(
                            lambda record: record.get('CHANNEL_ID') == channel['channel_id'],
                            conversations_reference_timestamps
                        )
                    )

                    if len(channel_reference_timestamps) > 0:
                        latest_timestamp = channel_reference_timestamps[0]["LATEST_REFERENCE"]
                        oldest_timestamp = channel_reference_timestamps[0]["OLDEST_REFERENCE"]

                result, _ = self.slack_sdk_hook.get_conversations_history(
                    channel_id=channel['channel_id'],
                    start_timestamp=oldest_timestamp,
                    end_timestamp=latest_timestamp
                )

                if len(result) == 0:
                    self.log.info(
                        f"There are no messages to stage for channel {channel}. Oldest: {oldest_timestamp}. "
                        f"Latest: {latest_timestamp}."
                    )
                    continue

                hashed_channel_id: str = hs.sha256(channel['channel_id'].encode("utf-8")).hexdigest()
                formatted_oldest_timestamp: str = str(oldest_timestamp).replace('.', '_')

                stored_file: str = self.__send_data_to_S3(
                    data=result,
                    s3_prefix=f"conversations_history/channel_id={channel['channel_id']}" + (f"/from={formatted_oldest_timestamp}" if is_incremental else ""),  # noqa: E501
                    file_name=f"slack_conversations_history_{hashed_channel_id}_data.json"
                )

                stored_starting_intervals.add(formatted_oldest_timestamp)

                self.log.info(f"The file {stored_file} was successfully stored to S3 staging area.")

            self.log.info(f"Data successfully extracted from {len(channel_list)} channels.")

        except Exception as ex:
            raise ex

        return ".*./conversations_history/.*." + (f"/from=({'|'.join(stored_starting_intervals)})" if is_incremental else "") + "/.*.json.*."  # noqa: E501

    def extract_conversations_replies(self, channel_list: list[str]) -> str:
        """
        This function extracts the Slack conversations replies
        based on the messages that were stored to Snowflake.

        Args:
            channel_list (list[str]): A list of strings containing the channels
                to fetch the conversation replies.

        Returns:
            str: A list of S3 paths to be loaded into Snowflake
        """

        self.log.info(f"Starting the conversations replies Ingestion process for {len(channel_list)} Slack channels.")

        stored_starting_intervals: set[str] = set()

        try:

            # Implemented to Save Node memory due to object intensive operations
            replies_timestamp_references_gernerator = self.__get_conversations_replies_reference_timestamps(
                channel_list=channel_list
            )

            for replies_timestamp_reference in replies_timestamp_references_gernerator:

                for reply_timestamp_reference in replies_timestamp_reference:

                    channel_id: str = reply_timestamp_reference["CHANNEL_ID"]
                    thread_timestamp: str = reply_timestamp_reference["THREAD_TS"]
                    latest_timestamp: str = reply_timestamp_reference["LATEST_REFERENCE"]
                    oldest_timestamp: str = reply_timestamp_reference["OLDEST_REFERENCE"]

                    self.log.info(
                        f"Loading Conversation Replies from channel {channel_id}. "
                        f"Thread Timestamp: {thread_timestamp}. Oldest: {oldest_timestamp} Latest: {latest_timestamp}."
                    )

                    result, _ = self.slack_sdk_hook.get_conversation_replies(
                        channel_id=channel_id,
                        original_message_timestamp=thread_timestamp,
                        start_timestamp=oldest_timestamp,
                        end_timestamp=latest_timestamp
                    )

                if len(result) == 0:
                    self.log.info(
                        f"There are no messages to stage for channel {channel_id}. Oldest: {oldest_timestamp}. "
                        f"Latest: {latest_timestamp}."
                    )
                    continue

                hashed_channel_id: str = hs.sha256(channel_id.encode("utf-8")).hexdigest()
                hashed_thread_timestamp: str = hs.sha256(thread_timestamp.encode("utf-8")).hexdigest()

                formatted_oldest_timestamp: str = str(oldest_timestamp).replace('.', '_')
                formatted_thread_timestamp: str = str(thread_timestamp).replace('.', '_')

                stored_file: str = self.__send_data_to_S3(
                    data=result,
                    s3_prefix=f"conversations_replies/channel_id={channel_id}/thread_timestamp={formatted_thread_timestamp}/from={formatted_oldest_timestamp}",  # noqa: E501
                    file_name=f"slack_conversations_replies_{hashed_channel_id}_{hashed_thread_timestamp}_data.json"
                )

                stored_starting_intervals.add(formatted_oldest_timestamp)

                self.log.info(f"The file {stored_file} was successfully stored to S3 staging area.")

            self.log.info(f"Data successfully extracted from {len(channel_list)} channels.")

        except Exception as ex:
            raise ex

        return f".*./conversations_replies/.*./.*./from=({'|'.join(stored_starting_intervals)})/.*.json.*."

    def load_slack_data(
        self,
        s3_root_prefix: str,
        snowflake_target_table: str,
        channel_list: list[str],
        staging_pattern_expression: str,
        load_method: LoadMethods = LoadMethods.FULL
    ) -> bool:
        """
        This function persists the Slack collected Data to Snowflake
        using the provided staging pattern expression.

        Args:
            channel_list (list[str]): Snowflake Channel list referencing the channels that are being
                processed in the current round.
            staging_pattern_expression (str): Source data staging pattern expression.

        Returns:
            bool: A boolean flag which is true when the operation is successfully executed.
        """

        try:
            staging_schema = self.__get_data_schema(
                collection_name=s3_root_prefix
            )

            if len(staging_schema.keys()) == 0:
                raise RuntimeError(
                    "There is no valid schema to be inferred. Please check your staging data and try again."
                )

            self.__create_target_table_if_not_exists(
                snowflake_table=snowflake_target_table,
                table_columns=staging_schema
            )

            self.__add_missing_columns(
                snowflake_table=snowflake_target_table,
                staging_columns=staging_schema
            )

            if load_method == LoadMethods.FULL:
                self.log.info("Full data loading loading, removing channel messages before appending new data.")
                self.__delete_slack_messages(
                    snowflake_target_table=snowflake_target_table,
                    channel_list=channel_list
                )

            self.__copy_data_into_snowflake_table(
                snowflake_table=snowflake_target_table,
                snowflake_stage="slack_api_stage",
                staging_pattern_expression=staging_pattern_expression,
                load_method=load_method
            )

        except Exception as ex:
            raise ex

        return True

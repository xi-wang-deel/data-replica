import logging

from slack_bolt import App
from slack_sdk import WebClient
from slack_sdk.web.slack_response import SlackResponse
from slack_sdk.http_retry.builtin_handlers import RateLimitErrorRetryHandler
from slack_sdk.http_retry.builtin_interval_calculators import BackoffRetryIntervalCalculator


class SlackSDKHook:
    """
    An Airflow hook for interacting with the Slack APIs
    using the Slack Bolt SDK.

    Args:
        token (str): The Slack Bot User OAuth Token to be used for API calls.
        signing_secret (str, optional): The Slack App Signing Secret for verification.
            Defaults to None.

    Returns:
        SlackSDKHook: An instance of the SlackSDKHook class.
    """

    def __init__(self, token: str, signing_secret: str = None):
        self.app_instance = None

        self.__token = token
        self.__signing_secret = signing_secret

        self.__logger = logging.getLogger("airflow.task")

    def __get_slack_app(self) -> App:
        """
        A private function that initializes the Slack Bolt App instance
        if it has not been created yet, and returns the current instance
        to the function caller.

        Returns:
            App: An instance of the Slack Bolt App configured with the provided token.
        """
        self.__logger.info("Getting Slack App Instance.")

        if self.app_instance is None:
            self.__logger.info("There is no active Slack App Instance, initializing Slack App instance.")

            rate_limit_handler: RateLimitErrorRetryHandler = RateLimitErrorRetryHandler(
                max_retry_count=10,
                interval_calculator=BackoffRetryIntervalCalculator(backoff_factor=1.5)
            )

            self.app_instance = App(
                client=WebClient(
                    token=self.__token,
                    retry_handlers=[rate_limit_handler]
                ),
                signing_secret=self.__signing_secret
            )

            self.__logger.info("Slack App Instance initialized successfully.")

        return self.app_instance

    def get_conversations_list(
        self,
        conversation_types: list[str] = ['public_channel'],
        exclude_archived: bool = True,
        limit: int = 1000,
        get_all_results: bool = False,
        cursor: str = None,
        accumulator: list[dict] = None,
        current_iteration: int = 0
    ):
        """
        This function queries the existing slack channels to which the authenticated user has
        access to.

        Args:
            conversation_types (list[str]): A list of conversation types to filter the conversations.
                Default is ['public_channel'] which retrieves public channels.
            exclude_archived (bool): A boolean flag which when false returns all archived channels.
            limit (int): The maximum number of conversations to retrieve. Default is 1000.
            cursor (str, optional): The cursor for pagination. Default is None.
            get_all_results (bool): Whether to retrieve all results or just the first page. Default is False.
            accumulator (list[dict], optional): An accumulator for storing results across multiple calls.
            current_iteration (int): A parameter the limits the maximum iterations for big list of channels.
        """

        self.__logger.info(f"Retrieving Slack conversations list. Cursor Position: {cursor or 'First Page'} ")

        try:
            slack_app = self.__get_slack_app()

            response: SlackResponse = slack_app.client.conversations_list(
                cursor=cursor,
                exclude_archived=exclude_archived,
                limit=limit,
                types=conversation_types
            )

            cursor_next_position: str = response.data.get('response_metadata', {}).get('next_cursor', None)

            if accumulator:
                accumulator.extend(response.data.get('channels', []))
            else:
                accumulator = response.data.get('channels', [])

            if get_all_results and cursor_next_position and current_iteration < 100:
                return self.get_conversations_list(
                    conversation_types=conversation_types,
                    exclude_archived=exclude_archived,
                    limit=limit,
                    get_all_results=get_all_results,
                    cursor=cursor_next_position,
                    accumulator=accumulator,
                    current_iteration=current_iteration+1
                )

            if current_iteration == 100:
                self.__logger.info(
                    "There are too much conversations to ingest, finishing ingestion"
                    " round after 100 cursor iterations"
                )

            return accumulator, cursor_next_position

        except Exception as ex:
            raise RuntimeError(f"Failed to retrieve Slack conversations list. Details: {ex}")

    def get_user_conversations(
        self,
        conversation_types: list[str] = ['public_channel'],
        exclude_archived: bool = True,
        limit: int = 1000,
        cursor: str = None,
        user_id: str = None,
        get_all_results: bool = False,
        accumulator: list[dict] = None,
        current_iteration: int = 0
    ) -> tuple[list[dict], str]:
        """
        This method retrieves the list of conversations for a user, meaning that,
        it will return related to the channels the user is a member of.

        Args:
            conversation_types (list[str]): A list of conversation types to filter the conversations.
                Default is ['public_channel'] which retrieves public channels.
            exclude_archived (bool): Whether to exclude archived conversations. Default is True.
            limit (int): The maximum number of conversations to retrieve. Default is 1000.
            cursor (str, optional): The cursor for pagination. Default is None.
            user_id (str, optional): The user ID to filter conversations by. Default is None.
            get_all_results (bool): Whether to retrieve all results or just the first page. Default is False.
            accumulator (list[dict], optional): An accumulator for storing results across multiple calls.
            current_iteration (int): A parameter the limits the maximum iterations for big list of channels.
        Returns:
            dict: Returns a dictionary containg the list of user conversations.
        """""
        self.__logger.info(f"Retrieving Slack user conversations. Cursor Position: {cursor or 'First Page'}")

        try:
            slack_app = self.__get_slack_app()

            response: SlackResponse = slack_app.client.users_conversations(
                types=conversation_types,
                exclude_archived=exclude_archived,
                limit=limit,
                cursor=cursor,
                user=user_id
            )

            cursor_next_position: str = response.data.get('response_metadata', {}).get('next_cursor', None)

            if accumulator:
                accumulator.extend(response.data.get('channels', []))
            else:
                accumulator = response.data.get('channels', [])

            if get_all_results and cursor_next_position and current_iteration < 100:
                return self.get_user_conversations(
                    conversation_types=conversation_types,
                    exclude_archived=exclude_archived,
                    limit=limit,
                    cursor=cursor_next_position,
                    user_id=user_id,
                    get_all_results=get_all_results,
                    accumulator=accumulator,
                    current_iteration=current_iteration+1
                )

            if current_iteration == 100:
                self.__logger.info(
                    "There are too much user conversations to ingest, finishing ingestion"
                    " round after 100 cursor iterations"
                )

            return accumulator, cursor_next_position
        except Exception as ex:
            raise RuntimeError(f"Failed to retrieve Slack user conversations. Details: {ex}")

    def get_conversations_history(
        self,
        channel_id: str,
        start_timestamp: float = None,
        end_timestamp: float = None,
        limit: int = 999,
        cursor: str = None,
        accumulator: list[dict] = None,
        current_iteration: int = 0
    ) -> tuple[list[dict], str]:
        """
        This function retrieves the Slack conversations history through the endpoint
        conversations.history using the Slack bolt client.

        Args:
            channel_id (str): The slack channel id from where the messages will be pulled.
            start_timestamp (float): The starting unix timestamp from when the messages will be ingested.
            end_timestamp (float): The ending unix timestamp to when the messages will be ingested.
            limit (int): The maximum number of conversations to retrieve. Default is 1000.
            cursor (str, optional): The cursor for pagination. Default is None.
            accumulator (list[dict], optional): An accumulator for storing results across multiple calls.
            current_iteration (int): A parameter the limits the maximum iterations for big history channels.
        Returns:
            tuple[list[dict], str]: A tuple containing the API results and the last cursor respectivelly.
        """

        self.__logger.info(
            f"Retrieving Slack Messages from conversations.history. Channel ID: {channel_id}. Cursor: {cursor}"
            f" Oldest: {start_timestamp} Latest: {end_timestamp}."
        )

        try:
            slack_app = self.__get_slack_app()

            response: SlackResponse = slack_app.client.conversations_history(
                channel=channel_id,
                cursor=cursor,
                limit=limit,
                oldest=start_timestamp,
                latest=end_timestamp,
                inclusive=False  # Remove the timestamps that matches exactly to the lower bound timestamp
            )

            cursor_next_position: str = response.data.get('response_metadata', {}).get('next_cursor', None)

            messages: list[dict] = response.data.get('messages', [])

            messages = [
                {
                    **message,
                    "channel_id": channel_id,
                    "_filter_from": float(start_timestamp),
                    "_filter_to": float(end_timestamp)
                }
                for message in messages
            ]

            if accumulator:
                accumulator.extend(messages)
            else:
                accumulator = messages

            if cursor_next_position and current_iteration < 100:
                return self.get_conversations_history(
                    channel_id=channel_id,
                    start_timestamp=start_timestamp,
                    end_timestamp=end_timestamp,
                    limit=limit,
                    cursor=cursor_next_position,
                    accumulator=accumulator,
                    current_iteration=current_iteration+1
                )

            if current_iteration == 100:
                self.__logger.info(
                    "There are too much conversations history to ingest, finishing ingestion"
                    " round after 100 cursor iterations"
                )

            self.__logger.info(f"There are {len(accumulator)} messages collected from channel {channel_id}.")

            return accumulator, cursor_next_position
        except Exception as ex:
            raise RuntimeError(f"Failed to retrieve Slack conversations history. Details: {ex}")

    def get_conversation_replies(
        self,
        channel_id: str,
        original_message_timestamp: str,
        start_timestamp: float = None,
        end_timestamp: float = None,
        limit: int = 999,
        cursor: str = None,
        accumulator: list[dict] = None,
        current_iteration: int = 0
    ):
        """
        This function calls the slack conversations.replies API
        and fetches threads responses based on the provided original_message_tmestamp
        and the channel id.

        Args:
            channel_id (str): The slack channel id from where the messages will be pulled.
            original_message_timestamp (str): The unix timestamp of the original message to look for replies.
            start_timestamp (float): The starting unix timestamp from when the thread messages will be ingested.
            end_timestamp (float): The ending unix timestamp to when the thread messages will be ingested.
            limit (int): The maximum number of thread messages to retrieve. Default is 1000.
            cursor (str, optional): The cursor for pagination. Default is None.
            accumulator (list[dict], optional): An accumulator for storing results across multiple calls.
            current_iteration (int): A parameter the limits the maximum iterations for big history channels.
        """

        self.__logger.info(
            f"Retrieving Slack Thread Messages from conversations.replies. "
            f"Channel ID: {channel_id} Cursor: {cursor} Oldest: {start_timestamp} Latest: {end_timestamp} "
            f"Original Message Timestamp: {original_message_timestamp}."
        )

        try:
            slack_app = self.__get_slack_app()

            response: SlackResponse = slack_app.client.conversations_replies(
                channel=channel_id,
                ts=original_message_timestamp,
                cursor=cursor,
                inclusive=False,  # Remove the timestamps that matches exactly to the lower bound timestamp
                include_all_metadata=True,
                oldest=start_timestamp,
                latest=end_timestamp,
                limit=limit
            )

            cursor_next_position: str = response.data.get('response_metadata', {}).get('next_cursor', None)

            messages: list[dict] = response.data.get('messages', [])

            messages = [
                {
                    **message,
                    "channel_id": channel_id,
                    "_filter_from": float(start_timestamp),
                    "_filter_to": float(end_timestamp)
                }
                for message in messages
            ]

            if accumulator:
                accumulator.extend(messages)
            else:
                accumulator = messages

            if cursor_next_position and current_iteration < 100:
                return self.get_conversation_replies(
                    channel_id=channel_id,
                    original_message_timestamp=original_message_timestamp,
                    start_timestamp=start_timestamp,
                    end_timestamp=end_timestamp,
                    limit=limit,
                    cursor=cursor_next_position,
                    accumulator=accumulator,
                    current_iteration=current_iteration+1
                )

            if current_iteration == 100:
                self.__logger.info(
                    "There are too much conversations replies to ingest, finishing ingestion"
                    " round after 100 cursor iterations"
                )

            self.__logger.info(
                f"There are {len(accumulator)} replies collected from channel {channel_id} "
                f"and message {original_message_timestamp} starting at {start_timestamp}."
            )

            return accumulator, cursor_next_position
        except Exception as ex:
            raise RuntimeError(f"Failed to retrieve Slack conversations replies. Details: {ex}")

    def join_conversation(self, channel_id: str) -> bool:
        """
        This function calls the slack conversations.join API
        and the provided user token joins to the provided channel.

        Args:
            channel_id: str: The target slack channel id to which the
                user must join.

        Returns:
            bool: A boolean flag which is true when the bot successfully joins to the channel.
        """

        try:
            slack_app = self.__get_slack_app()

            response: SlackResponse = slack_app.client.conversations_join(
                channel=channel_id
            )

            return response.status_code == 200
        except Exception as ex:
            raise RuntimeError(f"There was an error when join to the Slack Channel. Details: {ex}.")

import logging

from slack_bolt import App
from slack_sdk.web.slack_response import SlackResponse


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

            self.app_instance = App(
                token=self.__token,
                signing_secret=self.__signing_secret
            )

            self.__logger.info("Slack App Instance initialized successfully.")

        return self.app_instance

    def get_user_conversations(
        self,
        conversation_types: list[str] = ['public_channel'],
        exclude_archived: bool = True,
        limit: int = 1000,
        cursor: str = None,
        user_id: str = None,
        get_all_results: bool = False,
        accumulator: list[dict] = None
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

            if get_all_results and cursor_next_position:
                return self.get_user_conversations(
                    conversation_types=conversation_types,
                    exclude_archived=exclude_archived,
                    limit=limit,
                    cursor=cursor_next_position,
                    user_id=user_id,
                    get_all_results=get_all_results,
                    accumulator=accumulator
                )

            return accumulator, cursor_next_position
        except Exception as ex:
            raise RuntimeError(f"Failed to retrieve Slack user conversations. Details: {ex}")

from deel_custom_packages.hooks.api_hook import BaseApiHook
from deel_custom_packages.utils.aws_utils import Secrets


class OpenReplayHook(BaseApiHook):
    """
    OpenReplayHook is a custom hook that interacts with the Open Replay API.
    Attributes:
        host (str): The base URL for the Front API.
        token (str): The API token for authenticating requests.
        headers (dict): The headers used for the API requests, including the authorization token.
    Methods:
        __init__(*args, **kwargs): Initializes the OpenReplayHook with the specified arguments and keyword arguments.
    """

    def __init__(self, *args, **kwargs):
        host = "https://openreplay-new.deel.tools/"
        token = Secrets.get_secret("OPENREPLAY_AUTH_HEADER")
        headers = {
            "authorization": token,
        }

        super().__init__(host=host, headers=headers, *args, **kwargs)

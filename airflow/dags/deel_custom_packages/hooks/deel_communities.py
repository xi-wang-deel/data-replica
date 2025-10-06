from deel_custom_packages.hooks.api_hook import BaseApiHook
from deel_custom_packages.utils.aws_utils import Secrets
import json


class DeelCommunitiesHook(BaseApiHook):
    """
    DeelCommunitiesHook is a custom hook that interacts with the CaptiveIQ API.
    Attributes:
        host (str): The base URL for the CaptiveIQ API.
        token (str): The API token for authenticating requests.
        headers (dict): The headers used for the API requests, including the authorization token.
    Methods:
        __init__(*args, **kwargs):Initializes the DeelCommunitiesHook with the specified arguments and keyword arguments
    """

    def __init__(self, *args, **kwargs):
        host = "https://api.lithium.com/"
        credentials = json.loads(
            Secrets.get_secret(secret_id="API_DEEL_COMMUNITIES", secret_name="deel-data-platform-api")
        )
        token = credentials["token"]
        client_id = credentials["client_id"]
        headers = {"client-id": client_id, "Accept": "text/csv"}
        auth = (token, "")

        super().__init__(host=host, headers=headers, auth=auth, *args, **kwargs)

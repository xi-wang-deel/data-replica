from deel_custom_packages.hooks.api_hook import BaseApiHook
from deel_custom_packages.utils.aws_utils import Secrets
import json


class AirwallexHook(BaseApiHook):
    """
    AirwallexHook is a custom hook that interacts with the Airwallex API.
    Attributes:
        host (str): The base URL for the Airwallex API.
        headers (dict): The headers used for the API requests, including the authorization token.
    Methods:
        __init__(*args, **kwargs): Initializes the AirwallexHook with the specified arguments and keyword arguments.
    """

    def __init__(self, *args, **kwargs):
        host = "https://api.airwallex.com"
        wait_time = 60
        credentials = json.loads(
            Secrets.get_secret(secret_id="API_AIRWALLEX", secret_name="deel-data-platform-api")
        )
        headers = {
            "x-client-id": credentials["client_id"],
            "x-api-key": credentials["api_key"],
        }

        super().__init__(host=host, headers=headers, wait_time=wait_time, *args, **kwargs)

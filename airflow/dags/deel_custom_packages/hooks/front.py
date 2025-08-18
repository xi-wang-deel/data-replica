from deel_custom_packages.hooks.api_hook import BaseApiHook
from deel_custom_packages.utils.aws_utils import Secrets


class FrontHook(BaseApiHook):
    """
    FrontHook is a custom hook that interacts with the CaptiveIQ API.
    Attributes:
        host (str): The base URL for the Front API.
        token (str): The API token for authenticating requests.
        headers (dict): The headers used for the API requests, including the authorization token.
    Methods:
        __init__(*args, **kwargs): Initializes the FrontHook with the specified arguments and keyword arguments.
    """

    def __init__(self, *args, **kwargs):
        host = "https://api2.frontapp.com/"
        token = Secrets.get_secret(secret_id="API_FRONT_TOKEN", secret_name="deel-data-platform-api")
        headers = {
            "accept": "application/json",
            "content-type": "application/json",
            "authorization": f"Bearer {token}",
        }

        super().__init__(host=host, headers=headers, *args, **kwargs)

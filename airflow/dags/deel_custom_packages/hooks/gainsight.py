from deel_custom_packages.hooks.api_hook import BaseApiHook
from deel_custom_packages.utils.aws_utils import Secrets


class GainsightHook(BaseApiHook):
    """
    GainsightHook is a custom hook that interacts with the Gainsight API.
    Attributes:
        host (str): The base URL for the Gainsight API.
        token (str): The API token for authenticating requests.
        headers (dict): The headers used for the API requests, including the authorization token.
    Methods:
        __init__(*args, **kwargs): Initializes the GainsightHook with the specified arguments and keyword arguments.
    """

    def __init__(self, *args, **kwargs):
        host = "https://deel.eu.gainsightcloud.com/"
        headers = {
            "accept": "application/json",
            "content-type": "application/json",
            "accesskey": Secrets.get_secret(secret_id="API_GAINSIGHT_KEY", secret_name="deel-data-platform-api"),
            "x-gs-host": "GAINSIGHT",
        }
        super().__init__(
            host=host,
            headers=headers,
            *args,
            **kwargs
        )

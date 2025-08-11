from deel_custom_packages.hooks.api_hook import BaseApiHook
from deel_custom_packages.utils.aws_utils import Secrets


class FloqastHook(BaseApiHook):
    """
    FloqastHook is a custom hook that interacts with the Floqast API.
    Attributes:
        host (str): The base URL for the Floqast API.
        headers (dict): The headers used for the API requests, including the authorization token.
    Methods:
        __init__(*args, **kwargs): Initializes the FloqastHook with the specified arguments and keyword arguments.
    """

    def __init__(self, *args, **kwargs):
        host = "https://fq-api.floqast.app"
        headers = {
            "x-api-key": Secrets.get_secret(secret_id="API_FLOQAST_KEY", secret_name="deel-data-platform-api"),
        }
        wait_time = 60

        super().__init__(host=host, headers=headers, wait_time=wait_time, *args, **kwargs)

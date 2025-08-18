from deel_custom_packages.hooks.api_hook import BaseApiHook
from deel_custom_packages.utils.aws_utils import Secrets


class CalcomHook(BaseApiHook):
    """
    CalcomHook is a custom hook that interacts with the calcom V2 API.
    Attributes:
        host (str): The base URL for the CaptiveIQ API.
        token (str): The API token for authenticating requests.
        headers (dict): The headers used for the API requests, including the authorization token.
    Methods:
        __init__(*args, **kwargs): Initializes the CalcomHook with the specified arguments and keyword arguments.
    """

    def __init__(self, *args, **kwargs):
        wait_time = 60
        host = "https://api.cal.com/"
        api_key = Secrets.get_secret(secret_id="API_CAL_COM_KEY", secret_name="deel-data-platform-api")
        headers = {
            "Authorization": f"Bearer {api_key}",
            "Content-Type": "application/x-www-form-urlencoded",
        }
        super().__init__(host=host, headers=headers, wait_time=wait_time, *args, **kwargs)

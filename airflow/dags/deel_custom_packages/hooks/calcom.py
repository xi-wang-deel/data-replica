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
    host = "https://api.cal.com/"
    api_key = Secrets.get_secret("CAL_COM_API_KEY")
    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/x-www-form-urlencoded",
    }
    wait_time = 60

    def __init__(self, *args, **kwargs):

        super().__init__(host=self.host, headers=self.headers, wait_time=self.wait_time, *args, **kwargs)

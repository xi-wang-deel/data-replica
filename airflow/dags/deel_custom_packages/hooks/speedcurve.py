from deel_custom_packages.hooks.api_hook import BaseApiHook
from deel_custom_packages.utils.aws_utils import Secrets


class SpeedcurveHook(BaseApiHook):
    """
    SpeedcurveHook is a custom hook that interacts with the Speedcurve API.
    Attributes:
        host (str): The base URL for the Speedcurve API.
        token (str): The API token for authenticating requests.
        headers (dict): The headers used for the API requests, including the authorization token.
    Methods:
        __init__(*args, **kwargs): Initializes the SpeedcurveHook with the specified arguments and keyword arguments.
    """
    host = "https://api.speedcurve.com/"
    token = Secrets.get_secret("SPEEDCURVE_AUTH_HEADER")
    headers = {
        "accept": "application/json",
        "authorization": token,
    }

    def __init__(self, *args, **kwargs):

        super().__init__(host=self.host, headers=self.headers, *args, **kwargs)

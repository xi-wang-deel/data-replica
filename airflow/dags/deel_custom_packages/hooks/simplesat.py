from deel_custom_packages.hooks.api_hook import BaseApiHook
from deel_custom_packages.utils.aws_utils import Secrets


class SimplesatHook(BaseApiHook):
    """
    SimplesatHook is a custom hook that interacts with the Simplesat API.
    Attributes:
        host (str): The base URL for the Simplesat API.
        token (str): The API token for authenticating requests.
        headers (dict): The headers used for the API requests, including the authorization token.
    Methods:
        __init__(*args, **kwargs): Initializes the SimplesatHook with the specified arguments and keyword arguments.
    """

    def __init__(self, *args, **kwargs):
        host = "https://api.simplesat.io/"
        token = Secrets.get_secret("SIMPLESAT_TOKEN")
        headers = {
            "X-Simplesat-Token": token,
            'Content-Type': 'application/json'
        }

        super().__init__(host=host, headers=headers, *args, **kwargs)

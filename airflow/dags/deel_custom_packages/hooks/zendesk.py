from deel_custom_packages.hooks.api_hook import BaseApiHook
from deel_custom_packages.utils.aws_utils import Secrets


class ZendeskHook(BaseApiHook):
    """
    ZendeskHook is a custom hook that interacts with the Zendesk API.
    Attributes:
        host (str): The base URL for the Zendesk API.
        token (str): The API token for authenticating requests.
        headers (dict): The headers used for the API requests, including the authorization token.
    Methods:
        __init__(*args, **kwargs): Initializes the ZendeskHook with the specified arguments and keyword arguments.
    """
    host = "https://letsdeel.zendesk.com/"

    def __init__(self, *args, **kwargs):

        super().__init__(
            host=self.host,
            auth=(Secrets.get_secret("ZENDES_USER"), Secrets.get_secret("ZENDESK_PASSWORD")),
            *args,
            **kwargs
        )

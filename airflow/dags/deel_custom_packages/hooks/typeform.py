from deel_custom_packages.hooks.api_hook import BaseApiHook
from deel_custom_packages.utils.aws_utils import Secrets


class TypeformHook(BaseApiHook):
    """
    TypeformHook is a custom hook that interacts with the Typeform API.
    Attributes:
        host (str): The base URL for the Typeform API.
        token (str): The API token for authenticating requests.
        headers (dict): The headers used for the API requests, including the authorization token.
    Methods:
        __init__(*args, **kwargs): Initializes the TypeformHook with the specified arguments and keyword arguments.
    """

    def __init__(self, *args, **kwargs):
        host = "https://api.typeform.com/"
        token = Secrets.get_secret("TYPEFORM_API_TOKEN")
        headers = {"Authorization": f"Bearer {token}"}

        super().__init__(host=host, headers=headers, *args, **kwargs)

from deel_custom_packages.hooks.api_hook import BaseApiHook
from deel_custom_packages.utils.aws_utils import Secrets


class FigmaHook(BaseApiHook):
    """
    FigmaHook is a custom hook that interacts with the Figma API.
    Attributes:
        host (str): The base URL for the Figma API.
        headers (dict): The headers used for the API requests, including the authorization token.
    Methods:
        __init__(*args, **kwargs): Initializes the FigmaHook with the specified arguments and keyword arguments.
    """

    def __init__(self, *args, **kwargs):
        host = "https://api.figma.com"
        wait_time = 60
        """
        The API key expires every 3 months and we'll need to update it in the secrets manager.
        Please reach out to https://deel.enterprise.slack.com/team/U04MZHDHNVA
        or https://deel.enterprise.slack.com/team/U07NP4RP7V5 to get the new API key.
        """
        api_token = Secrets.get_secret(secret_id="API_FIGMA_TOKEN", secret_name="deel-data-platform-api")
        headers = {
            "X-Figma-Token": api_token,
            "Content-Type": "application/json",
        }

        super().__init__(host=host, headers=headers, wait_time=wait_time, *args, **kwargs)

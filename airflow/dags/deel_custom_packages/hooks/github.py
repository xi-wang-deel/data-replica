from deel_custom_packages.hooks.api_hook import BaseApiHook
from deel_custom_packages.utils.aws_utils import Secrets


class GithubHook(BaseApiHook):
    """
    GithubHook is a custom hook that interacts with the Github API.
    Attributes:
        host (str): The base URL for the Github API.
        token (str): The API token for authenticating requests.
        headers (dict): The headers used for the API requests, including the authorization token.
    Methods:
        __init__(*args, **kwargs): Initializes the GithubHook with the specified arguments and keyword arguments.
    """

    def __init__(self, secret_key="GITHUB_AUTH_TOKEN", *args, **kwargs):
        host = "https://api.github.com/"
        headers = {
            "Authorization": f"token {Secrets.get_secret(secret_key)}",
            "Accept": "application/vnd.github.v3+json",
        }
        super().__init__(
            host=host,
            headers=headers,
            *args,
            **kwargs
        )

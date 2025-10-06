from deel_custom_packages.hooks.api_hook import BaseApiHook
from deel_custom_packages.utils.aws_utils import Secrets
import json


class JiraHook(BaseApiHook):
    """
    JiraHook is a custom hook that interacts with the Jira API.
    Attributes:
        host (str): The base URL for the Jira API.
        token (str): The API token for authenticating requests.
        headers (dict): The headers used for the API requests, including the authorization token.
    Methods:
        __init__(*args, **kwargs): Initializes the JiraHook with the specified arguments and keyword arguments.
    """

    def __init__(self, *args, **kwargs):
        host = "https://letsdeel.atlassian.net/"
        credentials = json.loads(
            Secrets.get_secret(secret_id="JIRA_FIVETRAN_SERVICE_ACCOUNT", secret_name="deel-data-platform-api")
        )
        headers = {"Accept": "application/json"}
        auth = (credentials["user"], credentials["api_token"])
        wait_time = 60 * 5
        max_retries = 5

        super().__init__(
            host=host,
            headers=headers,
            auth=auth,
            wait_time=wait_time,
            max_retries=max_retries,
            *args,
            **kwargs,
        )


class JiraAdminHook(BaseApiHook):
    """
    JiraAdminHook is a custom hook that interacts with the Jira Admin API.
    Attributes:
        host (str): The base URL for the Jira Admin API.
        token (str): The API token for authenticating requests.
        headers (dict): The headers used for the API requests, including the authorization token.
    Methods:
        __init__(*args, **kwargs): Initializes the JiraAdminHook with the specified arguments and keyword arguments.
    """

    def __init__(self, *args, **kwargs):
        host = "https://api.atlassian.com/"
        api_key = Secrets.get_secret("JIRA_API_KEY")  # Expires 2025-02-19
        headers = {
            "Accept": "application/json",
            "Authorization": f"Bearer {api_key}",
        }

        super().__init__(host=host, headers=headers, *args, **kwargs)

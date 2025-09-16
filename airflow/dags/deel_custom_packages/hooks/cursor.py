import base64
from deel_custom_packages.hooks.api_hook import BaseApiHook
from deel_custom_packages.utils.aws_utils import Secrets


class CursorApiHook(BaseApiHook):
    """
    Hook for interacting with the Cursor API, inherits BaseApiHook for request handling.
    """

    def __init__(self, *args, **kwargs):
        host = "https://api.cursor.com"
        wait_time = 60
        api_key = self._get_credentials()
        headers = {
            "Authorization": f"Basic {self._get_auth_token(api_key)}",
            "Content-Type": "application/json"
        }
        super().__init__(host=host, headers=headers, wait_time=wait_time, *args, **kwargs)

    def _get_credentials(self):
        """
        Retrieve and parse API credentials from AWS Secrets Manager.
        """
        secret = Secrets.get_secret(secret_id="CURSOR_API_KEY", secret_name="deel-data-platform-api")
        return secret

    def _get_auth_token(self, api_key):
        """
        Generate a Base64-encoded authentication token for API requests.
        """
        token = base64.b64encode(f"{api_key}:".encode()).decode()
        return token

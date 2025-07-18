from ..utils.auth import get_looker_tokens
from ..utils.decorators import handle_api_errors
import requests

BASE_URL = "https://deel.cloud.looker.com"


class LookerClientBase:
    def __init__(self, profile: str, project_name: str = "deel"):
        csrf_token, rack_session = get_looker_tokens(profile)
        self.base_url = BASE_URL
        self.project_name = project_name
        self.headers = {"x-csrf-token": csrf_token}
        self.cookies = {"rack.session": rack_session}

    def _request(self, method: str, endpoint: str, **kwargs) -> requests.Response:
        """Generic request method with session headers and cookies."""
        url = f"{self.base_url}{endpoint}"
        return requests.request(
            method=method,
            url=url,
            headers=self.headers,
            cookies=self.cookies,
            **kwargs
        )

    @handle_api_errors
    def enter_developer_mode(self) -> requests.Response:
        """Enter Looker's developer mode (if needed)."""
        return self._request(
            "post",
            "/account/developer-mode/enter",
            data={
                "_method": "put",
                "csrf-token": self.headers["x-csrf-token"]
            }
        )

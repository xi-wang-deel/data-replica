import requests

from ..utils.decorators import handle_api_errors
from ..looker.client import LookerClientBase


class LookerAPI:
    def __init__(self, client_base: LookerClientBase):
        self.client = client_base

    @handle_api_errors
    def lint(self) -> requests.Response:
        return self.client._request(
            "get",
            f"/api/internal/projects/{self.client.project_name}/lint"
        )

    @handle_api_errors
    def checkout_branch(self, branch_name: str) -> requests.Response:
        return self.client._request(
            "post",
            f"/api/internal/projects/{self.client.project_name}/checkout",
            json={"branch_name": branch_name}
        )

    @handle_api_errors
    def pull_active_branches(self) -> requests.Response:
        return self.client._request(
            "get",
            f"/api/internal/projects/{self.client.project_name}/branches_minimal"
        )

    @handle_api_errors
    def pull_branch(self) -> requests.Response:
        return self.client._request(
            "post",
            f"/api/internal/projects/{self.client.project_name}/pull_branch",
        )

from datetime import datetime

from deel_custom_packages.hooks.api_hook import BaseApiHook


class GitHubApiHook(BaseApiHook):
    """
    An Airflow API Hook responsible for handling
    GitHub API Calls

    Args:
        base_url (str): The base GitHub API Base URL.
        api_token (str): The GitHub App or Personal Access Token.

    Returns:
        GitHubApiHook: An instance of GitHubApiHook.
    """

    def __init__(self, base_url: str, api_token: str, **kwargs):

        super().__init__(
            host=base_url,
            max_retries=2,
            backoff_factor=2,
            wait_time=60,
            generate_api_logs=False,
            **kwargs
        )

        self.headers = self.__get_authorization_headers(
            api_token=api_token
        )

    def __get_authorization_headers(self, api_token: str) -> dict:
        """
        A private function responsible for returning the Authorization headers
        used to call the GitHub API.

        Args:
            api_token (str): The GitHub API authentication Token.

        Returns:
            dict: A dictionary containing the Authorization Headers.
        """

        return {
            "Authorization": f"Bearer {api_token}",
            "Accept": "application/vnd.github+json",
            "X-GitHub-Api-Version": "2022-11-28"
        }

    def get_organization_repositories(
        self,
        organization: str,
        page_size: int = 10,
        sort: str = "full_name",
        page: int = 1,
        accumulator: list[dict] = None
    ):
        """
        This function calls the GitHub API and returns the GitHub repositories
        for a given organization.

        Args:
            organization (str): The target GitHub organization name.
            page_size (int): GitHub API Call reponse page size.
            sort (str): GitHub repositories API ordering field.
            page (int): GitHub repository page current page number.
            accumulator (list[dict]): A list of dictionaries containing the API response
                from accumulated recursive call on API page iterations.

        Returns:
            list[dict]: A list of dictionaries containing GitHub repositories data.
        """

        self.log.info(f"Getting Github repositories for organization {organization}.")

        try:

            response: list[dict] = self.get(
                endpoint=f"/orgs/{organization}/repos?per_page={page_size}&page={page}&sort={sort}",
            )

            if not accumulator:
                accumulator = response
            else:
                accumulator.extend(response)

            if len(response) == 0:
                return accumulator

            return self.get_organization_repositories(
                organization=organization,
                page_size=page_size,
                sort=sort,
                page=page+1,
                accumulator=accumulator
            )

        except Exception as ex:
            raise RuntimeError(f"There was an error when calling GitHub API. Details: {ex}.")

    def get_pull_requests(
        self,
        organization: str,
        repository: str,
        stop_at: datetime,
        state: str = 'all',
        sort: str = 'updated',
        sort_direction: str = 'desc',
        page: int = 1,
        page_size: int = 10,
        accumulator: list[dict] = None
    ) -> list[dict]:
        """
        This function calls the GitHub API and returns the GitHub pull requests
        for a the given GitHub repository.

        Args:
            organization (str): The target GitHub organization name.
            repository (str): The target GitHub repository name.
            stop_at (datetime): The limit data untill when we must pull pull request updates
                information.
            state (str): Target GitHub PullRequest Statuses. Default: all.
            sort (str): API Call sorting field. Default: updated.
            sort_direction (str): GitHub API call sorting direction. Default: desc.
            page (int): GitHub repository page current page number. Default: 1.
            page_size (int): GitHub API Call reponse page size.
            accumulator (list[dict]): A list of dictionaries containing the API response
                from accumulated recursive call on API page iterations. Default: None.

        Returns:
            list[dict]: A list of dictionaries containing the GitHub API data.
        """
        try:

            response: list[dict] = self.get(
                endpoint=f"/repos/{organization}/{repository}/pulls?per_page={page_size}&page={page}&state={state}&direction={sort_direction}&sort={sort}"  # noqa: E501
            )

            if not accumulator:
                accumulator = response
            else:
                accumulator.extend(response)

            if len(response) == 0:
                self.log.info(f"Final page iteration was reached. Returning {len(accumulator)} found records.")
                return accumulator

            if stop_at:
                self.log.info(
                    "Checking Pull Request stop at parameter. "
                    f"Organization: {organization} Repository: {repository} Reference: {stop_at}."
                )

                target_limit_prs = filter(
                    lambda record: datetime.strptime(record.get('updated_at'), '%Y-%m-%dT%H:%M:%SZ') > stop_at,
                    accumulator
                )

                if next(target_limit_prs):
                    self.log.info(
                        f"The target limit timestamp was reached, returning found results. Reference Date: {stop_at}. "
                        f"Returning {len(accumulator)} found records."
                    )
                    return accumulator

            return self.get_organization_repositories(
                organization=organization,
                page_size=page_size,
                sort=sort,
                page=page+1,
                accumulator=accumulator
            )

        except Exception as ex:
            raise RuntimeError(f"There was an error when calling GitHub API. Details: {ex}.")

    def get_commits(self):
        return ""

    def get_commit_files(self):
        return ""

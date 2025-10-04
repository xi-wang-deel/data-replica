import jwt
import time

from datetime import datetime

from deel_custom_packages.hooks.api_hook import BaseApiHook


class GitHubGraphQLApiHook(BaseApiHook):
    """
    An Airflow API Hook responsible for handling
    GitHub GraphQL API Calls.

    Args:
        organization (str): The GitHub organization from where the data will be fetched.
        api_token (str): The GitHub App or Personal Access Token.
        app_client_id (str): The GitHub App Client ID in case the authentication is made
            via GitHub App.
        app_installation_id (str): The GitHub App Installation ID in case the authentication is made
            via GitHub App.
        app_private_key (str): The GitHub App Private key in case the authentication is made
            via GitHub App.

    Returns:
        GitHubApiHook: An instance of GitHubApiHook.
    """

    def __init__(
        self,
        organization: str,
        api_token: str = None,
        app_client_id: str = None,
        app_private_key: str = None,
        app_installation_id: str = None,
        **kwargs
    ):

        super().__init__(
            host="https://api.github.com/graphql",
            max_retries=2,
            backoff_factor=2,
            wait_time=60,
            generate_api_logs=False,
            **kwargs
        )

        self.organization = organization

        self.headers = self.__get_authorization_headers(
            api_token=api_token,
            app_client_id=app_client_id,
            app_private_key=app_private_key,
            app_installation_id=app_installation_id
        )

    def __generate_jwt(
        self,
        app_client_id: str,
        app_private_key: str,
        app_installation_id: str,
        token_duration: int = 300
    ) -> str:
        """
        This function generates GitHub Authentication JWT
        for APP Credentials.

        Args:
            app_client_id (str): The GitHub App Client ID in case the authentication is made
                via GitHub App.
            app_installation_id (str): The GitHub App Installation ID in case the authentication is made
                via GitHub App.
            app_private_key (str): The GitHub App Private key in case the authentication is made
                via GitHub App.
        Returns:
            str: A string containing the GitHub authentication token.
        """

        try:
            token_issue_time: int = int(time.time())

            jwt_payload: dict = {
                'iat': token_issue_time,
                'exp': token_issue_time + token_duration,
                'iss': app_client_id
            }

            jwt_content: str = jwt.encode(
                payload=jwt_payload,
                key=app_private_key,
                algorithm='RS256'
            )

            self.headers = {
                "Authorization": f"Bearer {jwt_content}"
            }

            api_token: dict = self.post(
                endpoint=f"https://api.github.com/app/installations/{app_installation_id}/access_tokens",
                is_full_url=True
            )

            return api_token.get("token")
        except Exception as ex:
            raise RuntimeError(
                f"It was not possible to generate the APP JWT Token, the issue was caused by {ex}"
            )

    def __get_authorization_headers(
        self,
        app_client_id: str = None,
        app_private_key: str = None,
        app_installation_id: str = None,
        api_token: str = None,
        token_duration: int = 300
    ) -> dict:
        """
        A private function responsible for returning the Authorization headers
        used to call the GitHub GraphQL API.

        Args:
            api_token (str): The GitHub GraphQL API authentication Token.

        Returns:
            dict: A dictionary containing the Authorization Headers.
        """

        if app_client_id and app_private_key and app_installation_id:
            api_token = self.__generate_jwt(
                app_client_id=app_client_id,
                app_private_key=app_private_key,
                app_installation_id=app_installation_id,
                token_duration=token_duration,
            )
        elif api_token:
            api_token = api_token
        else:
            raise RuntimeError(
                "No valid credentials were provided, please provide at least an API "
                "Token or the App Credentials."
            )

        return {
            "Authorization": f"Bearer {api_token}"
        }

    def __execute_query(self, query: str) -> dict:
        """
        This function executed the GraphQL queries against the
        GitHub server according to the provided GitHub query.

        Args:
            query (str): The GraphQL query to be executed.

        Returns:
            dict: A dictionary containing the GraphQL API response.
        """

        try:

            response: dict = self.post(
                endpoint=self.host,
                is_full_url=True,
                json={
                    "query": query
                }
            )

            if len(response.get("errors", [])) > 0:
                error_message: str = response.get("errors", [{}])[0].get('message', '')
                error_code: str = response.get("errors", [{}])[0].get('code', '')
                error_type: str = response.get("errors", [{}])[0].get('type', '')

                if error_type == 'RATE_LIMIT':
                    self.log.warning("GitHub Rate Limit Reached. Returning Empty Response.")

                    return None

                raise RuntimeError(
                    "There was an error when executing GitHub GraphQL query. "
                    f"Cause: {error_type} ({error_code}) - {error_message}."
                )

            return response

        except Exception as ex:
            raise RuntimeError(
                f"Error while executing GitHub GraphQL query. Details: {ex}."
            )

    def __build_github_branches_query(self, repository: str, page_size: int = 30, cursor: str = ""):
        """
        This function builds the GitHub GraphQL query to retrieve GitHub branches
        information from the API.

        Args:
            repository (str): GitHub repository from where the branches belongs to.
            page_size (int): GitHub query page size.
            cursor (str): The next cursor position to be queried.

        Returns:
            str: A string containing the github branches GraphQL query.
        """

        return f"""
            query {{
                repository(owner: "{self.organization}", name: "{repository}") {{
                    refs(
                        refPrefix: "refs/heads/",
                        first: {page_size},
                        after: "{cursor}",
                        orderBy: {{field: TAG_COMMIT_DATE, direction: DESC}}
                    ) {{
                        totalCount
                        pageInfo {{
                            hasNextPage
                            endCursor
                        }}
                        nodes {{
                            id
                            name
                            prefix
                            repository {{
                                id
                            }}
                            branchProtectionRule {{
                                id
                                pattern
                                requiresApprovingReviews
                                requiredApprovingReviewCount
                                requiresStatusChecks
                                requiresStrictStatusChecks
                                requiresCodeOwnerReviews
                                dismissesStaleReviews
                                restrictsReviewDismissals
                                allowsForcePushes
                                allowsDeletions
                            }}
                            refUpdateRule {{
                                allowsForcePushes
                                blocksCreations
                                pattern
                                requiredApprovingReviewCount
                                requiredStatusCheckContexts
                                requiresCodeOwnerReviews
                                requiresLinearHistory
                                requiresSignatures
                            }}
                            target {{
                                ... on Commit {{
                                    committedDate
                                    authoredDate
                                    pushedDate
                                    author {{
                                        date
                                    }}
                                    committer {{
                                        date
                                    }}
                                }}
                            }}
                        }}
                    }}
                }}
            }}
        """

    def __build_github_commits_query(
        self,
        repository: str,
        branch: str,
        start_date: str,
        page_size: int = 30,
        cursor: str = None
    ) -> str:
        """
        This function builds the GitHub GraphQL query to retrieve GitHub commits
        information from the API.

        Args:
            repository (str): GitHub repository from where the commits belongs to.
            branch (str): GitHub branch from where the commits belongs to.
            start_date (str): Starting data ingestion from when data will be ingested.
            page_size (int): GitHub query page size.
            cursor (str): The next cursor position to be queried.

        Returns:
            str: A string containing the github commits GraphQL query.
        """

        return f"""
            query {{
                repository(owner: "{self.organization}", name: "{repository}") {{
                    ref(qualifiedName: "{branch}") {{
                        target {{
                            ... on Commit {{
                                history(
                                    first: {page_size},
                                    after: {f'"{cursor}"' if cursor else 'null'},
                                    since: "{start_date}"
                                ) {{
                                    pageInfo {{
                                        hasNextPage
                                        endCursor
                                    }}
                                    totalCount
                                    nodes {{
                                        id
                                        oid
                                        repository {{
                                            id
                                            name
                                        }}
                                        messageHeadline
                                        messageBody
                                        committedDate
                                        pushedDate
                                        resourcePath
                                        author {{
                                            name
                                            email
                                            date
                                        }}
                                        committer {{
                                            name
                                            email
                                            date
                                        }}
                                        additions
                                        deletions
                                        changedFiles
                                        parents(first: 10) {{
                                            totalCount
                                        }}
                                        url
                                    }}
                                }}
                            }}
                        }}
                    }}
                }}
            }}
        """

    def __build_github_repositories_query(self, page_size: int, cursor: str = ""):
        """
        This function builds the GitHub GraphQL query to retrieve GitHub repositories
        information from the API.

        Args:
            page_size (int): GitHub query page size.
            cursor (str): The next cursor position to be queried.

        Returns:
            str: A string containing the github commits GraphQL query.
        """

        self.log.info(f"Building GraphQL query to get repositories from the organization {self.organization}.")

        query: str = """
            query {{
                organization(login: "{organization}") {{
                    repositories(
                        first: {page_size},
                        after: "{cursor}",
                        orderBy: {{field: NAME, direction: ASC}},
                        isArchived: false
                    ) {{
                        pageInfo {{
                            hasNextPage
                            endCursor
                        }}
                        nodes {{
                            id
                            name
                            description
                            url
                            isPrivate
                            stargazerCount
                            forkCount
                            createdAt
                            updatedAt
                            primaryLanguage {{
                                name
                            }}
                            defaultBranchRef {{
                                name
                                target {{
                                    ... on Commit {{
                                        oid
                                        message
                                        committedDate
                                    }}
                                }}
                            }}
                        }}
                    }}
                }}
            }}
        """

        return query.strip().format(
            organization=self.organization,
            page_size=page_size,
            cursor=cursor
        )

    def __build_github_pull_requests_query(self, repository: str, page_size: int, cursor: str = ""):
        """
        This function builds the GitHub GraphQL query to retrieve GitHub pull requests
        information from the API.

        Args:
            repository (str): GitHub repository name.
            page_size (int): GitHub query page size.
            cursor (str): The next cursor position to be queried.

        Returns:
            str: A string containing the github commits GraphQL query.
        """

        self.log.info(
            f"Building GraphQL query to get pull requests from the repository {self.organization}/{repository}."
        )

        query: str = """
            query {{
                repository(owner: "{organization}", name: "{repository}") {{
                    pullRequests(
                        first: {page_size},
                        after: "{cursor}",
                        orderBy: {{
                            field: UPDATED_AT,
                            direction: DESC
                        }}
                    ) {{
                        totalCount
                        pageInfo {{
                            hasNextPage
                            endCursor
                        }}
                        nodes {{
                            id
                            number
                            title
                            body
                            state
                            isDraft
                            createdAt
                            updatedAt
                            closedAt
                            mergedAt
                            url

                            author {{
                                login
                            }}

                            additions
                            deletions
                            changedFiles

                            headRefName
                            headRefOid
                            baseRefName
                            baseRefOid

                            closingIssuesReferences(first: 100) {{
                                nodes {{
                                    number
                                    title
                                    state
                                }}
                            }}

                            reviews(first: 100) {{
                                nodes {{
                                    author {{
                                        login
                                        ... on User {{
                                            id
                                            email
                                        }}
                                    }}
                                    state
                                    createdAt
                                }}
                            }}

                            mergeable
                            merged
                            mergedBy {{
                                login
                            }}
                            mergeCommit {{
                                oid
                                message
                            }}
                        }}
                    }}
                }}
            }}
        """

        return query.strip().format(
            organization=self.organization,
            repository=repository,
            page_size=page_size,
            cursor=cursor
        )

    def get_github_repositories(self, page_size: int = 30, cursor: str = "") -> dict:
        """
        This function retrieves a list all GitHub repositories
        in the provided organization.

        Args:
            page_size (int): GitHub GraphQL query page size.
            cursor (str): The next cursor position to be queried.

        Returns:
            dict: A dictionary containing the graphql query response.
        """

        try:
            query = self.__build_github_repositories_query(
                page_size=page_size,
                cursor=cursor
            )

            return self.__execute_query(query)
        except Exception as ex:
            raise ex

    def get_github_branches(self, repository: str, page_size: int = 30, cursor: str = ""):
        """
        This function retrieves a list of GitHub branches
        associated to the provided repository.

        Args:
            repository (str): The target GitHub repository name.
            page_size (int): GitHub GraphQL query page size.
            cursor (str): The next cursor position to be queried.

        Returns:
            dict: A dictionary containing the graphql query response.
        """

        try:
            query = self.__build_github_branches_query(
                repository=repository,
                page_size=page_size,
                cursor=cursor
            )

            return self.__execute_query(query)
        except Exception as ex:
            raise ex

    def get_github_commits(
        self,
        repository: str,
        branch: str,
        start_date: datetime,
        page_size: int = 30,
        cursor: str = None
    ):
        """
        This function retrieves a list of GitHub commits
        associated to the provided repository.

        Args:
            repository (str): The target GitHub repository name.
            branch (str): The target GitHub branch name.
            start_date (datetime): Data ingestion starting timestamp.
            page_size (int): GitHub GraphQL query page size.
            cursor (str): The next cursor position to be queried.

        Returns:
            dict: A dictionary containing the graphql query response.
        """

        try:
            query = self.__build_github_commits_query(
                repository=repository,
                branch=branch,
                start_date=start_date.isoformat(),
                page_size=page_size,
                cursor=cursor
            )

            return self.__execute_query(query)
        except Exception as ex:
            raise ex

    def get_github_pull_requests(
        self,
        repository: str,
        page_size: int = 30,
        cursor: str = None
    ):
        """
        This function retrieves a list of GitHub pull requests
        associated to the provided repository.

        Args:
            repository (str): The target GitHub repository name.
            page_size (int): GitHub GraphQL query page size.
            cursor (str): The next cursor position to be queried.

        Returns:
            dict: A dictionary containing the graphql query response.
        """

        try:
            query = self.__build_github_pull_requests_query(
                repository=repository,
                page_size=page_size,
                cursor=cursor
            )

            return self.__execute_query(query)
        except Exception as ex:
            raise ex

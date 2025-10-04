import json

from datetime import datetime

from io import StringIO

from concurrent.futures import ThreadPoolExecutor
from concurrent.futures import as_completed

from airflow.hooks.base import BaseHook

from deel_custom_packages.utils.aws_utils import S3Interface
from deel_custom_packages.utils.snowflake_utils import Snowflake

from deel_custom_packages.utils.snowflake_utils import execute_lazy_query

from deel_custom_packages.hooks.graphql.github_graphql_api_hook import GitHubGraphQLApiHook


class GitHubIngestionHook(BaseHook):
    """
    This is an Airflow Hook responsible for ingesting GitHub data and
    store it to Snowflake.

    Args:
        organization (str): GitHub organization from where data will be fetched.
        token (str): GitHub Authentication Token.
        app_client_id (str): The GitHub App Client ID in case the authentication is made
            via GitHub App.
        app_private_key (str): The GitHub App Private key in case the authentication is made
            via GitHub App.
        app_installation_id (str): The GitHub App installation id.
        snowflake_warehouse (str): Snowflake target warehouse.
        snowflake_role (str): Snowflake target role.
        snowflake_target_database (str): Snowflake target database.
        snowflake_target_schema (str): Snowflake target schema.
        snowflake_environment (str): Snowflake target environment.
        ingestion_start_date (str): GitHub data Ingestion Start Date.

    Returns:
        GitHubIngestionHook: An instance of GitHubIngestionHook.
    """

    def __init__(
        self,
        organization: str,
        snowflake_warehouse: str,
        snowflake_role: str,
        snowflake_target_database: str,
        snowflake_target_schema: str,
        token: str = None,
        app_client_id: str = None,
        app_private_key: str = None,
        app_installation_id: str = None,
        snowflake_environment: str = "dev",
        ingestion_start_date: str = '2025-01-01 00:00:00+00:00'
    ):

        self.staging_base_path: str = 'staging/github'
        self.ingestion_start_date = ingestion_start_date
        self.organization = organization

        self.snowflake_environment = snowflake_environment
        self.snowflake_warehouse = snowflake_warehouse
        self.snowflake_role = snowflake_role
        self.snowflake_target_database = snowflake_target_database
        self.snowflake_target_schema = snowflake_target_schema

        self.snowflake_connection = Snowflake(snowflake_env=snowflake_environment)

        self.s3_interface: S3Interface = S3Interface()

        self.github_graphql_hook = GitHubGraphQLApiHook(
            organization=self.organization,
            api_token=token,
            app_client_id=app_client_id,
            app_private_key=app_private_key,
            app_installation_id=app_installation_id
        )

    def __get_data_schema(self, snowflake_target_table: str, snowflake_target_stage: str) -> dict:
        """
        This function returns the staging file inferred schema

        Args:
            snowflake_target_table (str): The Snowflake target table name.
            snowflake_target_stage (str): Snowflake target stage name.

        Returns:
            dict: A dicitionary containing the file fields and their respective types.
        """

        try:

            infer_schema_statement = f"""
                -- Airflow.GitHubIngestionHook.__get_data_schema
                select
                    upper(column_name) as column_name,
                    upper(type) as column_type
                from table (
                    infer_schema(
                        location => '@{self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_target_stage}/{snowflake_target_table}',
                        file_format => '{self.snowflake_target_database}.{self.snowflake_target_schema}.github_api_json_format'
                    )
                )
            """  # noqa: E501

            results = self.snowflake_connection.execute_query(
                query=infer_schema_statement,
                returns_results=True,
                role=self.snowflake_role,
                warehouse=self.snowflake_warehouse
            )

            return {column['COLUMN_NAME']: column['COLUMN_TYPE'] for column in results}
        except Exception as ex:
            raise RuntimeError(
                f"Error while getting Staging data schema. Details: {ex}."
            )

    def __get_create_table_statement(
        self,
        snowflake_target_table: str,
        table_schema: dict,
        is_temporary: bool = False,
        overwrite: bool = True
    ) -> str:
        """
        This function retrieves the create table statement for the table
        using the given table name and the given table schema.

        Args:
            snowflake_target_table (str): Name of the table to be created.
            table_schema (dict): A dictionary containing the table schema.
            is_temporary (bool): A boolean flag, which when true generates
                a statement to create a temporary Snowflake table.
            overwrite (bool): A boolean flag which when true recreates the
                target Snowflake table.

        Returns:
            str: A string containing the create table statement.
        """

        try:
            table_columns_statement = map(lambda column: f"{column[0]} {column[1]}", table_schema.items())
            table_columns_statement = ",\n".join(table_columns_statement)

            return f"""
                -- Airflow.GitHubIngestionHook.__get_create_table_statement
                create {' or replace' if overwrite or is_temporary else ''} {'temporary' if is_temporary else ''} table {'' if overwrite else 'if not exists'} {self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_target_table} (
                    \n{table_columns_statement}
                );
            """  # noqa: E501
        except Exception as ex:
            raise RuntimeError(
                f"It was not possible to generate the create table statement due to {ex}."
            )

    def __get_copy_into_statement(
        self,
        snowflake_table: str,
        snowflake_stage: str,
        staging_pattern_expression: str
    ) -> bool:
        """
        This function is responsible for returning the Snowflake copy into
        statement.

        Args:
            snowflake_table (str): The name of the target Snowflake table.
            snowflake_stage (str): The name of the target Snowflake stage.
            staging_pattern_expression (str): The S3 staging file path expression
                to be used in the copy command.

        Returns:
            bool: A boolean value which is true when the operation was successfully executed.
        """

        try:
            self.log.info(
                "Copying data into Snowflake table "
                f"{self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_table}"
            )

            return f"""
                -- Airflow.SlackIngestGitHubIngestionHookionHook.__get_copy_into_statement
                copy into {self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_table}
                from @{self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_stage}
                pattern = '{staging_pattern_expression}'
                match_by_column_name = CASE_INSENSITIVE
            """
        except Exception as ex:
            raise RuntimeError(
                f"Error while creating copy into statement caused by {ex}."
            )

    def __get_merge_statement(
        self,
        snwoflake_source_table_name: str,
        snowflake_target_table_name: str,
        table_schema: dict,
        primary_keys: list[str],
        order_keys: list[str]
    ) -> str:
        """
        This function generates the GitHub data Ingestion merge statement
        to append data to the existing Snowflake tables.

        Args:
            snwoflake_source_table_name (str): Snowflake source data table name.
            snowflake_target_table_name (str): Snowflake target data table name.
            table_schema (dict): The target Snowflake table schema.
            primary_keys (list[str]): A list of primary keys for the target Snowflake table.
            order_keys (list[str]): A list of ordering keys for the target Snowflake table.

        Returns:
            str: A string containing the Snowflake merge statement.
        """

        try:

            table_columns: list[str] = table_schema.keys()

            columns_list_statement = map(lambda column: f'{column}', table_columns)
            columns_list_statement = ",\n\t\t\t".join(columns_list_statement)

            insert_columns_statement = map(lambda column: f'source.{column}', table_columns)
            insert_columns_statement = ",\n\t\t\t".join(insert_columns_statement)

            update_columns_statement = map(lambda column: f'target.{column} = source.{column}', table_columns)
            update_columns_statement = ",\n\t\t\t".join(update_columns_statement)

            primary_keys_qualify_statement = map(lambda column: f'{column}', primary_keys)
            primary_keys_qualify_statement = ",".join(primary_keys_qualify_statement)

            ordering_keys_qualify_statement = map(lambda column: f'{column}', order_keys)
            ordering_keys_qualify_statement = ",".join(ordering_keys_qualify_statement)

            primary_keys_statement = map(lambda column: f'target.{column} = source.{column}', primary_keys)
            primary_keys_statement = " and ".join(primary_keys_statement)

            order_keys_statement = map(lambda column: f'(source.{column} >= target.{column} or (target.{column} is null and source.{column} is not null))', order_keys)  # noqa: E501
            order_keys_statement = " and ".join(order_keys_statement)

            return f"""
                merge into {self.snowflake_target_database}.{self.snowflake_target_schema}.{snowflake_target_table_name} as target
                using (
                    select
                        {columns_list_statement}
                    from {self.snowflake_target_database}.{self.snowflake_target_schema}.{snwoflake_source_table_name}
                    qualify row_number() over (partition by {primary_keys_qualify_statement} order by {ordering_keys_qualify_statement} desc) = 1
                ) as source
                on ({primary_keys_statement})
                when matched and ({order_keys_statement})
                then update set
                    {update_columns_statement}
                when not matched then insert (
                    {columns_list_statement}
                ) values (
                    {insert_columns_statement}
                );
            """  # noqa: E501
        except Exception as ex:
            raise RuntimeError(
                f"Error when getting Snowflake merge statement caused by {ex}."
            )

    def __get_branches_ingestion_parameters(self):
        """
        This function returns the branches data ingestion
        parameters based on Snowflake existing data.

        Returns:
            Generator: A generator containing GitHub branches
                data ingestion parameters
        """

        try:

            snowflake_query: str = f"""
                select
                    name as repository_name,
                    '{self.ingestion_start_date}'::timestamp_tz as reference_timestamp
                from {self.snowflake_target_database}.{self.snowflake_target_schema}.repositories
            """

            yield from execute_lazy_query(
                snowflake_query=snowflake_query,
                snowflake_role=self.snowflake_role,
                snowflake_warehouse=self.snowflake_warehouse,
                environment=self.snowflake_environment
            )

        except Exception as ex:
            raise RuntimeError(
                f"Error when getting branches ingestion paramters caused by {ex}."
            )

    def __get_commits_ingestion_parameters(self):
        """
        This function returns the commits data ingestion
        parameters based on Snowflake existing data.

        Returns:
            Generator: A generator containing GitHub commits
                data ingestion parameters
        """

        try:

            snowflake_query: str = f"""
                select
                    b.name as branch_name,
                    r.name as repository_name,
                    b.target:committedDate::timestamp_tz as last_branch_commit,
                    max(coalesce(c.committeddate, '2025-07-01 00:00:00'::timestamp_tz)) as reference_timestamp
                from {self.snowflake_target_database}.{self.snowflake_target_schema}.branches b
                inner join {self.snowflake_target_database}.{self.snowflake_target_schema}.repositories r
                    on b.repository:id::varchar = r.id
                left join {self.snowflake_target_database}.{self.snowflake_target_schema}.commits c
                    on b.name = c.ref
                where r.name not in ('Production_SFDC')
                group by 1,2,3
                having last_branch_commit > reference_timestamp
                order by repository_name asc
            """

            yield from execute_lazy_query(
                snowflake_query=snowflake_query,
                snowflake_role=self.snowflake_role,
                snowflake_warehouse=self.snowflake_warehouse,
                environment=self.snowflake_environment
            )

        except Exception as ex:
            raise RuntimeError(
                f"Error when getting branches ingestion paramters caused by {ex}."
            )

    def __get_pull_requests_ingestion_parameters(self):
        """
        This function returns the pull requests data ingestion
        parameters based on Snowflake existing data.

        Returns:
            Generator: A generator containing GitHub pull requests
                data ingestion parameters
        """

        try:

            snowflake_query: str = f"""
                select
                    r.name as repository_name,
                    max(coalesce(p.updatedat, '2025-01-01 00:00:00'::timestamp_tz)) as reference_timestamp
                from {self.snowflake_target_database}.{self.snowflake_target_schema}.repositories r
                left join {self.snowflake_target_database}.{self.snowflake_target_schema}.pull_requests p
                    on r.name = p.repository_name
                where r.name not in ('Production_SFDC', 'background-check')
                group by 1
                order by repository_name asc
            """

            yield from execute_lazy_query(
                snowflake_query=snowflake_query,
                snowflake_role=self.snowflake_role,
                snowflake_warehouse=self.snowflake_warehouse,
                environment=self.snowflake_environment
            )

        except Exception as ex:
            raise RuntimeError(
                f"Error when getting branches ingestion paramters caused by {ex}."
            )

    def __send_data_to_S3(self, data: list[dict], s3_prefix: str, file_name: str) -> str:
        """
        This function loads GitHub staging data to S3 and returns the full path of the stored object.

        Args:
            data (list[dict]): A dictionary list containing the data to be copied to S3.
            s3_prefix (str): The target S3 Path Prefix.
            file_name (str): The target S3 file name.

        Returns:
            str: A string containing the stored object full path.
        """

        try:
            file_path: str = f"{self.staging_base_path}/{s3_prefix}"
            content_buffer: StringIO = StringIO()

            content_buffer.write(json.dumps(data))

            self.s3_interface.write_from_buffer(
                content=content_buffer,
                key_folder=file_path,
                file_name=file_name
            )

            return f"{file_path}/{file_name}"
        except Exception as ex:
            raise RuntimeError(
                f"Erro when uploading file to S3. Details: {ex}."
            )

    def extract_github_repositories(self, page_size: int = 30, cursor: str = "", s3_files: list[str] = []) -> str:
        """
        This function retrieves a list all GitHub repositories
        in the provided organization.

        Args:
            page_size (int): GitHub GraphQL query page size.
                Default: 30.
            cursor (str): A string containing the current API
                cursor position. Default: "".
            s3_files (list[str]): A list fo S3 files uploads until
                the current iteration. Default: [].

        Returns:
            str: A string containing the Snowflake Copy Path.
        """

        try:
            snowflake_copy_pattern: str = f'.*./github/repositories/owner={self.organization}/.*.json.*.'

            response: dict = self.github_graphql_hook.get_github_repositories(
                page_size=page_size,
                cursor=cursor
            )

            if not response:
                self.log.warning(
                    "Empty response got from API caller. When querying repositories"
                    f". Cursor: {cursor}"
                )
                return snowflake_copy_pattern

            has_more_pages: bool = (
                response.get("data", {})
                .get("organization", {})
                .get("repositories", {})
                .get("pageInfo", {})
                .get("hasNextPage", False)
            )

            next_page: str = (
                response.get("data", {})
                .get("organization", {})
                .get("repositories", {})
                .get("pageInfo", {})
                .get("endCursor", "")
            )

            response_data: list[dict] = (
                response.get("data", {})
                .get("organization", {})
                .get("repositories", {})
                .get("nodes", [])
            )

            if len(response_data) > 0:
                self.log.info(f"Found {len(response_data)} repositories found for this query round. Cursor: {cursor}")

                file_path: str = self.__send_data_to_S3(
                    data=response_data,
                    s3_prefix=f"repositories/owner={self.organization}",
                    file_name=f"github_repositories_{len(s3_files)}.json"
                )

                s3_files.append(file_path)

                self.log.info(
                    f"Repositories data was successfully uploaded to S3 file {file_path}."
                    f" Cursor: {cursor}"
                )

            if has_more_pages:
                self.extract_github_repositories(
                    page_size=page_size,
                    cursor=next_page,
                    s3_files=s3_files
                )

            return snowflake_copy_pattern
        except Exception as ex:
            raise ex

    def extract_github_branches(self, page_size: int = 30):
        """
        This function extracts the GitHub branches data and
        stores it to the S3 staging area.

        Args:
            page_size (int): GitHub GraphQL query page size.
                Default: 30.

        Returns:
            str: A string containing the Snowflake Copy Path.
        """

        try:
            reference_timestamps: list[str] = []
            branch_ingestion_parameters = self.__get_branches_ingestion_parameters()
            snowflake_copy_pattern: str = f'.*./github/branches/owner={self.organization}/.*./.*./.*.json.*.'  # noqa: E501

            for repositoties in branch_ingestion_parameters:

                for repository in repositoties:

                    repository_name: str = repository.get('REPOSITORY_NAME')
                    reference_start_date: datetime = repository.get('REFERENCE_TIMESTAMP')

                    has_more_pages: bool = True
                    cursor: str = ""

                    while has_more_pages:

                        self.log.info(
                            f"Querying GitHub Branches for repository {repository_name} "
                            f"from {reference_start_date}. Cursor: {cursor}"
                        )

                        response: dict = self.github_graphql_hook.get_github_branches(
                            repository=repository_name,
                            page_size=page_size,
                            cursor=cursor
                        )

                        if not response:
                            self.log.warning(
                                "Empty response got from API caller. When querying branches for repository "
                                f"{repository_name} from {reference_start_date}. Cursor: {cursor}"
                            )
                            return snowflake_copy_pattern

                        has_more_pages = (
                            response.get("data", {})
                            .get("repository", {})
                            .get("refs", {})
                            .get("pageInfo", {})
                            .get("hasNextPage", False)
                        )

                        cursor = (
                            response.get("data", {})
                            .get("repository", {})
                            .get("refs", {})
                            .get("pageInfo", {})
                            .get("endCursor", "")
                        )

                        response_data: list[dict] = (
                            response.get("data", {})
                            .get("repository", {})
                            .get("refs", {})
                            .get("nodes", [])
                        )

                        older_records = filter(
                            lambda record:  datetime.fromisoformat(record['target']['committedDate'].replace('Z', '+00:00')) < reference_start_date, response_data  # noqa: E501
                        )

                        if len(response_data) > 0:
                            self.log.info(f"Found {len(response_data)} branches for this query round. Cursor: {cursor}")

                            normalized_reference_timestamp: str = (
                                str(reference_start_date.timestamp()).replace(".", "_")
                            )

                            file_path: str = self.__send_data_to_S3(
                                data=response_data,
                                s3_prefix=f"branches/owner={self.organization}/repository={repository_name}/from={normalized_reference_timestamp}",  # noqa: E501
                                file_name=f"github_branches_{len(reference_timestamps)}.json"
                            )

                            reference_timestamps.append(normalized_reference_timestamp)

                            self.log.info(
                                f"Repository Branches data was successfully uploaded to S3 file {file_path}."
                                f" Cursor: {cursor}"
                            )

                        if next(older_records, None):
                            self.log.info(
                                f"Limit data ingestion reached for repository {repository_name}, "
                                "moving to the next repository."
                            )
                            has_more_pages = False

            return snowflake_copy_pattern

        except Exception as ex:
            raise RuntimeError(
                f"There was an erro during GitHub branches extraction. Deails: {ex}."
            )

    def extract_github_commits(self, page_size: int = 20):
        """
        This function extracts GitHub commits data and store it
        to the S3 staging area.

        Args:
            page_size (int): GitHub GraphQL query page size.
                Default: 50

        Returns:
            str: A string containing the Snowflake Copy Path.
        """

        def load_github_commits(
            branch: dict,
            cursor_iterations: int = 0,
            has_more_pages: bool = True,
            cursor: str = ""
        ):
            """
            Inner function responsible for extracting GitHub commits data.

            Args:
                branch (dict): A dicionary containing the GitHub branch reference
                    parameters data.
                cursor_iterations (int): An integer value that shows the
                    query cursor iteractions count.
                has_more_pages (bool): A boolean flag that indicates if the
                    cursor has remaining pages to be iterated. Default: True.
                cursor (str): Current iteration target cursor. Default: "".
            """

            repository_name: str = branch.get('REPOSITORY_NAME')
            branch_name: str = branch.get("BRANCH_NAME")
            reference_start_date: datetime = branch.get('REFERENCE_TIMESTAMP')

            self.log.info(
                f"Querying GitHub commits for repository {repository_name} branch {branch_name} "
                f"from {reference_start_date}. Cursor: {cursor}"
            )

            response: dict = self.github_graphql_hook.get_github_commits(
                repository=repository_name,
                branch=branch_name,
                start_date=reference_start_date,
                page_size=page_size,
                cursor=cursor
            )

            if not response:
                self.log.warning(
                    "Empty response got from API caller. When querying commits for repository "
                    f"{repository_name} branch {branch_name} from {reference_start_date}. Cursor: {cursor}"
                )
                return False

            if not response.get("data", {}).get("repository", {}).get("ref", None):
                self.log.warning(
                    f"There is no data to process in the current round. Repository: {repository_name} "
                    f"Branch: {branch_name} Cursor: {cursor}"
                )
                return True

            has_more_pages = (
                response.get("data", {})
                .get("repository", {})
                .get("ref", {})
                .get("target", {})
                .get("history", {})
                .get("pageInfo", {})
                .get("hasNextPage", False)
            )

            cursor = (
                response.get("data", {})
                .get("repository", {})
                .get("ref", {})
                .get("target", {})
                .get("history", {})
                .get("pageInfo", {})
                .get("endCursor", "")
            )

            response_data: list[dict] = (
                response.get("data", {})
                .get("repository", {})
                .get("ref", {})
                .get("target", {})
                .get("history", {})
                .get("nodes", [])
            )

            if len(response_data) > 0:
                self.log.info(f"Found {len(response_data)} commits for this query round. Cursor: {cursor}")

                response_data = list(
                    map(
                        lambda record: {"ref": branch_name, **record}, response_data
                    )
                )

                normalized_reference_timestamp: str = (
                    str(reference_start_date.timestamp()).replace(".", "_")
                )

                normalized_branch_name: str = (
                    branch_name.replace("/", "_").replace("-", "_").replace("|", "_")
                )

                file_path: str = self.__send_data_to_S3(
                    data=response_data,
                    s3_prefix=f"commits/owner={self.organization}/repository={repository_name}/branch={normalized_branch_name}/from={normalized_reference_timestamp}",  # noqa: E501
                    file_name=f"github_commits_{cursor_iterations}.json"
                )

                self.log.info(
                    f"Repository Commits data was successfully uploaded to S3 file {file_path}."
                    f" Cursor: {cursor}"
                )

            if has_more_pages:
                return load_github_commits(
                    branch=branch,
                    cursor_iterations=cursor_iterations+1,
                    has_more_pages=has_more_pages,
                    cursor=cursor
                )

            return True

        try:
            errors: list[str] = []
            commits_ingestion_parameters = self.__get_commits_ingestion_parameters()

            for branches in commits_ingestion_parameters:

                with ThreadPoolExecutor(max_workers=10, thread_name_prefix="commit-ingestion") as worker:

                    tasks = [
                        worker.submit(load_github_commits, branch=branch)
                        for branch in branches
                    ]

                    self.log.info(f"{len(tasks)} Tasks added for Execution")

            for completed_task in as_completed(tasks):
                if completed_task.exception():
                    errors.append(
                        f"Error when writing enriched accounts data to Snowflake. Details: {completed_task.exception()}"
                    )

            if len(errors) > 0:
                raise RuntimeError("\n".join(errors))

            return f'.*./github/commits/owner={self.organization}/.*./.*./from=.*./.*.json.*.'  # noqa: E501

        except Exception as ex:
            raise RuntimeError(
                f"There was an error during GitHub commits extraction. Deails: {ex}."
            )

    def extract_github_pull_requests(self, page_size: int = 30):
        """
        This function extracts the GitHub pull requests data and
        stores it to the Stores it to the S3 staging area.

        Args:
            page_size (int): GitHub GraphQL query page size.
                Default: 30.

        Returns:
            str: A string containing the Snowflake Copy Path.
        """

        def load_github_pull_requests(
            repository: dict,
            cursor_iterations: int = 0,
            has_more_pages: bool = True,
            cursor: str = ""
        ):
            """
            This function handles pull requests data extraction and storage
            to from GitHub to Snowflake.

            Args:
                branch (dict): A dicionary containing the GitHub repository reference
                    parameters data.
                cursor_iterations (int): An integer value that shows the
                    query cursor iteractions count.
                has_more_pages (bool): A boolean flag that indicates if the
                    cursor has remaining pages to be iterated. Default: True.
                cursor (str): Current iteration target cursor. Default: "".

            Returns:
                bool: A boolean flag which is true when the operation is successfully
                    executed.
            """

            repository_name: str = repository.get('REPOSITORY_NAME')
            reference_start_date: datetime = repository.get('REFERENCE_TIMESTAMP')

            self.log.info(
                f"Querying GitHub commits for repository {repository_name} reference start date {reference_start_date} "
                f"from {reference_start_date}. Cursor: {cursor}."
            )

            response: dict = self.github_graphql_hook.get_github_pull_requests(
                repository=repository_name,
                page_size=page_size,
                cursor=cursor
            )

            if not response:
                self.log.warning(
                    "Empty response got from API caller. When querying pull requests for repository "
                    f"{repository_name} from {reference_start_date}. Cursor: {cursor}"
                )
                return False

            if not response.get("data", {}).get("repository", {}).get("pullRequests", None):
                self.log.warning(
                    f"There is no data to process in the current round. Repository: {repository_name} "
                    f"Reference Start Date: {reference_start_date} Cursor: {cursor}"
                )
                return True

            has_more_pages = (
                response.get("data", {})
                .get("repository", {})
                .get("pullRequests", {})
                .get("pageInfo", {})
                .get("hasNextPage", False)
            )

            cursor = (
                response.get("data", {})
                .get("repository", {})
                .get("pullRequests", {})
                .get("pageInfo", {})
                .get("endCursor", "")
            )

            response_data: list[dict] = (
                response.get("data", {})
                .get("repository", {})
                .get("pullRequests", {})
                .get("nodes", [])
            )

            older_records = filter(
                lambda record:  datetime.fromisoformat(record['updatedAt'].replace('Z', '+00:00')) < reference_start_date, response_data  # noqa: E501
            )

            if len(response_data) > 0:
                self.log.info(
                    f"Found {len(response_data)} pull requests for this query round. "
                    f"Repository: {repository_name}. Reference Start Date: {reference_start_date}. "
                    f"Cursor: {cursor}."
                )

                response_data = list(
                    map(
                        lambda record: {
                            "repository_name": repository_name,
                            "repository_owner": self.organization,
                            **record
                        },
                        response_data
                    )
                )

                normalized_reference_timestamp: str = (
                    str(reference_start_date.timestamp()).replace(".", "_")
                )

                file_path: str = self.__send_data_to_S3(
                    data=response_data,
                    s3_prefix=f"pull_requests/owner={self.organization}/repository={repository_name}/from={normalized_reference_timestamp}",  # noqa: E501
                    file_name=f"github_pull_requests_{repository_name}_{cursor_iterations}.json"
                )

                self.log.info(
                    f"Repository Pull Requests data was successfully uploaded to S3 file {file_path}."
                    f" Cursor: {cursor}"
                )

            if next(older_records, None):
                self.log.info(
                    f"Limit data ingestion reached for repository {repository_name}, "
                    f"and Reference Start date: {reference_start_date} moving to the next repository."
                )
                has_more_pages = False

            if has_more_pages:
                return load_github_pull_requests(
                    repository=repository,
                    cursor_iterations=cursor_iterations+1,
                    has_more_pages=has_more_pages,
                    cursor=cursor
                )

            return True

        try:

            errors: list[str] = []
            pull_requests_ingestion_parameters = self.__get_pull_requests_ingestion_parameters()

            for repositories in pull_requests_ingestion_parameters:

                with ThreadPoolExecutor(max_workers=10, thread_name_prefix="commit-ingestion") as worker:

                    tasks = [
                        worker.submit(load_github_pull_requests, repository=repository)
                        for repository in repositories
                    ]

                    self.log.info(f"{len(tasks)} Tasks added for Execution")

            for completed_task in as_completed(tasks):
                if completed_task.exception():
                    errors.append(
                        f"Error when writing pull requests data to S3. Details: {completed_task.exception()}"
                    )

            if len(errors) > 0:
                raise RuntimeError("\n".join(errors))

            return f'.*./github/pull_requests/owner={self.organization}/.*./from=.*./.*.json.*.'  # noqa: E501

        except Exception as ex:
            raise RuntimeError(
                f"There was an error during GitHub Pull Requests extraction. Details: {ex}."
            )

    def load_snowflake_data(
        self,
        snowflake_target_table: str,
        snowflake_copy_pattern: str,
        primary_keys: list[str],
        order_keys: list[str]
    ) -> bool:
        """
        This function loads the ingested data to Snowflake
        according to the received parameters.

        Args:
            snowflake_target_table (str): Snowflake target table name.
            snowflake_copy_pattern (str): Snowflake Copy Into pattern.
            primary_keys (list[str]): Snowflake table primary key column name,
                if doesn't exist, must be a SQL expression.
            order_keys (list[str]): Snowflake table ordering key, if doesn't
                exist, must be a SQL expression.

        Returns:
            bool: A boolean flag which is true when the operation is successfully
                executed.
        """

        try:

            if not snowflake_copy_pattern:
                raise RuntimeError(
                    f"Invalid Snowflake Copy Statement {snowflake_copy_pattern}. Please check it and re-run the task."
                )

            temporary_snowflake_table_name: str = f"temp_{snowflake_target_table}"
            snowflake_stage_name: str = "github_api_stage"

            staging_schema: dict = self.__get_data_schema(
                snowflake_target_table=snowflake_target_table,
                snowflake_target_stage=snowflake_stage_name
            )

            if len(staging_schema.keys()) == 0:
                raise RuntimeError(
                    "There is no valid schema to be inferred. Please check your staging data and try again."
                )

            create_temporary_snowflake_table_statement : str = self.__get_create_table_statement(
                snowflake_target_table=temporary_snowflake_table_name,
                table_schema=staging_schema,
                is_temporary=True
            )

            create_snowflake_table_statement : str = self.__get_create_table_statement(
                snowflake_target_table=snowflake_target_table,
                table_schema=staging_schema,
                is_temporary=False,
                overwrite=False
            )

            temporary_table_copy_into_statement: str = self.__get_copy_into_statement(
                snowflake_table=temporary_snowflake_table_name,
                snowflake_stage=snowflake_stage_name,
                staging_pattern_expression=snowflake_copy_pattern
            )

            merge_statement: str = self.__get_merge_statement(
                snwoflake_source_table_name=temporary_snowflake_table_name,
                snowflake_target_table_name=snowflake_target_table,
                table_schema=staging_schema,
                primary_keys=primary_keys,
                order_keys=order_keys
            )

            self.snowflake_connection.execute_query(
                database=self.snowflake_target_database,
                role=self.snowflake_role,
                warehouse=self.snowflake_warehouse,
                query=[
                    create_temporary_snowflake_table_statement,
                    create_snowflake_table_statement,
                    temporary_table_copy_into_statement,
                    merge_statement
                ]
            )

            return True
        except Exception as ex:
            raise RuntimeError(
                f"The was an error while loading {snowflake_target_table} to Snowflake. Details: {ex}."
            )

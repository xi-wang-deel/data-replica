
from airflow.exceptions import AirflowSkipException
from airflow.models import Variable
from airflow.models.baseoperator import BaseOperator
from datetime import datetime, timedelta, timezone
from deel_custom_packages.hooks.jira import JiraHook, JiraAdminHook
from deel_custom_packages.utils.airflow_utils import write_dict_csv, log, run_in_parallel
from deel_custom_packages.utils.aws_utils import S3Interface, Secrets, prep_copy_file
from deel_custom_packages.utils.snowflake_utils import sf_prod_conn


class JiraApiOperator(BaseOperator):
    """
    Gets data from the Jira API and stores it in S3. Takes the arguments
    - dataset - determines the endpoint to be used to get the data. See execute function for all options.
    - backfill - defaults to False. Backfills the data where applicable.
    - cursor - defaults to None. used to paginate where applicable.
    - is_paginated - defaults to true. Used to determine if only one API call is made or several based on pagination.
    """
    def __init__(
            self,
            dataset: str,
            backfill: bool = False,
            cursor: str = None,
            is_paginated : bool = True,
            start_at: int = 0,
            end_at: int = None,
            *args,
            **kwargs,
            ):
        super().__init__(*args, **kwargs)
        self.table_name = dataset
        self.backfill = backfill
        self.cursor = cursor
        self.is_paginated = is_paginated
        self.start_at = int(start_at) if start_at else 0
        self.end_at = int(end_at) if end_at else None

    def execute(self, context):
        self.hook = JiraHook(**context)
        if self.table_name == "jira_audit_logs":
            copy_query = self._get_data(
                endpoint="/rest/api/3/auditing/record",
                is_paginated=self.is_paginated,
                backfill=self.backfill,
                context=context,
            )

        elif self.table_name == "jira_custom_field_values":
            copy_query = self._get_data(
                endpoint="/rest/api/3/issue/createmeta?&expand=projects.issuetypes.fields",
                is_paginated=self.is_paginated,
                backfill=self.backfill,
                context=context,
            )

        elif self.table_name == "jira_issue_boards":
            copy_query = self._get_issue_boards()

        elif self.table_name == "jira_service_desk_requests":
            copy_query = self._get_service_desk_requests(start_at=self.start_at, end_at=self.end_at)

        elif self.table_name == "jira_group_members":
            copy_query = self._get_group_members()

        return copy_query

    def _get_data(self, endpoint: str, is_paginated: bool, backfill: bool, context: dict):
        """
        Get the data from the API and store it as a CSV in S3
        """
        last_ds = datetime.strptime(context['ds'], "%Y-%m-%d").date()
        current_ds = last_ds + timedelta(days=1)
        from_ds = last_ds
        to_ds = current_ds

        if backfill:
            log.info("Backfilling data, running monthly batches")
            last_month_start_ds = last_ds.replace(day=1)
            current_month_start_ds = (last_month_start_ds + timedelta(days=32)).replace(day=1)
            from_ds = last_month_start_ds
            to_ds = current_month_start_ds

        if is_paginated:
            log.info(f"Getting data from {from_ds} to {to_ds}")
            params = {
                "from": from_ds,
                "to": to_ds,
                "offset": 0,
            }
            has_more = True
            merged_data = []
            while has_more:
                results = self.hook.get(endpoint=endpoint, params=params, data_keypath="records")

                if results:
                    merged_data += results
                    params["offset"] += 1000
                else:
                    has_more = False
        else:
            merged_data = self.hook.get(endpoint=endpoint, data_keypath="records")

        if not merged_data:
            raise AirflowSkipException("No data to process, skipping downstream tasks")

        # Table specific transformations
        if self.table_name == "jira_audit_logs":
            merged_data = list(map(lambda d: {**d, 'created': d['created'][:-5] + 'Z'}, merged_data))

        if self.table_name == "jira_custom_field_values":
            custom_fields = set()
            custom_field_values = []
            for project in merged_data["projects"]:
                for issue_type in project["issuetypes"]:
                    for field, field_details in issue_type["fields"].items():
                        if (
                            field.startswith("customfield_")
                            and field not in custom_fields
                            and "allowedValues" in set(field_details.keys())
                        ):
                            custom_fields.add(field)
                            custom_field_values.append(
                                {"id": field, "allowed_values": field_details["allowedValues"]}
                            )
            merged_data = custom_field_values

        csv_headers = list({key for dat in merged_data for key in dat.keys()})
        csv_files = [
            write_dict_csv(
                f"{self.table_name}_delta.csv",
                {"headers": csv_headers, "rows": merged_data}
                )
            ]
        log.info(csv_files)
        s3 = S3Interface()
        sql_copy = prep_copy_file(s3, csv_files, self.table_name, do_truncate=False)
        return sql_copy

    def _get_group_members(self):
        """
        Get the data from the API and store it as a CSV in S3.
        Uses pagination to get the data.
        """
        merged_data = []
        endpoint = "/rest/api/3/group/member"
        groups = sf_prod_conn.execute_query(
            query="select groupid as id from raw.jira_stream.groups where groupid is not null",
            returns_results=True
        )
        groups_list = [group["ID"] for group in groups]
        page_size = 50
        for group_id in groups_list:
            params = {
                "startAt": 0,
                "maxResults": page_size,
            }
            has_more = True
            params["groupId"] = group_id
            while has_more:
                results = self.hook.get(endpoint=endpoint, params=params, data_keypath="values")
                if results:
                    results_with_group_id = [
                        {**r, "group_id": group_id, "ingested_at": datetime.now(timezone.utc)} for r in results
                        ]
                    merged_data += results_with_group_id
                    params["startAt"] += page_size
                    if len(results) < page_size:
                        has_more = False
                else:
                    has_more = False

        return self._process_data(data=merged_data)

    def _get_service_desk_requests(self, start_at: int = 0, end_at: int = None):
        """
        Get data from the Jira service desk API and store it as a CSV in S3.
        Uses pagination to get the data with parallel processing.
        If start_at is provided, it will start from that value, otherwise it will start from the last known value.
        If end_at is provided, it will stop at that value, otherwise it will run until the end of the data.
        The data is processed in batches of 100 pages, 10,000 rows at a time.
        """
        page_size = 100
        max_workers = 10
        batch_size = max_workers
        batch_number = 1
        start_at_var = int(Variable.get("jira_service_desk_requests_start_at", default_var=0))
        start_at = start_at if start_at > 0 else start_at_var
        merged_data = []
        while True:
            batch_start_at_values = [start_at + (i * page_size) for i in range(batch_size)]

            log.info(f"Processing batch {batch_number}: pages {start_at//page_size + 1} to {start_at//page_size + batch_size}")  # noqa: E501

            batch_results = run_in_parallel(
                func=self._get_service_desk_requests_single_page,
                args=batch_start_at_values,
                max_workers=max_workers,
                task_name=f"Get service requests batch {batch_number}"
            )

            batch_total_results = 0
            is_last_page = False
            for page_results in batch_results:
                if page_results["values"]:
                    batch_total_results += len(page_results["values"])
                    merged_data.extend(page_results["values"])
                if page_results["is_last_page"]:
                    is_last_page = True

            log.info(f"Batch {batch_number} returned {batch_total_results} results")

            if is_last_page or (end_at and start_at >= end_at):
                log.info(
                    f"""
                    Reached end of data due to the following conditions:
                    We reached the last page: {is_last_page}
                    We reached the desired end_at value: {end_at}
                    """
                )
                Variable.set("jira_service_desk_requests_start_at", max(start_at - 2000, 0))
                break

            start_at += batch_size * page_size
            batch_number += 1

        log.info(f"Total records fetched: {len(merged_data)}")
        return self._process_data(data=merged_data)

    def _get_service_desk_requests_single_page(self, start_at):
        """
        Fetch a single page of service desk requests.
        """
        endpoint = "/rest/servicedeskapi/request"
        page_size = 100
        params = {
            "startAt": start_at,
            "limit": page_size,
        }

        results = self.hook.get(endpoint=endpoint, params=params)
        if results:
            final_results = {
                "values": [{**r, "ingested_at": datetime.now(timezone.utc)} for r in results["values"]],
                "is_last_page": results["isLastPage"]
                }
            return final_results
        return None

    def _get_issue_boards(self):
        """
        Get the data from the API and store it as a CSV in S3.
        Uses pagination to get the data.
        """
        merged_data = []
        boards = sf_prod_conn.execute_query(
            query="select id from raw.jira_stream.boards where id is not null and not isprivate",
            returns_results=True
        )
        boards_list = [board["ID"] for board in boards]
        page_size = 1000
        for board_id in boards_list:
            params = {
                "startAt": 0,
                "maxResults": page_size,
                "fields": "keys",
            }
            endpoint = f"/rest/agile/1.0/board/{board_id}/issue"
            has_more = True
            while has_more:
                results = self.hook.get(endpoint=endpoint, params=params, data_keypath="issues")
                if results:
                    results_with_board_id = [
                        {**r, "board_id": board_id, "ingested_at": datetime.now(timezone.utc)} for r in results
                        ]
                    merged_data += results_with_board_id
                    params["startAt"] += page_size
                else:
                    log.info(f"No data to process for board {board_id}, skipping")

                if len(results) < page_size:
                    has_more = False

        return self._process_data(data=merged_data)

    def _process_data(self, data: list):
        """
        Process the data from the API and store it as a CSV in S3.
        """
        csv_headers = list({key for dat in data for key in dat.keys()})
        csv_files = [
            write_dict_csv(
                f"{self.table_name}_delta.csv",
                {"headers": csv_headers, "rows": data}
                )
            ]
        log.info(csv_files)
        s3 = S3Interface()
        sql_copy = prep_copy_file(s3, csv_files, self.table_name, do_truncate=False)
        return sql_copy


class JiraAdminApiOperator(BaseOperator):

    def __init__(
            self,
            dataset: str,
            cursor: str = None,
            is_paginated: bool = False,
            *args,
            **kwargs,
            ):
        super().__init__(*args, **kwargs)
        self.table_name = dataset
        self.cursor = cursor
        self.is_paginated = is_paginated
        self.organization_id = Secrets.get_secret("JIRA_ORGANIZATION_ID")

    def execute(self, context):
        self.hook = JiraAdminHook(**context)
        if self.table_name == "jira_users":
            copy_query = self._get_data(
                endpoint=f"admin/v1/orgs/{self.organization_id}/users",
                cursor=self.cursor,
                context=context
            )

            return copy_query

    def _get_data(self, endpoint: str, cursor: str, context: dict):
        """
        Get the data from the Jira admin API and store it as a CSV in S3.
        Uses cursor param to paginate. The value is pulled and stored back in Airflow variables.
        """
        if not cursor:
            params = {}
        else:
            params = {
                "cursor": cursor
            }
        has_more = True
        merged_data = []
        while has_more:
            results = self.hook.get(endpoint=endpoint, params=params, actual_data_keypath="data")
            data = results["data"]
            next_link = results["links"].get("next")
            if data:
                merged_data += data
            if next_link:
                next_cursor = next_link.split("?cursor=")[1]
                params["cursor"] = next_cursor
            else:
                has_more = False
                last_known_cursor = params["cursor"]

        if not merged_data:
            raise AirflowSkipException("No data to process, skipping downstream tasks")

        csv_headers = list({key for dat in merged_data for key in dat.keys()})
        csv_files = [
            write_dict_csv(
                f"{self.table_name}_delta.csv",
                {"headers": csv_headers, "rows": merged_data}
                )
            ]
        log.info(csv_files)
        s3 = S3Interface()
        sql_copy = prep_copy_file(s3, csv_files, self.table_name, do_truncate=False)
        context["ti"].xcom_push(key="sql_copy", value=sql_copy)
        context["ti"].xcom_push(key="csv_headers", value=csv_headers)
        context["ti"].xcom_push(key="last_known_cursor", value=last_known_cursor)

        return sql_copy

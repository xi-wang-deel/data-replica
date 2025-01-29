import os
import logging
from airflow.exceptions import AirflowException
from airflow.models.baseoperator import BaseOperator
from datetime import datetime, timedelta
from deel_custom_packages.utils.airflow_utils import make_request, write_dict_csv, is_prod
from deel_custom_packages.utils.aws_utils import S3Interface, Secrets, prep_copy_file
from deel_custom_packages.utils.snowflake_utils import execute_query
from time import sleep

log = logging.getLogger("airflow.task")
raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")


class CalComV2(BaseOperator):
    """
    Operator to get data from CalCom
    """

    def __init__(self, dataset: str, *args, **kwargs):
        self.dataset = dataset
        self.base_url = "https://api.cal.com/v2"
        self.api_key = Secrets.get_secret("CAL_COM_API_KEY")
        self.headers = {
            "Authorization": f"Bearer {self.api_key}",
            "Content-Type": "application/x-www-form-urlencoded",
        }
        super().__init__(*args, **kwargs)

    def execute(self, context: dict):
        if self.dataset == "cal_group_event_types":
            data = self._get_group_event_types(context)

        elif self.dataset == "cal_slots":
            data = self._get_slots(context)

        elif self.dataset == "cal_user_event_types":
            data = self._get_user_event_types(context)

        elif self.dataset == "cal_users":
            data = self._get_users()

        else:
            raise AirflowException(f"Dataset {self.dataset} is not supported")

        if data:
            csv_headers = list({key for dat in data for key in dat.keys()})
            csv_files = [
                write_dict_csv(
                    filename=f"{self.dataset}_delta.csv",
                    data={"headers": csv_headers, "rows": data},
                )
            ]
            log.info(csv_files)
            s3 = S3Interface()
            sql_copy = prep_copy_file(s3, csv_files, self.dataset, do_truncate=False, wipe_local_files=True)
            context["ti"].xcom_push(key="sql_copy", value=sql_copy)
            context["ti"].xcom_push(key="csv_headers", value=csv_headers)

    def _str_to_sf_timestamp_tz(self, timestamp_str: str) -> str:
        try:
            timestamp_dt = datetime.strptime(timestamp_str, "%Y%m%dT%H%M%S.%f%z")
        except ValueError:
            timestamp_dt = datetime.strptime(timestamp_str, "%Y%m%dT%H%M%S%z")

        return timestamp_dt.isoformat()

    def _get_endpoint_data(self, endpoint: str, params: dict = {}, headers: dict = {}) -> str:
        """
        Gets data from an endpoint with retry logic for 429 Too Many Requests errors.
        """
        all_headers = {**self.headers, **headers} if headers else self.headers
        url = f"{self.base_url}/{endpoint}"
        retry_count = 0
        max_retries = 3
        wait_time = 60

        while retry_count <= max_retries:
            try:
                log.info(f"Getting data from {url} with params {params}")
                r = make_request(url=url, headers=all_headers, params=params)
                r.raise_for_status()
                return r.json()

            except Exception as e:
                if "r" in locals() and r.status_code == 429:
                    retry_count += 1
                    if retry_count > max_retries:
                        error_message = (
                            f"Error: Received 429 Too Many Requests more than {max_retries} times. "
                            f"Aborting. Last Response: {r.json() if hasattr(r, 'json') else r.text}"
                        )
                        raise AirflowException(error_message)
                    log.warning(
                        f"Received 429 Too Many Requests. Retrying in {wait_time} seconds "
                        f"(attempt {retry_count}/{max_retries})."
                    )
                    sleep(wait_time)
                else:
                    error_message = f"Error in creating the report: {e}"
                    raise AirflowException(error_message)

    def _get_group_event_types(self, context: dict):
        response = self._get_endpoint_data("event-types")
        results = response["data"]["eventTypeGroups"]
        execution_ts = context["ts_nodash_with_tz"]

        data = []
        for result in results:
            for event_type in result["eventTypes"]:
                required_data = {
                    "event_id": event_type["id"],
                    "event_title": event_type["title"],
                    "event_description": event_type["description"],
                    "event_slug": event_type["slug"],
                    "event_length": event_type["length"],
                    "membership_role": result["membershipRole"],
                    "event_types": result["eventTypes"],
                    "booker_url": result["bookerUrl"],
                    "profile": result["profile"],
                    "team_id": result["teamId"],
                    "parent_id": result.get("parentId"),
                    "metadata": result["metadata"],
                    "extracted_date": self._str_to_sf_timestamp_tz(execution_ts),
                }
                data.append(required_data)

        return data

    def _get_slots(self, context: dict):
        start_date = context["logical_date"].strftime("%Y-%m-%d")
        end_date = (context["logical_date"] + timedelta(days=30)).strftime("%Y-%m-%d")
        events_query = f"""
            -- get only current events. if an event is deleted, we get a 404 if we try to get it's slots
            select
                distinct event_id
            from {raw_db}.api.cal_group_event_types
            where true
                and event_id is not null
                and extracted_date = (select max(extracted_date) from {raw_db}.api.cal_group_event_types)
            union
            select
                distinct event_id
            from {raw_db}.api.cal_user_event_types
            where true
                and event_id is not null
                and extracted_date = (select max(extracted_date) from {raw_db}.api.cal_user_event_types)
        """

        events = [
            event["EVENT_ID"] for event in
            execute_query(query=events_query, role=role, warehouse=warehouse, returns_results=True)
        ]

        data = []
        for event in events:
            params = {"startTime": start_date, "endTime": end_date, "eventTypeId": event}
            response = self._get_endpoint_data("slots/available", params=params)
            slots = response.get("data", {}).get("slots", {})
            execution_ts = context["ts_nodash_with_tz"]
            for date_, times_ in slots.items():
                for time_entry in times_:
                    data.append({
                        "date": date_,
                        "time": time_entry["time"],
                        "event_id": event,
                        "extracted_date": self._str_to_sf_timestamp_tz(execution_ts),
                    })

        return data

    def _get_users(self):
        params = {
            "take": 250,
            "skip": 0,
        }
        has_more = True
        data = []
        while has_more:
            response = self._get_endpoint_data("organizations/14555/users/", params=params)
            page_data = response["data"]
            data.extend(page_data)
            has_more = False if len(page_data) < params["take"] else True
            params["skip"] += 250

        return data

    def _get_user_event_types(self, context: dict):
        users_query = f"select distinct username from {raw_db}.api.cal_users where username is not null"
        users = [
            user["USERNAME"] for user in
            execute_query(query=users_query, role=role, warehouse=warehouse, returns_results=True)
        ]
        data = []
        for user in users:
            params = {"username": user}
            headers = {"cal-api-version": "2024-06-14"}
            response = self._get_endpoint_data("event-types", params=params, headers=headers)
            for result in response["data"]:
                execution_ts = context["ts_nodash_with_tz"]
                required_data = {
                    "event_id": result["id"],
                    "event_title": result["title"],
                    "event_owner_id": result["ownerId"],
                    "event_description": result["description"],
                    "event_slug": result["slug"],
                    "event_length": result["lengthInMinutes"],
                    "minimum_booking_notice": result["minimumBookingNotice"],
                    "is_instant_event": result["isInstantEvent"],
                    "extracted_date": self._str_to_sf_timestamp_tz(execution_ts)
                }
                data.append(required_data)

        return data

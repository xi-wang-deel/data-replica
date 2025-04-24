import os
import logging
import time
from airflow.exceptions import AirflowException, AirflowSkipException
from airflow.models.baseoperator import BaseOperator
from concurrent.futures import ThreadPoolExecutor, as_completed
from datetime import datetime, timedelta, date
from deel_custom_packages.hooks.calcom import CalcomHook
from deel_custom_packages.utils.airflow_utils import write_dict_csv, is_prod
from deel_custom_packages.utils.aws_utils import S3Interface, prep_copy_file
from deel_custom_packages.utils.snowflake_utils import execute_query


log = logging.getLogger("airflow.task")
raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "DEV")
max_workers = 10


class CalComV2(BaseOperator):
    """
    Operator to get data from CalCom
    """

    def __init__(
            self,
            dataset: str,
            start_date: str = None,
            end_date: str = None,
            backfill: bool = False,
            *args,
            **kwargs
            ):
        self.dataset = dataset
        self.start_date = start_date
        self.end_date = end_date
        self.backfill = backfill
        super().__init__(*args, **kwargs)

    def execute(self, context: dict):
        self.hook = CalcomHook(**context)
        if self.dataset == "cal_group_event_types":
            data = self._get_group_event_types(context)

        elif self.dataset == "cal_slots":
            data = self._get_slots(context)

        elif self.dataset == "cal_user_event_types":
            data = self._get_user_event_types(context)

        elif self.dataset == "cal_users":
            data = self._get_users()

        elif self.dataset == "cal_bookings_v2":
            data = self._get_generic_endpoint(endpoint="v2/bookings")

        elif self.dataset == "cal_routing_forms":
            data = self._get_generic_endpoint(endpoint="v2/organizations/14555/routing-forms")

        elif self.dataset == "cal_routing_form_responses":
            data = self._get_routing_form_responses()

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

        else:
            raise AirflowSkipException(f"No data found for dataset {self.dataset}, skipping downstream tasks")

    def _str_to_sf_timestamp_tz(self, timestamp_str: str) -> str:
        try:
            timestamp_dt = datetime.strptime(timestamp_str, "%Y%m%dT%H%M%S.%f%z")
        except ValueError:
            timestamp_dt = datetime.strptime(timestamp_str, "%Y%m%dT%H%M%S%z")

        return timestamp_dt.isoformat()

    def _to_yyyy_mm_dd(self, input_date):
        """
        Convert a date or string to the format YYYY-MM-DDTHH:MM:SSZ, but always with the time set to 00:00:00Z.
        """
        if isinstance(input_date, (datetime, date)):
            return f"{input_date.strftime('%Y-%m-%d')}T00:00:00Z"

        elif isinstance(input_date, str):
            formats = [
                "%Y-%m-%d",
                "%Y-%d-%m",
                "%d-%m-%Y",
                "%d/%m/%Y",
                "%Y/%m/%d",
                "%Y-%m-%d %H:%M:%S",
                "%Y-%m-%dT%H:%M:%S",
            ]
            for fmt in formats:
                try:
                    parsed = datetime.strptime(input_date, fmt)
                    return f"{parsed.strftime('%Y-%m-%d')}T00:00:00Z"
                except ValueError:
                    continue
            raise ValueError(f"Unrecognized date format: {input_date}")

        else:
            raise TypeError("Input must be a string, datetime, or date")

    def _get_endpoint_data(self, endpoint: str, params: dict = {}, headers: dict = {}, **kwargs) -> str:
        """
        Gets data from an endpoint with retry logic for 429 Too Many Requests errors.
        """
        if headers:
            self.hook.headers.update(headers)

        return self.hook.get(endpoint, params=params, **kwargs)

    def _get_group_event_types(self, context: dict):
        results = self._get_endpoint_data(
            endpoint="/v2/event-types",
            data_keypath="data.eventTypeGroups"
        )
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

    def _get_single_event_slots(self, event, context: dict):
        start_date = context["logical_date"].strftime("%Y-%m-%d")
        end_date = (context["logical_date"] + timedelta(days=30)).strftime("%Y-%m-%d")
        params = {"startTime": start_date, "endTime": end_date, "eventTypeId": event}
        slots = self._get_endpoint_data(
            endpoint="v2/slots/available",
            params=params,
            data_keypath="data.slots",
            skip_if_error=True,
        )
        execution_ts = context["ts_nodash_with_tz"]
        if slots:
            slots_data = []
            for date_, times_ in slots.items():
                for time_entry in times_:
                    data = {
                        "date": date_,
                        "time": time_entry["time"],
                        "event_id": event,
                        "extracted_date": self._str_to_sf_timestamp_tz(execution_ts),
                    }
                    slots_data.append(data)

            return slots_data

    def _get_slots(self, context: dict):
        events_query = f"""
            -- get only current events. if an event is deleted, we get a 404 if we try to get it's slots
            select
                distinct event_id
            from {raw_db}.api.cal_group_event_types
            where true
                and event_id is not null
                and extracted_date = (select max(extracted_date) from {raw_db}.api.cal_group_event_types)
            union all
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
        slots = []
        total_batches = (len(events) + max_workers - 1) // max_workers
        with ThreadPoolExecutor(max_workers=max_workers) as executor:
            futures = []

            for idx, event in enumerate(events):
                futures.append(executor.submit(self._get_single_event_slots, event, context))

                if (idx + 1) % max_workers == 0 or idx == len(events) - 1:
                    batch_number = (idx // max_workers) + 1
                    batch_results = []

                    for future in as_completed(futures[-max_workers:]):
                        if future.result():
                            batch_results.extend(future.result())
                        else:
                            log.warning("No data found for event")

                    slots.extend(batch_results)
                    log.info(f"Processed batch {batch_number} of {total_batches}.Pausing for 2 seconds")
                    time.sleep(2)

        return slots

    def _get_users(self):
        params = {
            "take": 250,
            "skip": 0,
        }
        has_more = True
        data = []
        while has_more:
            page_data = self._get_endpoint_data(
                endpoint="v2/organizations/14555/users/",
                params=params,
                data_keypath="data"
            )
            data.extend(page_data)
            has_more = False if len(page_data) < params["take"] else True
            params["skip"] += 250

        return data

    def _get_single_user_event_types(self, user, context: dict):
        params = {"username": user}
        headers = {"cal-api-version": "2024-06-14"}
        response_data = self._get_endpoint_data(
            endpoint="v2/event-types",
            params=params,
            headers=headers,
            data_keypath="data",
            skip_if_error=True,
        )
        data = []
        if response_data:
            for result in response_data:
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

    def _get_user_event_types(self, context: dict):
        users_query = f"select distinct username from {raw_db}.api.cal_users where username is not null"
        users = [
            user["USERNAME"] for user in
            execute_query(query=users_query, role=role, warehouse=warehouse, returns_results=True)
        ]
        events = []
        total_batches = (len(users) + max_workers - 1) // max_workers

        with ThreadPoolExecutor(max_workers=max_workers) as executor:
            futures = []

            for idx, user in enumerate(users):
                futures.append(executor.submit(self._get_single_user_event_types, user, context))

                if (idx + 1) % max_workers == 0 or idx == len(users) - 1:
                    batch_number = (idx // max_workers) + 1
                    batch_results = []

                    for future in as_completed(futures[-max_workers:]):
                        if future.result():
                            batch_results.extend(future.result())
                        else:
                            log.warning("No data found for event")

                    events.extend(batch_results)
                    log.info(f"Processed batch {batch_number} of {total_batches}.Pausing for 2 seconds")
                    time.sleep(2)

        return events

    def _get_generic_endpoint(self, endpoint: str):
        """
        Get data from a generic endpoint with pagination.
        """
        params = {
            "take": 250,
            "skip": 0,
        }
        if self.backfill:
            params.update({
                "afterCreatedAt": self._to_yyyy_mm_dd(self.start_date),
                "beforeCreatedAt": self._to_yyyy_mm_dd(self.end_date),
            })
        else:
            params.update({
                "afterUpdatedAt": self._to_yyyy_mm_dd(self.start_date),
                "beforeUpdatedAt": self._to_yyyy_mm_dd(self.end_date),
            })
        has_more = True
        data = []
        while has_more:
            page_data = self._get_endpoint_data(
                endpoint=endpoint,
                params=params,
                data_keypath="data",
                headers={"cal-api-version": "2024-08-13"}
            )
            data += page_data
            has_more = False if len(page_data) < params["take"] else True
            params["skip"] += 250

        return data

    def _get_single_routing_form_responses(self, form):
        endpoint = f"/v2/organizations/14555/routing-forms/{form}/responses"
        self.backfill = True  # setting to true to enforce it to use CreatedAt since it doesn't have updatedAt
        return self._get_generic_endpoint(endpoint=endpoint)

    def _get_routing_form_responses(self):
        forms_query = f"select distinct id from {raw_db}.api.cal_routing_forms where id is not null"
        forms = [
            form["ID"] for form in
            execute_query(query=forms_query, role=role, warehouse=warehouse, returns_results=True)
        ]
        responses = []
        total_batches = (len(forms) + max_workers - 1) // max_workers

        with ThreadPoolExecutor(max_workers=max_workers) as executor:
            futures = []

            for idx, form in enumerate(forms):
                futures.append(executor.submit(self._get_single_routing_form_responses, form))

                if (idx + 1) % max_workers == 0 or idx == len(forms) - 1:
                    batch_number = (idx // max_workers) + 1
                    batch_results = []

                    for future in as_completed(futures[-max_workers:]):
                        if future.result():
                            batch_results.extend(future.result())
                        else:
                            log.warning("No data found for form")

                    responses.extend(batch_results)
                    log.info(f"Processed batch {batch_number} of {total_batches}.Pausing for 2 seconds")
                    time.sleep(2)

        return responses

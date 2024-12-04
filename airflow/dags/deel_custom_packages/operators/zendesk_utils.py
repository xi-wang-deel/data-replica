import os
import logging
from datetime import datetime, timedelta
from airflow import AirflowException
from airflow.models import Variable, SkipMixin
from airflow.models.baseoperator import BaseOperator
from deel_custom_packages.utils.snowflake_utils import snowflake_connection, get_last_updated_at
from deel_custom_packages.utils.aws_utils import S3Interface, Secrets, prep_copy_file
from deel_custom_packages.utils.airflow_utils import make_request, write_dict_csv


log = logging.getLogger("airflow.task")


class ZendeskApiOperator(BaseOperator, SkipMixin):
    _ZENDES_USER = Secrets.get_secret("ZENDES_USER")
    _ZENDES_PSWD = Secrets.get_secret("ZENDESK_PASSWORD")
    AUDIT_TABLE_NAME = "zd_ticket_audit"
    AUDIT_LOGS_TABLE_NAME = "zd_ticket_audit_logs"
    JIRA_TABLE_NAME = "zd_jira_links"
    METRICS_EVENTS_TABLE_NAME = "zd_metric_events"

    def __init__(self, dataset: str, date: str = None, **kwargs):
        super().__init__(**kwargs)

        self.dataset = dataset
        self.base_url = "https://letsdeel.zendesk.com/api/v2"
        self.db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
        self.schema = "api"
        self.date = date

    def execute(self, context) -> None:
        if self.dataset == "audits":
            data = self._get_audits()
            csv_files = set(
                write_dict_csv(
                    f"{self.AUDIT_TABLE_NAME}_{name}.csv".replace("_.", "."), data
                )
                for name, data in data.items()
            )

        elif self.dataset == "jira_links":
            data = self._get_jira_links()
            csv_files = [write_dict_csv(self.JIRA_TABLE_NAME + ".csv", data)]

        elif self.dataset == "metric_events":
            data = self._get_ticket_metric_events()
            csv_files = [write_dict_csv(self.METRICS_EVENTS_TABLE_NAME + ".csv", data)]

        elif self.dataset == "audit_logs":
            copy_query = self._get_audit_logs()
            log.info(copy_query)
            return copy_query

        elif self.dataset == "zd_support_root_cause_records":
            copy_query = self._get_custom_object_records(
                custom_object="support_root_cause",
                dataset="zd_support_root_cause_records",
                date=self.date,
                **context
            )
            return copy_query

        else:
            raise ValueError(f'The dataset provided "{self.dataset}" is invalid')

        # Save and load into Snowflake
        s3 = S3Interface()
        return prep_copy_file(s3, csv_files, "zendesk")

    def _get_audits(self):

        rerun_id = Variable.get("zendesk_api_rerun_ticket_id", None)

        if not rerun_id:
            endpoint_url = self.base_url + "/ticket_audits"
            stop_date = self._get_last_audit_date()
        else:
            log.info(f"Rerunning Ticket ID: {rerun_id}")
            Variable.set("zendesk_api_rerun_ticket_id", "")
            endpoint_url = f"{self.base_url}/tickets/{rerun_id}/audits"
            stop_date = (
                datetime.now()
            )  # This will only work if there is no more than one page to process

        audit_date = datetime.now()
        holder = self._record_holder()
        cnt = 1
        while endpoint_url and audit_date >= stop_date:

            log.info("Downloading from following URL:" + endpoint_url)
            audits = make_request(
                endpoint_url, auth=(self._ZENDES_USER, self._ZENDES_PSWD)
            ).json()
            endpoint_url = audits.get("before_url")

            log.info(f"Looking at page {cnt} from the Zendek API. {endpoint_url}")

            for audit in audits["audits"]:

                has_history = False
                audit_date = datetime.strptime(
                    audit["created_at"], "%Y-%m-%dT%H:%M:%SZ"
                )
                id_fields = {
                    "audit_id": audit["id"],
                    "ticket_id": audit["ticket_id"],
                }

                for event in audit["events"]:

                    event_values = event.get("value")
                    if (
                        not event_values
                        or not isinstance(event_values, dict)
                        or not event_values.get("history")
                    ):
                        continue

                    if not has_history:
                        has_history = True

                    extra = {
                        **id_fields,
                        "event_id": event["id"],
                        "event_type": event.get("type"),
                        "visitor_id": event_values.get("visitor_id"),
                        "chat_id": event_values.get("chat_id"),
                        "tags": str(event_values.get("tags")),
                    }
                    [
                        holder("event_history", {**extra, **e})
                        for e in event_values["history"]
                    ]

                # Create other files if the audit has "history"
                if not has_history:
                    continue

                audit_keys = [
                    "audit_id",
                    "ticket_id",
                    "created_at",
                    "author_id",
                    "channel",
                ]
                audit_vals = [
                    audit["id"],
                    audit["ticket_id"],
                    audit["created_at"],
                    audit["author_id"],
                    audit["via"]["channel"],
                ]
                audit_tables = holder("", dict(zip(audit_keys, audit_vals)))

            cnt += 1
        return audit_tables

    def _record_holder(self):
        records = dict()

        def add_record(key_name: str, data: dict) -> dict:
            records.setdefault(key_name, {"headers": set(), "rows": []})[
                "headers"
            ].update(data.keys())
            records[key_name]["rows"].append(data)

            return records

        return add_record

    def _get_ticket_metric_events(self):
        from_time = Variable.get("zendesk_metric_events_start_time", "0")
        to_time = int(Variable.get("zendesk_metric_events_end_time", "0"))
        endpoint_url = (
            self.base_url + "/incremental/ticket_metric_events?start_time=" + from_time
        )
        data = []
        end_time = from_time
        all_keys = set()
        while endpoint_url:
            links = make_request(
                endpoint_url, auth=(self._ZENDES_USER, self._ZENDES_PSWD)
            ).json()
            log.info("Downloading from following URL:" + endpoint_url)
            endpoint_url = links.get("next_page")
            data += links.get("ticket_metric_events")
            end_time = links.get("end_time")
            all_keys = all_keys.union(
                set().union(*(d.keys() for d in links.get("ticket_metric_events")))
            )
            if links.get("end_of_stream") or (to_time != 0 and to_time < end_time):
                break

        Variable.set("zendesk_metric_events_start_time", end_time)

        log.info(all_keys)
        if data:
            return {"headers": all_keys, "rows": data}
        return

    def _get_jira_links(self) -> dict:
        if Variable.get("zendesk_jira_full_load", None):
            endpoint_url = self.base_url + "/jira/links"
            Variable.set("zendesk_jira_full_load", "")
        else:
            last_id = self._get_last_ticket_id()
            endpoint_url = f"{self.base_url}/jira/links?page[after]={last_id}"

        data = []
        while endpoint_url:
            log.info("Downloading from following URL:" + endpoint_url)
            links = make_request(
                endpoint_url, auth=(self._ZENDES_USER, self._ZENDES_PSWD)
            ).json()
            endpoint_url = links["meta"].get("after_cursor")
            data += links.get("links")

        if data:
            return {"headers": data[0].keys(), "rows": data}
        return

    def _get_last_audit_date(self) -> datetime:
        # Query Snowflake to get the max audit date to use as a stopping point
        target_db = os.getenv("SNOWFLAKE_TRANSFORMATION_DB")
        qry = f"""
            select
                to_varchar(ifnull(dateadd(h, -3, max(created_at)), '2010-01-01'),
                'yyyy-mm-dd hh:mm:ss')
            from {target_db}.dbt_api_zendesk.{self.AUDIT_TABLE_NAME};
        """
        with snowflake_connection() as con:
            max_date = con.cursor().execute(qry).fetchone()[0]

        log.info(f"Using max audit date as: {max_date}")
        return datetime.strptime(max_date, "%Y-%m-%d %H:%M:%S")

    def _get_last_ticket_id(self) -> str:
        """Get the ID of the oldest open ticket"""
        ana_db = os.getenv("SNOWFLAKE_ANALYTICS_DB")
        # Make table name into var
        qry = f"""
            select ticket_id as id
            from
                {ana_db}.zendesk.zendesk_support_deel__tickets
            where
                status in ('hold', 'open', 'pending', 'new')
            order by created_at
            limit 1
        """
        with snowflake_connection() as con:
            id = con.cursor().execute(qry).fetchone()[0]

        return id

    def _get_audit_logs(self, **context):
        start_date = get_last_updated_at(
            database=self.db,
            schema_name=self.schema,
            table_name=self.AUDIT_LOGS_TABLE_NAME,
            date_col="DATE(created_at)",
            default=None,
        )
        if not start_date:
            log.info(f"{self.AUDIT_LOGS_TABLE_NAME} does not exist, getting data for the last 30 days")
            start_date = datetime.utcnow().date() - timedelta(days=30)
        else:
            log.info(f"Getting data since {start_date}")
        date_col = "filter[created_at][]"
        end_date = datetime.utcnow().date()
        url = self.base_url + f"/audit_logs.json?{date_col}={start_date}&{date_col}={end_date}&page[size]=100"
        log.info(f"getting data from url: {url}")

        merged_audit_logs = []
        has_more = True
        while has_more:
            results = make_request(
                url, auth=(self._ZENDES_USER, self._ZENDES_PSWD)
            )
            if results.status_code != 200:
                log.error(f"ERROR IN THE API! STATUS CODE: {results.status_code}")
                log.error(f"RESPONSE: {results.text}")
                raise AirflowException(f"Error in Zendesk API: {results.text}")
            results = results.json()
            merged_audit_logs += results["audit_logs"]
            has_more = results["meta"]["has_more"]
            url = results["links"]["next"]

        if not merged_audit_logs:
            downstream_tasks = context["task"].get_flat_relatives(upstream=False)
            log.info(
                f"NO NEW DATA TO BE INSERTED! SKIPPING NEXT STEPS... {downstream_tasks}"
            )
            if downstream_tasks:
                self.skip(
                    context["dag_run"], context["ti"].execution_date, downstream_tasks
                )
            return

        csv_headers = list({key for dat in merged_audit_logs for key in dat.keys()})
        csv_files = [
            write_dict_csv(
                f"{self.AUDIT_LOGS_TABLE_NAME}_delta.csv",
                {"headers": csv_headers, "rows": merged_audit_logs}
                )
            ]
        log.info(csv_files)
        s3 = S3Interface()
        sql_copy = prep_copy_file(s3, csv_files, self.AUDIT_LOGS_TABLE_NAME, do_truncate=False)
        return sql_copy

    def _get_custom_object_records(self, custom_object: str, dataset: str, date: str, **context):
        """
        For this endpoint, we cannot filter the data by date. However, we can sort the data by the updated_at
        column in descending order (explains the -). For a given date, the team wants records who's updated_at match
        the day. To achieve this, we oder the data by updated_at desc, then traverse through the results and only
        process data that meets this criteria.
        - If the min updated_at in a given page is greater than the desired date, we skip that page and continue
        - if the min updated_at or max updated_at matches the desired date, we process the page
        - If the max updated_at is less than the desired date, we stop the API calls.
        - Additionally, we add a new extracted_date column to store the desired date.
        """
        updated_at = datetime.fromisoformat(date).date()
        url = f"{self.base_url}/custom_objects/{custom_object}/records"
        params = {
            "sort": "-updated_at",
        }
        has_more = True
        merged_data = []
        min_update_date = None
        max_update_date = None
        while has_more:
            try:
                log.info(f"getting data from: {url} with params {params}.")
                results = make_request(
                    url, auth=(self._ZENDES_USER, self._ZENDES_PSWD), params=params
                )
                results.raise_for_status()
                data = results.json()["custom_object_records"]
                has_more = results.json()["meta"]["has_more"]
                url = results.json()["links"]["next"]
                min_update_date = min(
                    [datetime.fromisoformat(d["updated_at"].replace("Z", "+00:00")).date() for d in data]
                ) if data else None
                max_update_date = max(
                    [datetime.fromisoformat(d["updated_at"].replace("Z", "+00:00")).date() for d in data]
                ) if data else None

                if min_update_date > updated_at:
                    log.info(f"No data to process. min updated_at: {min_update_date} and we want data for {updated_at}")
                    continue

                elif max_update_date == updated_at or min_update_date == updated_at:
                    log.info(f"The is some data to process on this page because we want data for {updated_at}")
                    log.info(f"The min updated_at is {min_update_date} and the max updated_at is {max_update_date}")
                    filtered_data = []
                    for d in data:
                        record_date = datetime.fromisoformat(d["updated_at"].replace("Z", "+00:00")).date()
                        if record_date == updated_at:
                            d["extracted_date"] = updated_at.isoformat()
                            filtered_data.append(d)

                        has_more = results.json()["meta"]["has_more"]
                        merged_data += filtered_data
                    log.info("page data successfully appended")

                elif max_update_date < updated_at:
                    log.info(f"No more data to process. We want data for {updated_at}")
                    log.info(f"The min updated_at is {min_update_date} and the max updated_at is {max_update_date}")
                    has_more = False
                    continue

            except Exception as e:
                raise AirflowException(f"Error in Zendesk get custom object records: {e}")

        if not merged_data:
            downstream_tasks = context["task"].get_flat_relatives(upstream=False)
            log.info(
                f"NO NEW DATA TO BE INSERTED! SKIPPING NEXT STEPS... {downstream_tasks}"
            )
            if downstream_tasks:
                self.skip(
                    context["dag_run"], context["ti"].execution_date, downstream_tasks
                )
            return

        csv_headers = list({key for dat in merged_data for key in dat.keys()})
        csv_files = [
            write_dict_csv(
                f"{dataset}_delta.csv",
                {"headers": csv_headers, "rows": merged_data}
                )
            ]
        log.info(csv_files)
        s3 = S3Interface()
        sql_copy = prep_copy_file(s3, csv_files, dataset, do_truncate=False)
        return sql_copy

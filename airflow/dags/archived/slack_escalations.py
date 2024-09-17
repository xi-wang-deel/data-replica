import logging
import os
import json
import requests
from typing import Any, Dict, List
from datetime import datetime
from airflow.decorators import dag, task
from airflow import AirflowException

from snowflake_utils import snowflake_connection
from slack_utils import slack_alert
from deel_custom_packages.utils.aws_utils import Secrets


default_args = {
    "start_date": datetime(2022, 7, 26),
    "on_failure_callback": slack_alert,
}


@dag(
    "slack_escalations",
    schedule_interval="@hourly",
    default_args=default_args,
    catchup=False,
)
def airflow_logs():

    raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")

    @task
    def fetch_data(endpoint: str) -> List[dict]:
        logging.info(f"Fetching data from endpoint {endpoint}")

        url = f"https://slack.com/api/{endpoint}"
        headers = {"Authorization": f'Bearer {Secrets.get_secret("SLACK_AIRFLOW_TOKEN")}'}
        data = {}
        if endpoint == "conversations.history":
            data = {"channel": "C02NE8F96BW"}

        cols = get_columns(endpoint)
        cursor, rows = "", []
        while cursor is not None:
            r: Dict[Any] = requests.post(
                url + f"?sort=timestamp&cursor={cursor}", headers=headers, data=data
            ).json()
            if r.get("ok") is not True:
                raise AirflowException(
                    f'Bad request to {url + f"?cursor={cursor}"}:\n{r}'
                )

            cursor = r.get("response_metadata", {}).get("next_cursor")
            cursor = cursor if cursor != "" else None

            if endpoint == "conversations.history":
                for msg in r["messages"]:
                    if msg.get("username") != "Service Desk Escalation":
                        continue

                    row = cols.copy()
                    row.update(
                        {
                            line.split(":")[0]
                            .replace(" ", "_")
                            .lower(): line.split(": ")[-1]
                            .replace("<", "")
                            .replace(">", "")
                            .replace("@", "")
                            .replace("`", "")
                            for line in msg["text"].split("\n")
                            if line.split(":")[0].replace(" ", "_").lower() in cols
                        }
                    )
                    row.update(
                        {
                            "escalated_at": datetime.utcfromtimestamp(
                                float(msg.get("ts"))
                            ),
                            "message": msg.get("text").replace("'", "''"),
                        }
                    )

                    row["jira_issue_keys"] = get_jira_key(row.get("ticket"))
                    row["zendesk_ticket_ids"] = get_zendesk_id(row.get("ticket"))
                    rows.append(row)

            elif endpoint == "users.list":
                for user in r["members"]:
                    row = cols.copy()
                    profile: dict = user.pop("profile")
                    user = {k.lower(): v for k, v in user.items() if k.lower() in cols}
                    row.update(user)
                    row.update({"email": profile.get("email")})
                    rows.append(row)

        return json.dumps(rows, default=str)

    def get_jira_key(ticket: str, url: str = "https://letsdeel.atlassian.net/") -> str:
        if not ticket:
            return

        keys = set()
        for section in ticket.split(url):
            key = (
                section.split("/")[-1]
                .replace("|", "")
                .replace(",", "")
                .replace(".", "")
            )
            key = key.split("?")[0].split("#")[0].split("%")[0]
            key_parts = key.split("-")
            if (
                len(key_parts) == 2
                and key_parts[-1].isnumeric()
                and not key_parts[0].isnumeric()
            ):
                keys.add(key)

        return ",".join(keys) if keys else None

    def get_zendesk_id(ticket: str, url: str = "https://letsdeel.zendesk.com/") -> str:
        if not ticket:
            return

        keys = set()
        for section in ticket.split(url):
            key = (
                section.split("/")[-1]
                .replace("|", "")
                .replace(",", "")
                .replace(".", "")
            )
            key = key.split("?")[0].split("#")[0].split("%")[0]
            if key.isnumeric():
                keys.add(key)

        return ",".join(keys) if keys else None

    def get_columns(endpoint: str) -> Dict[str, Any]:
        if endpoint == "conversations.history":
            table_name = "service_desk_escalations"
        elif endpoint == "users.list":
            table_name = "slack_users"

        query = f"""
            select column_name
            from {raw_db}.information_schema.columns
            where table_schema = 'API' and table_name = upper('{table_name}')
            order by 1
        """
        print(query)
        with snowflake_connection() as con:
            cols = con.cursor().execute(query).fetchall()
        return {col[0].lower(): None for col in cols}

    @task
    def append_rows(endpoint: str, rows: str) -> str:
        rows = json.loads(rows)
        if not rows:
            return "No rows to process"

        if endpoint == "conversations.history":
            table_name = "service_desk_escalations"
        elif endpoint == "users.list":
            table_name = "slack_users"

        columns = tuple(get_columns(endpoint).keys())
        rows = [tuple(row.values()) for row in rows]
        query = f"""
        insert into {raw_db}.api.{table_name}({','.join(columns)})
        values ({','.join(['%s'] * len(columns))})
        """
        with snowflake_connection() as con:
            con.cursor().execute(f"truncate table {raw_db}.api.{table_name}")
            con.cursor().executemany(query, rows)
        return f"Processed {len(rows)} rows"

    endpoints = [
        "conversations.history",
        "users.list",
    ]
    for endpoint in endpoints:
        rows = fetch_data(endpoint)
        append_rows(endpoint, rows)


dag = airflow_logs()

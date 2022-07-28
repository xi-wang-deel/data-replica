import os
import json
import requests
from typing import List
from datetime import datetime, timezone
from airflow.decorators import dag, task
from airflow import AirflowException

from snowflake_utils import snowflake_connection
from slack_utils import slack_alert
from aws_utils import aws_secret


default_args = {
    'start_date': datetime(2022,7,26),
    'on_failure_callback': slack_alert,
}

@dag('slack_service_desk_escalations', schedule_interval='@hourly', default_args=default_args, catchup=False)
def airflow_logs():

    @task
    def fetch_data(last_message_date: str) -> List[tuple]:
        endpoint = 'https://slack.com/api/conversations.history'
        headers = {'Authorization': f'Bearer {aws_secret("SLACK_AIRFLOW_TOKEN")}'}
        ts = datetime.strptime(last_message_date, '%Y-%m-%d %H:%M:%S.%f')
        data = {'channel': 'C02NE8F96BW', 'oldest': ts.replace(tzinfo=timezone.utc).timestamp()}
        cursor, rows = '', []

        while cursor is not None:
            r = requests.post(endpoint + f'?sort=timestamp&cursor={cursor}', headers=headers, data=data).json()
            if r.get('ok') != True:
                raise AirflowException(f'Bad request to {endpoint + f"?cursor={cursor}"}:\n{r}')

            cursor = r.get('response_metadata', {}).get('next_cursor')     
            for msg in r['messages']:
                if msg.get('username') != 'Service Desk Escalation':
                    continue
                
                ts = datetime.utcfromtimestamp(float(msg.get('ts')))
                rows.append((ts, msg.get('text').replace("'", "''")))
        rows.sort()
        return json.dumps(rows, default=str)

    @task
    def append_rows(rows: str) -> str:
        rows = json.loads(rows)
        insert_rows = ','.join([f"('{ts}', '{msg}')" for ts, msg in rows])

        raw_db = os.getenv('SNOWFLAKE_RAW_DB', 'RAW')
        query = f"""
        insert into {raw_db}.api.service_desk_escalations(
            escalated_at,
            message
        )
        select 
            escalated_at, 
            message
        from (values {insert_rows} as a (escalated_at, message))
        where not exists (select 1 from {raw_db}.api.service_desk_escalations where escalated_at = a.escalated_at)
        """
        with snowflake_connection() as con:
            con.cursor().execute(query)
        return f'Processed {len(rows)} rows'

    @task
    def get_last_inserted_date() -> str:
        raw_db = os.getenv('SNOWFLAKE_RAW_DB', 'RAW')
        query = f"""
        select ifnull(max(escalated_at), '2000-01-01')::text from {raw_db}.api.service_desk_escalations
        """
        with snowflake_connection() as con:
            last_date: datetime = con.cursor().execute(query).fetchone()[0]
        return last_date
    
    last_message_date = get_last_inserted_date()
    rows = fetch_data(last_message_date)
    append_rows(rows)

dag = airflow_logs()
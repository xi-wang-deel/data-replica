import csv
import logging
import json
import requests
from io import StringIO
import boto3
from airflow.models import BaseOperator, Variable
from airflow.utils.decorators import apply_defaults
from deel_custom_packages.utils.snowflake_utils import snowflake_connection
from deel_custom_packages.utils.aws_utils import aws_secret
from airflow.exceptions import AirflowSkipException
from deel_custom_packages.utils.os.os_utils import OSUtils
from deel_custom_packages.utils.slack_utils import slack
from datetime import datetime

log = logging.getLogger("airflow.task")

FAILURE_LOG_QUERY = """
use role loader;
use warehouse loading;
use schema raw.api;
insert into raw.api.salesforce_failures(
    sf__Id,
    sf__Error,
    data,
    sf__Object,
    run_id,
    run_timestamp
)
select
    $1:sf__Id::varchar as sf__Id,
    $1:sf__Error::varchar as sf__Error,
    $1:data::variant as data,
    $1:sf__Object::varchar as sf__Object,
    $1:run_id::varchar as run_id,
    current_timestamp as run_timestamp
from @s3_salesforce_stage
    (pattern => '{file_pattern}')

"""

DEBUG_QUERY = """
select *
from raw.api.salesforce_failures
where run_id = '{run_id}'
and SF__OBJECT = '{sf_object}'
"""


class SnowflakeToSalesforceOperator(BaseOperator):
    @apply_defaults
    def __init__(
        self,
        model_config: str,
        model_name: str,
        salesforce_object: str,
        operation: str = "insert",
        *args,
        **kwargs,
    ):
        super(SnowflakeToSalesforceOperator, self).__init__(*args, **kwargs)
        self.model_config = model_config
        self.model_name = model_name
        self.salesforce_object = salesforce_object
        self.operation = operation
        self.max_csv_size = 100 * 1024 * 1024  # 100 MB
        self.AUTH_URL = "https://deel.my.salesforce.com/services/oauth2/token"

    def get_snowflake_data(self, last_updated_at):
        """Fetch data from Snowflake"""
        table_name = self.model_config["table_name"]

        columns = [
            x + " as " + y for x, y in self.model_config["column_mappings"].items()
        ]

        snowflake_query = f"""select {','.join(columns)} from {table_name}
            where updated_at > '{last_updated_at}' order by updated_at asc;"""
        last_update_query = f"select max(updated_at) from {table_name}"
        log.info(snowflake_query)
        with snowflake_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(snowflake_query)
            rows = cursor.fetchall()
            columns = [col[0] for col in cursor.description]
            cursor.execute(last_update_query)
            latest_update = cursor.fetchall()
        return columns, rows, latest_update[0][0]

    def create_csv_files(self, columns, rows):
        """Create CSV files in chunks of max 100 MB each"""
        csv_files = []
        file_index = 0
        size_accumulator = 0
        current_file = open(
            f"temp_file_{self.model_name}_{file_index}.csv",
            "w",
            newline="",
            encoding="utf-8",
        )
        writer = csv.writer(current_file)
        writer.writerow(columns)
        for row in rows:
            writer.writerow(row)
            size_accumulator += sum(len(str(cell)) for cell in row)

            if size_accumulator >= self.max_csv_size:
                current_file.close()
                csv_files.append(f"temp_file_{self.model_name}_{file_index}.csv")
                file_index += 1
                current_file = open(
                    f"temp_file_{self.model_name}_{file_index}.csv",
                    "w",
                    newline="",
                    encoding="utf-8",
                )
                writer = csv.writer(current_file)
                writer.writerow(columns)
                size_accumulator = 0

        current_file.close()
        csv_files.append(f"temp_file_{self.model_name}_{file_index}.csv")
        return csv_files

    def authenticate_salesforce(self):
        """Authenticate to Salesforce and get an access token"""
        conn = aws_secret("SALESFORCE_AUTH_CREDENTIALS")
        conn = json.loads(conn)
        params = {
            "grant_type": "password",
            "client_id": conn["client_id"],
            "client_secret": conn["client_secret"],
            "username": conn["username"],
            "password": conn["password"],
        }

        headers = {"User-Agent": "Mozilla/5.0"}

        response = requests.post(self.AUTH_URL, data=params, headers=headers)

        response.raise_for_status()
        return response.json()["access_token"], response.json()["instance_url"]

    def create_bulk_job(self, access_token, instance_url):
        """Create a Salesforce Bulk Job"""
        job_url = f"{instance_url}/services/data/v62.0/jobs/ingest/"
        headers = {
            "Authorization": f"Bearer {access_token}",
            "Content-Type": "application/json",
            "Accept": "application/json",
            "X-PrettyPrint": "1",
        }

        payload = {
            "object": self.salesforce_object,
            "operation": self.operation,
            "externalIdFieldName": self.model_config["pk"],
            "contentType": "CSV",
            "lineEnding": "CRLF",
        }

        log.info(payload)

        response = requests.post(job_url, headers=headers, json=payload)
        response.raise_for_status()
        log.info("Bulk Job Created")
        log.info(response.json())
        return response.json()["id"]

    def upload_csv(self, access_token, instance_url, job_id, csv_file):
        """Upload CSV to Salesforce Bulk API"""
        upload_url = f"{instance_url}/services/data/v62.0/jobs/ingest/{job_id}/batches"
        headers = {
            "Authorization": f"Bearer {access_token}",
            "Content-Type": "text/csv",
        }

        with open(csv_file, "rb") as f:
            response = requests.put(upload_url, headers=headers, data=f)
        response.raise_for_status()

    def close_bulk_job(self, access_token, instance_url, job_id):
        """Close Salesforce bulk job after CSV upload"""
        job_close_url = f"{instance_url}/services/data/v62.0/jobs/ingest/{job_id}"
        headers = {
            "Authorization": f"Bearer {access_token}",
            "Content-Type": "application/json",
        }

        payload = {"state": "UploadComplete"}
        response = requests.patch(job_close_url, headers=headers, json=payload)
        response.raise_for_status()

    def check_job_status(self, access_token, instance_url, job_id):
        """Check the status of the Salesforce Bulk Job"""
        status_url = f"{instance_url}/services/data/v62.0/jobs/ingest/{job_id}"
        headers = {
            "Authorization": f"Bearer {access_token}",
            "Accept": "application/json",
        }

        response = requests.get(status_url, headers=headers)
        response.raise_for_status()

        log.info(response.json())

        return response.json()["state"], response.json()

    def get_failed_records(self, access_token, instance_url, job_id):
        """Check the failed records of the Salesforce Bulk Job"""
        status_url = (
            f"{instance_url}/services/data/v62.0/jobs/ingest/{job_id}/failedResults"
        )
        headers = {
            "Authorization": f"Bearer {access_token}",
            "Accept": "application/json",
        }

        log.info(status_url)
        response = requests.get(status_url, headers=headers)

        response.raise_for_status()
        csv_content = response.text.splitlines()
        jsonl_data = StringIO()  # Use an in-memory file to avoid creating a temp file

        reader = csv.DictReader(csv_content)
        for row in reader:
            new_row = {
                "sf__Id": row["sf__Id"],
                "sf__Error": row["sf__Error"],
                "sf__Object": self.salesforce_object,
                "run_id": self.run_id,
            }
            data = {}
            for key, value in row.items():
                if key not in ["sf__Id", "sf__Error"]:
                    data[key] = value
            new_row["data"] = data
            log.info(new_row)
            jsonl_data.write(json.dumps(new_row) + "\n")
            new_row = None
            data = None

        # Reset the in-memory file's pointer to the beginning
        jsonl_data.seek(0)

        s3_client = boto3.client("s3")
        bucket_name = Variable.get("s3_bucket", None)
        dt = datetime.today().strftime("%Y-%m-%d")
        s3_key = (
            f"staging/salesforce/{self.salesforce_object}/failures/{dt}/{job_id}.json"
        )
        s3_client.put_object(
            Bucket=bucket_name,
            Key=s3_key,
            Body=jsonl_data.getvalue(),
            ContentType="application/json",
        )

        return s3_key

    def load_failed_records_to_snowflake(self, pattern):
        """Load failed records to Snowflake"""
        queries = FAILURE_LOG_QUERY.format(file_pattern=pattern)
        log.info(queries)
        with snowflake_connection() as con:
            cursor = con.cursor()
            for query in queries.split(";"):
                cursor.execute(query)

    def execute(self, context):

        self.run_id = context["ti"].run_id

        sf_update_at = Variable.get(
            "SALESFORCE_LAST_UPDATE", deserialize_json=True, default_var={}
        )

        last_updated_at = (
            sf_update_at[self.model_name]
            if self.model_name in sf_update_at and sf_update_at[self.model_name]
            else "1900-01-01"
        )

        log.info(last_updated_at)

        # Step 1: Fetch data from Snowflake and updated latest updated_at
        columns, rows, latest_updated_at = self.get_snowflake_data(last_updated_at)

        if not rows:
            log.info("No new data to upload")
            raise AirflowSkipException("No new data to upload")

        sf_update_at[self.model_name] = str(latest_updated_at)

        # Step 2: Create CSV files in chunks of 100 MB
        csv_files = self.create_csv_files(columns, rows)

        # Step 3: Authenticate with Salesforce
        access_token, instance_url = self.authenticate_salesforce()

        # Step 4: Create a Salesforce Bulk Job
        job_id = self.create_bulk_job(access_token, instance_url)

        # Step 5: Upload CSV files to Salesforce
        for csv_file in csv_files:
            self.upload_csv(access_token, instance_url, job_id, csv_file)
            OSUtils.remove_file(csv_file)

        # Step 6: Close the Salesforce job
        self.close_bulk_job(access_token, instance_url, job_id)

        # Step 7: Check job status
        status, status_response = self.check_job_status(
            access_token, instance_url, job_id
        )
        while status not in ["JobComplete", "Failed", "Aborted"]:
            log.info(f"Job status: {status}, waiting for completion...")
            status, status_response = self.check_job_status(
                access_token, instance_url, job_id
            )

        failed_records = status_response["numberRecordsFailed"]
        processed_records = status_response["numberRecordsProcessed"]

        if status == "JobComplete":
            log.info("Salesforce job completed successfully.")
            Variable.set("SALESFORCE_LAST_UPDATE", sf_update_at, serialize_json=True)
            if failed_records != 0:
                log.info("Sending slack notification because some records failed.")
                pattern = self.get_failed_records(access_token, instance_url, job_id)
                self.load_failed_records_to_snowflake(pattern)
                query = DEBUG_QUERY.format(
                    run_id=self.run_id, sf_object=self.salesforce_object
                )
                slack.send_message(
                    message=f"""{failed_records} records failed to be inserted into Salesforce
                    for Object: {self.salesforce_object}
                    Check this for debugging: {query}""",
                    context=context,
                )

        else:
            log.error(
                f"""Salesforce job failed with status: {status}
                and numberRecordsProcessed: {processed_records}
                and numberRecordsFailed: {failed_records}"""
            )
            raise Exception(
                f"""Salesforce job failed with status: {status}
                and numberRecordsProcessed: {processed_records}
                and numberRecordsFailed: {failed_records}"""
            )

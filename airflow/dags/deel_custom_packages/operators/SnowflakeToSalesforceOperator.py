import csv
import json
import logging
import time
import random
import string
from copy import deepcopy
from datetime import datetime
from io import StringIO

import boto3
import requests
from airflow.exceptions import AirflowSkipException, AirflowFailException
from airflow.models import BaseOperator, Variable
from airflow.utils.decorators import apply_defaults
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.aws_utils import Secrets
from deel_custom_packages.utils.os_utils import OSUtils

# from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import snowflake_connection

log = logging.getLogger("airflow.task")

API_TIMEOUT = 60
API_VERSION = "v62.0"
RAW_DB = "raw" if is_prod() else "dev_raw"
SCHEMA = "DBT_OUTBOUND_SALESFORCE"
SF_ROLE = "loader" if is_prod() else "platform_developer"
SF_WF = "loading" if is_prod() else "dev"
SF_USER_ID = "005Vw0000041ItSIAU" if is_prod() else "005V9000006hW9FIAU"

DEFAULT_EXECPTIONS_IGNORE_LIST = [
    "ENTITY_IS_DELETED:entity is deleted:--",
    "INVALID_CROSS_REFERENCE_KEY:invalid cross reference id:--",
]

FAILURE_LOG_QUERY = """
use role {SF_ROLE};
use warehouse {SF_WF};
use schema {RAW_DB}.api;
insert into {RAW_DB}.api.salesforce_failures(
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
select
    '{log_transaction_id}' as Log__r____TransactionId__c,
    concat(' Error: ' ,SF__ERROR, ' Row Record: ' ,DATA) as MESSAGE__C,
    SF__ERROR as ExceptionMessage__c,
    'ERROR' as LoggingLevel__c, '{sf_object_actual}' as OriginLocation__c,
    to_varchar(run_timestamp, 'yyyy-MM-ddTHH:mm:ss.000000Z') as Timestamp__c
from {RAW_DB}.api.salesforce_failures
where run_id = '{run_id}'
and SF__OBJECT = '{sf_object}'
and SF__ERROR not in ({exceptions})
"""

FAILED_RECORDS_QUERY = """
with cte_latest_run_id as (
    select run_id from {RAW_DB}.api.salesforce_failures
    where run_timestamp = (select max(run_timestamp) from
    {RAW_DB}.api.salesforce_failures where SF__OBJECT = '{sf_object}')
)
select distinct data
from {RAW_DB}.api.salesforce_failures
where run_id = (select max(run_id) from cte_latest_run_id)
and SF__OBJECT = '{sf_object}'
and SF__ERROR not in ({exceptions})
"""


SALESFORCE_SANDBOX = "deel" if is_prod() else "deel--uat.sandbox"

SLEEP_TIME = 120 if is_prod() else 10


class SnowflakeToSalesforceOperator(BaseOperator):
    @apply_defaults
    def __init__(
        self,
        model_config: dict,
        model_name: str,
        salesforce_object: str,
        operation: str = "upsert",
        db: str = RAW_DB,
        schema: str = SCHEMA,
        *args,
        **kwargs,
    ):
        super(SnowflakeToSalesforceOperator, self).__init__(*args, **kwargs)
        self.model_config = model_config
        self.model_name = model_name
        self.salesforce_object = salesforce_object
        self.operation = operation
        self.db = db
        self.schema = schema
        self.max_csv_size = 50 * 1024 * 1024  # 50 MB max approximately
        self.field_size_limit = 100000000
        self.AUTH_URL = (
            f"https://{SALESFORCE_SANDBOX}.my.salesforce.com/services/oauth2/token"
        )

    def generate_random_string(self, length=36):
        """
        Generate a random string of specified length.

        Args:
            length (int): The length of the random string. Default is 36.

        Returns:
            str: A random string of the specified length.
        """
        characters = string.ascii_letters + string.digits
        random_string = "".join(random.choice(characters) for _ in range(length))
        return random_string

    def parse_variant_column(self, variant_column, columns):
        """
        Parses a JSON variant column and extracts specified columns into a dictionary.

        Args:
            variant_column (str): The JSON string representing the variant column.
            columns (list): A list of column names to extract from the variant column.

        Returns:
            dict: A dictionary with the specified columns and their corresponding values from the variant column.
        """
        variant_dict = json.loads(variant_column)

        return {col: variant_dict.get(col) for col in columns}

    def replace_empty_with_none(self, data):
        """
        Replace empty strings in the data with None.

        :param data: List of tuples containing data rows.
        :return: List of tuples with empty strings replaced by None.
        """
        return [tuple(None if item == "" else item for item in row) for row in data]

    def get_previous_failed_records(self, columns):
        """
        Retrieves and processes previously failed records from Snowflake.
        """
        exceptions_ignore_list = ", ".join(
            f"'{item}'" for item in DEFAULT_EXECPTIONS_IGNORE_LIST
        )
        snowflake_query = FAILED_RECORDS_QUERY.format(
            sf_object=self.salesforce_object + "_" + self.model_name,
            RAW_DB=RAW_DB,
            exceptions=exceptions_ignore_list,
        )
        log.info(snowflake_query)
        with snowflake_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(snowflake_query)
            rows = cursor.fetchall()

        result = []
        for row in rows:
            processed_row = self.parse_variant_column(row[0], columns)

            result.append(tuple(processed_row.values()))
        return self.replace_empty_with_none(result)

    def get_snowflake_data(self, last_updated_at):
        """Fetch data from Snowflake"""
        table_name = self.model_config["table_name"]
        full_table_name = f"{self.db}.{self.schema}.{table_name}"
        order_by = (
            self.model_config["order_by"] if "order_by" in self.model_config else ""
        )
        query = self.model_config["query"] if "query" in self.model_config else None
        where_clause = (
            "and " + self.model_config["where_clause"]
            if "where_clause" in self.model_config
            else ""
        )

        columns = [
            f"coalesce({x}::varchar, '#N/A')" + " as " + y
            for x, y in self.model_config["column_mappings"].items()
        ]

        snowflake_query = f"""select {','.join(columns)} from {full_table_name}
            where updated_at > '{last_updated_at}' {where_clause} order by updated_at asc {order_by};"""
        if query:
            snowflake_query = query
        last_update_query = f"select max(updated_at::timestamp_ntz) from {full_table_name}"
        log.info(snowflake_query)

        with snowflake_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(snowflake_query)
            rows = cursor.fetchall()
            columns = [col[0].replace("____", ".") for col in cursor.description]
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
        csv.field_size_limit(self.field_size_limit)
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
        secret_name = "deel-data-platform-api"
        if Variable.get("airflow_env", "dev") == "prod":
            conn = Secrets.get_secret(secret_id="API_SALESFORCE_AUTH_CREDENTIALS", secret_name=secret_name)
        elif Variable.get("airflow_env", "dev") == "dev":
            conn = Secrets.get_secret(secret_id="API_DEV_SALESFORCE_AUTH_CREDENTIALS", secret_name=secret_name)
        else:
            raise AirflowFailException("Invalid airflow environment")
        conn = json.loads(conn)
        params = {
            "grant_type": "password",
            "client_id": conn["client_id"],
            "client_secret": conn["client_secret"],
            "username": conn["username"],
            "password": conn["password"],
        }

        headers = {"User-Agent": "Mozilla/5.0"}

        response = requests.post(
            self.AUTH_URL, data=params, headers=headers, timeout=API_TIMEOUT
        )

        response.raise_for_status()
        return response.json()["access_token"], response.json()["instance_url"]

    def create_bulk_job(
        self, access_token, instance_url, bulk_operation="upsert", object_name=None
    ):
        """Create a Salesforce Bulk Job"""
        job_url = f"{instance_url}/services/data/{API_VERSION}/jobs/ingest/"
        headers = {
            "Authorization": f"Bearer {access_token}",
            "Content-Type": "application/json",
            "Accept": "application/json",
            "X-PrettyPrint": "1",
        }

        payload = {
            "object": object_name if object_name else self.salesforce_object,
            "operation": bulk_operation,
            "externalIdFieldName": self.model_config["pk"],
            "contentType": "CSV",
            "lineEnding": "CRLF",
        }

        response = requests.post(
            job_url, headers=headers, json=payload, timeout=API_TIMEOUT
        )
        response.raise_for_status()
        log.info("Bulk Job Created")
        log.info(response.json())
        return response.json()["id"]

    def upload_csv(self, access_token, instance_url, job_id, csv_file):
        """Upload CSV to Salesforce Bulk API"""
        upload_url = (
            f"{instance_url}/services/data/{API_VERSION}/jobs/ingest/{job_id}/batches"
        )
        headers = {
            "Authorization": f"Bearer {access_token}",
            "Content-Type": "text/csv",
        }

        with open(csv_file, "rb") as f:
            response = requests.put(
                upload_url, headers=headers, data=f, timeout=API_TIMEOUT
            )
        response.raise_for_status()

    def close_bulk_job(self, access_token, instance_url, job_id):
        """Close Salesforce bulk job after CSV upload"""
        job_close_url = (
            f"{instance_url}/services/data/{API_VERSION}/jobs/ingest/{job_id}"
        )
        headers = {
            "Authorization": f"Bearer {access_token}",
            "Content-Type": "application/json",
        }

        payload = {"state": "UploadComplete"}
        response = requests.patch(job_close_url, headers=headers, json=payload)
        response.raise_for_status()

    def check_job_status(self, access_token, instance_url, job_id):
        """Check the status of the Salesforce Bulk Job"""
        status_url = f"{instance_url}/services/data/{API_VERSION}/jobs/ingest/{job_id}"
        headers = {
            "Authorization": f"Bearer {access_token}",
            "Accept": "application/json",
        }

        response = requests.get(status_url, headers=headers, timeout=API_TIMEOUT)
        response.raise_for_status()

        log.info(response.json())

        return response.json()["state"], response.json()

    def get_failed_records(self, access_token, instance_url, job_id):
        """Check the failed records of the Salesforce Bulk Job"""
        status_url = f"{instance_url}/services/data/{API_VERSION}/jobs/ingest/{job_id}/failedResults"
        headers = {
            "Authorization": f"Bearer {access_token}",
            "Accept": "application/json",
        }

        response = requests.get(status_url, headers=headers, timeout=API_TIMEOUT)

        response.raise_for_status()
        csv_content = response.text.splitlines()
        jsonl_data = StringIO()

        reader = csv.DictReader(csv_content)
        for row in reader:
            new_row = {
                "sf__Id": row["sf__Id"],
                "sf__Error": row["sf__Error"],
                "sf__Object": self.salesforce_object + "_" + self.model_name,
                "run_id": self.run_id,
            }
            data = {}
            for key, value in row.items():
                if key not in ["sf__Id", "sf__Error"]:
                    data[key] = deepcopy(value)
            new_row["data"] = deepcopy(data)
            jsonl_data.write(json.dumps(deepcopy(new_row)) + "\n")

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
        queries = FAILURE_LOG_QUERY.format(
            file_pattern=pattern, RAW_DB=RAW_DB, SF_ROLE=SF_ROLE, SF_WF=SF_WF
        )
        log.info(queries)
        with snowflake_connection() as con:
            cursor = con.cursor()
            for query in queries.split(";"):
                cursor.execute(query)

    def get_existing_records(self, access_token, instance_url):
        """Get existing records from Salesforce"""
        query_url = f"{instance_url}/services/data/{API_VERSION}/query/?q=SELECT id FROM {self.salesforce_object}"
        headers = {
            "Authorization": f"Bearer {access_token}",
            "Accept": "application/json",
        }
        final_response = []
        while True:
            response = requests.get(query_url, headers=headers, timeout=API_TIMEOUT)
            response.raise_for_status()
            final_response += response.json()["records"]
            if response.json()["done"]:
                break
            query_url = f"{instance_url}" + response.json()["nextRecordsUrl"]

        return final_response

    def delete_existing_records(self, context):
        """Delete existing records from Salesforce"""
        access_token, instance_url = self.authenticate_salesforce()
        existing_records = self.get_existing_records(access_token, instance_url)
        log.info(f"Existing records count: {len(existing_records)}")

        ids = [[record["Id"]] for record in existing_records]
        if len(existing_records) > 0:
            log.info("Deleting existing records")
            self.upload_bulk_data(["Id"], ids, context, "delete")

    def get_failed_records_logs(self, query):
        """Get failed records logs of Salesforce from db"""
        with snowflake_connection() as con:
            cursor = con.cursor()
            cursor.execute(query)
            rows = cursor.fetchall()
            columns = [col[0].replace("____", ".") for col in cursor.description]

        result = []
        for row in rows:
            result.append(row)

        return columns, result

    def upload_error_logs_to_salesforce(
        self, access_token, instance_url, error_logs, log_entry_object="LogEntry__c"
    ):
        """
        Upload error logs to Salesforce LogEntry__c object.

        Args:
            access_token (str): Salesforce access token.
            instance_url (str): Salesforce instance URL.
            error_logs (list of dict): List of error log dictionaries to be sent to Salesforce.
        """
        for error_log in error_logs:
            job_id = self.create_bulk_job(
                access_token, instance_url, "insert", log_entry_object
            )

            self.upload_csv(access_token, instance_url, job_id, error_log)

            self.close_bulk_job(access_token, instance_url, job_id)
            status, status_response = self.check_job_status(
                access_token, instance_url, job_id
            )
            log.info(status_response)
            log.info(status)
            while status not in ["JobComplete", "Failed", "Aborted"]:
                time.sleep(SLEEP_TIME)
                access_token, instance_url = self.authenticate_salesforce()
                log.info("Job status: %s, waiting for completion...", status)
                status, status_response = self.check_job_status(
                    access_token, instance_url, job_id
                )
                log.info(status_response)
                log.info(status)
        return job_id

    def upload_bulk_data(self, columns, rows, context, bulk_operation="upsert"):
        # Create CSV files in chunks of 100 MB
        csv_files = self.create_csv_files(columns, rows)

        job_ids = []

        for csv_file in csv_files:
            access_token, instance_url = self.authenticate_salesforce()

            job_id = self.create_bulk_job(access_token, instance_url, bulk_operation)

            access_token, instance_url = self.authenticate_salesforce()

            self.upload_csv(access_token, instance_url, job_id, csv_file)
            OSUtils.remove_file(csv_file)

            self.close_bulk_job(access_token, instance_url, job_id)
            job_ids.append(job_id)

        for job_id in job_ids:
            access_token, instance_url = self.authenticate_salesforce()
            status, status_response = self.check_job_status(
                access_token, instance_url, job_id
            )
            while status not in ["JobComplete", "Failed", "Aborted"]:
                time.sleep(SLEEP_TIME)
                log.info("Job status: %s, waiting for completion...", status)
                access_token, instance_url = self.authenticate_salesforce()
                status, status_response = self.check_job_status(
                    access_token, instance_url, job_id
                )

            failed_records = status_response["numberRecordsFailed"]
            processed_records = status_response["numberRecordsProcessed"]

            if status == "JobComplete":
                log.info("Salesforce job completed successfully.")

                if failed_records != 0:
                    self.log_and_notify_failed_records(job_id, failed_records)

            else:
                error_message = f"""Salesforce job failed with status: {status}
                    and numberRecordsProcessed: {processed_records}
                    and numberRecordsFailed: {failed_records}"""
                log.error(error_message)
                raise AirflowFailException(error_message)

    def log_and_notify_failed_records(self, job_id, failed_records):
        log.info("Sending slack notification because some records failed.")
        access_token, instance_url = self.authenticate_salesforce()
        pattern = self.get_failed_records(access_token, instance_url, job_id)
        self.load_failed_records_to_snowflake(pattern)
        transaction_id = self.generate_random_string()
        query = DEBUG_QUERY.format(
            run_id=self.run_id,
            sf_object=self.salesforce_object + "_" + self.model_name,
            sf_object_actual=self.model_name,
            log_transaction_id=transaction_id,
            RAW_DB=RAW_DB,
            user_id=SF_USER_ID,
            exceptions=", ".join(
                [f"'{item}'" for item in DEFAULT_EXECPTIONS_IGNORE_LIST]
            ),
        )
        log.info(query)
        slack_message = (
            f"*{failed_records} records failed* to be inserted into Salesforce\n"
            f"*Object:* {self.salesforce_object}\n"
            f"*Debug Query:* ```{query}"
        )
        log.info(slack_message)
        # slack.send_message(
        #     message=slack_message,
        #     context=context,
        # )
        # this is to create a main log__c entry
        csv_files = self.create_csv_files(
            ["TransactionId__c", "LoggedBy__c"],
            [[transaction_id, SF_USER_ID]],
        )
        access_token, instance_url = self.authenticate_salesforce()
        job_id = self.upload_error_logs_to_salesforce(
            access_token, instance_url, csv_files, "Log__c"
        )
        # this is to create a subsequent child log entries
        columns, rows = self.get_failed_records_logs(query)
        csv_files = self.create_csv_files(columns, rows)
        access_token, instance_url = self.authenticate_salesforce()
        job_id = self.upload_error_logs_to_salesforce(
            access_token, instance_url, csv_files
        )

    def execute(self, context):

        full_refresh = context["params"]["full_refresh"]
        self.run_id = context["ti"].run_id

        if self.operation == "delete_insert":
            log.info("This is a delete-insert operation")
            self.delete_existing_records(context)

        last_updated_at = (
            Variable.get(
                f"SALESFORCE_{self.salesforce_object}_{self.model_name}_LAST_UPDATE",
                default_var="1900-01-01",
            )
            if not full_refresh
            else "1900-01-01"
        )

        is_full_resync = (
            True
            if last_updated_at == "1900-01-01"
            or full_refresh
            or self.operation == "delete_insert"
            else False
        )
        skip_old_failed = (
            self.model_config["skip_old_failed"]
            if "skip_old_failed" in self.model_config
            else False
        )
        # Fetch data from Snowflake and updated latest updated_at
        columns, rows, latest_updated_at = self.get_snowflake_data(last_updated_at)
        if not is_full_resync and not skip_old_failed:
            rows_failed = self.get_previous_failed_records(columns)
            log.info(f"Previous Failed Records count: {len(rows_failed)}")
            rows = list(set(rows_failed + rows))

        if not rows:
            log.info("No new data to upload")
            raise AirflowSkipException("No new data to upload")

        injest_action = (
            "insert" if self.operation == "delete_insert" else self.operation
        )

        self.upload_bulk_data(columns, rows, context, injest_action)

        Variable.set(
            f"SALESFORCE_{self.salesforce_object}_{self.model_name}_LAST_UPDATE",
            latest_updated_at,
        )

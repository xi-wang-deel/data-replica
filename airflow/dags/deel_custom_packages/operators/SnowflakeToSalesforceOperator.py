import csv
import logging
import json
import requests
from airflow.models import BaseOperator
from airflow.utils.decorators import apply_defaults
from deel_custom_packages.utils.snowflake_utils import snowflake_connection
from deel_custom_packages.utils.aws_utils import aws_secret

log = logging.getLogger("airflow.task")


class SnowflakeToSalesforceOperator(BaseOperator):
    @apply_defaults
    def __init__(
        self,
        model_config: str,
        model_name: str,
        # salesforce_object: str,
        operation: str = "insert",
        *args,
        **kwargs,
    ):
        super(SnowflakeToSalesforceOperator, self).__init__(*args, **kwargs)
        self.model_config = model_config
        self.model_name = model_name
        # self.salesforce_object = salesforce_object
        self.operation = operation
        self.max_csv_size = 100 * 1024 * 1024  # 100 MB
        self.AUTH_URL = (
            "https://deel--uat.sandbox.my.salesforce.com/services/oauth2/token"
        )

    def get_snowflake_data(self):
        """Fetch data from Snowflake"""
        snowflake_query = "select * from {}".format(self.model_config["table_name"])

        with snowflake_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(snowflake_query)
            rows = cursor.fetchall()
        return rows

    def create_csv_files(self, rows):
        """Create CSV files in chunks of max 100 MB each"""
        csv_files = []
        file_index = 0
        size_accumulator = 0
        current_file = open(
            f"temp_file_{self.model_name}_{file_index}.csv", "w", newline=""
        )
        writer = csv.writer(current_file)

        for row in rows:
            writer.writerow(row)
            size_accumulator += sum(len(str(cell)) for cell in row)

            if size_accumulator >= self.max_csv_size:
                current_file.close()
                csv_files.append(f"temp_file_{file_index}.csv")
                file_index += 1
                current_file = open(f"temp_file_{file_index}.csv", "w", newline="")
                writer = csv.writer(current_file)
                size_accumulator = 0

        current_file.close()
        csv_files.append(f"temp_file_{file_index}.csv")
        return csv_files

    def authenticate_salesforce(self):
        """Authenticate to Salesforce and get an access token"""
        conn = aws_secret("SALESFORCE_AUTH_CREDENTIALS")
        log.info(conn)
        conn = json.loads(conn)
        log.info(conn)
        params = {
            "grant_type": "password",
            "client_id": conn["client_id"],
            "client_secret": conn["client_secret"],
            "username": conn["username"],
            "password": conn["password"],
        }

        headers = {"User-Agent": "Mozilla/5.0"}

        log.info(params)

        response = requests.post(self.AUTH_URL, data=params, headers=headers)

        response.raise_for_status()
        log.info(response.json())
        return response.json()["access_token"], response.json()["instance_url"]

    def create_bulk_job(self, access_token, instance_url):
        """Create a Salesforce Bulk Job"""
        job_url = f"{instance_url}/services/data/v52.0/jobs/ingest"
        headers = {
            "Authorization": f"Bearer {access_token}",
            "Content-Type": "application/json",
            "Accept": "application/json",
        }

        payload = {
            "object": self.salesforce_object,
            "operation": self.operation,
            "contentType": "CSV",
        }

        response = requests.post(job_url, headers=headers, json=payload)
        response.raise_for_status()
        return response.json()["id"]

    def upload_csv(self, access_token, instance_url, job_id, csv_file):
        """Upload CSV to Salesforce Bulk API"""
        upload_url = f"{instance_url}/services/data/v52.0/jobs/ingest/{job_id}/batches"
        headers = {
            "Authorization": f"Bearer {access_token}",
            "Content-Type": "text/csv",
        }

        with open(csv_file, "rb") as f:
            response = requests.put(upload_url, headers=headers, data=f)
        response.raise_for_status()

    def close_bulk_job(self, access_token, instance_url, job_id):
        """Close Salesforce bulk job after CSV upload"""
        job_close_url = f"{instance_url}/services/data/v52.0/jobs/ingest/{job_id}"
        headers = {
            "Authorization": f"Bearer {access_token}",
            "Content-Type": "application/json",
        }

        payload = {"state": "UploadComplete"}
        response = requests.patch(job_close_url, headers=headers, json=payload)
        response.raise_for_status()

    def check_job_status(self, access_token, instance_url, job_id):
        """Check the status of the Salesforce Bulk Job"""
        status_url = f"{instance_url}/services/data/v52.0/jobs/ingest/{job_id}"
        headers = {
            "Authorization": f"Bearer {access_token}",
            "Accept": "application/json",
        }

        response = requests.get(status_url, headers=headers)
        response.raise_for_status()
        return response.json()["state"]

    def execute(self, context):
        # Step 1: Fetch data from Snowflake
        rows = self.get_snowflake_data()

        # Step 2: Create CSV files in chunks of 100 MB
        csv_files = self.create_csv_files(rows)

        log.info(csv_files)
        # return csv_files

        # Step 3: Authenticate with Salesforce
        access_token, instance_url = self.authenticate_salesforce()

        # log.info(access_token)

        # # Step 4: Create a Salesforce Bulk Job
        # job_id = self.create_bulk_job(access_token, instance_url)

        # # Step 5: Upload CSV files to Salesforce
        # for csv_file in csv_files:
        #     self.upload_csv(access_token, instance_url, job_id, csv_file)

        # # Step 6: Close the Salesforce job
        # self.close_bulk_job(access_token, instance_url, job_id)

        # # Step 7: Check job status
        # status = self.check_job_status(access_token, instance_url, job_id)
        # while status not in ["JobComplete", "Failed", "Aborted"]:
        #     self.log.info(f"Job status: {status}, waiting for completion...")
        #     status = self.check_job_status(access_token, instance_url, job_id)

        # if status == "JobComplete":
        #     self.log.info("Salesforce job completed successfully.")
        # else:
        #     self.log.error(f"Salesforce job failed with status: {status}")
        #     raise Exception(f"Salesforce job failed with status: {status}")

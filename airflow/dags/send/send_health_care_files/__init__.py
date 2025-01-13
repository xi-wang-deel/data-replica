import logging
import os
import csv
import ftplib
import io
import paramiko
from typing import Any, Dict, List
from datetime import datetime, timedelta, timezone

from airflow import DAG, AirflowException
from airflow.models import Variable
from airflow.exceptions import AirflowSkipException
from airflow.operators.python import BranchPythonOperator, PythonOperator
from airflow.utils.email import send_email
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG, dbt_post_execution_callback
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.aws_utils import S3Interface, Secrets
from deel_custom_packages.utils.snowflake_utils import snowflake_connection
from deel_custom_packages.operators.dbt import DbtCoreOperator

# Note: Frequency can be 'daily', 'weekly' (on monday), one integer,
# or a list of not more than 2 integers (last day of the month == -1)
# Any config changes make sure to update the airflow variable health_care_provider_config_final and
# copy this to the active config health_care_provider_config once changes are merged

default_args = {
    "owner": get_owner("data_platform"),
    "start_date": datetime(2022, 6, 1),
    "on_failure_callback": slack.send_dag_failure_alert,
}

with DAG(
    dag_id=get_current_folder_name(),  # send_health_care_files
    schedule_interval="30 3 * * *",
    tags=["files_out"],
    default_args=default_args,
    description="Create and send files to health care providers",
    catchup=False,
) as dag:

    PROVIDERS: List[dict] = Variable.get(
        "health_care_provider_config", deserialize_json=True
    )

    def date_lookup() -> int:
        """Returns today's day. If it is the last day of the month it will return -1"""
        today = datetime.utcnow()
        tomorrow = today + timedelta(days=1)
        monday = (today - timedelta(days=today.weekday())).day
        # Convert timestamp to day of month
        today_is_monday = today.day == monday
        today_day = today.day if tomorrow.day != 1 else -1
        return [
            provider.get("name").replace(" ", "_")
            for provider in PROVIDERS
            if provider.get("frequency") == "daily"
            or (provider.get("frequency") == "weekly" and today_is_monday)
            or (
                type(provider.get("frequency")) == list
                and today_day in provider.get("frequency")
            )
        ]

    def get_last_sent_date(frequency: Any) -> str:
        today = datetime.utcnow()
        if isinstance(frequency, int) or (
            isinstance(frequency, list) and len(frequency) == 1
        ):
            return f"'{today}'::date - interval '1 month'"

        qry = ""
        if isinstance(frequency, list):
            tomorrow = today + timedelta(days=1)
            today_day = today.day if tomorrow.day != 1 else -1
            last_sent = [d for d in frequency if d != today_day][0]

            if today_day == -1 or (today_day > last_sent and last_sent != -1):
                # Last sent was in the current month
                qry = f"date_from_parts({today.year}, {today.month}, {last_sent})"
            elif last_sent == -1:
                # Last sent was the last day of the prev month
                qry = "last_day(current_date - interval '1 month')"
            else:
                # Last sent was in the prev month and not on the last day
                year = today.year if today.month != 1 else today.year - 1
                month = today.month - 1 if today.month != 1 else 12
                qry = f"date_from_parts({year}, {month}, {last_sent})"
        if qry == "":
            raise AirflowException(f"Got an invalid frequency: {frequency}")
        return qry

    def create_file(provider: Dict[str, Any], csv_file_name: str, content: str) -> str:
        provider_name: str = provider.get("name")
        dir_path = os.path.dirname(os.path.realpath(__file__))
        sql_file_path = os.path.join(
            dir_path, "sql", provider_name.lower().replace(" ", "_") + ".sql"
        )

        if content == "full":
            # Assign variable but not used as {interval_filter} not in sql file
            delta_filter = ""
        if content == "delta":
            sql_file_path = sql_file_path.replace(
                ".sql", "_changelog.sql"
            )  # read sql file
            if provider.get("frequency") == "daily":
                delta_filter = (
                    "dbt_valid_from >= current_timestamp() - interval '1 day'"
                )
            elif provider.get("frequency") == "weekly":
                delta_filter = (
                    "dbt_valid_from >= current_timestamp() - interval '7 day'"
                )
            else:
                delta_filter = "dbt_valid_from::date > {}".format(
                    get_last_sent_date(provider.get("frequency"))
                )

        db = os.getenv("SNOWFLAKE_ANALYTICS_DB")
        with snowflake_connection(database=db) as con, open(sql_file_path, "r") as f:
            cur, sql = con.cursor(), f.read()
            sql = sql.format(interval_filter=delta_filter)
            cur.execute(f"use database {db};")

            logging.info(sql)
            cur.execute(sql)
            if provider.get("manual_cols"):
                manual_cols_dict = dict(
                    zip(
                        [x.lower() for x in provider.get("manual_cols")],
                        provider.get("manual_cols"),
                    )
                )  # create dict mapping
                header = [
                    manual_cols_dict.get(str(col[0]).lower(), str(col[0]).lower())
                    for col in cur.description
                ]
            else:
                header = [str(col[0]).lower() for col in cur.description]
            rows = [
                [None if str(val) == "None" else str(val) for val in row]
                for row in cur.fetchall()
            ]

        # Done in file_paths.append below
        # if content == 'delta':
        #     csv_file_name = csv_file_name.replace('.csv', '_changelog.csv')

        if not provider.get("send_empty") and len(rows) == 0:
            logging.warning(
                f"There are no records for the {content} file {csv_file_name}. Skipping"
            )
            return

        file_path = os.path.join("/tmp/", csv_file_name)
        with open(file_path, "w") as f:
            writer = csv.writer(f, quoting=csv.QUOTE_MINIMAL)
            writer.writerow(header)
            writer.writerows(rows)

        return file_path

    def send_files(**provider) -> None:
        provider_name = provider["name"]
        provider_manual_filename = provider.get("manual_filename")
        provider_method = provider.get("method").upper()
        send_changelog = provider.get("send_changelog", False)

        date_utc = datetime.now(tz=timezone.utc).strftime("%Y%m%d")
        # prefix for the file to be stored on S3
        filename_prefix = provider_name.replace(" ", "_").lower() + "_deel_members_"
        date_suffix = (
            "_" + date_utc + ".csv"
            if provider.get("filename_date")
            else ".csv"
        )

        if provider_manual_filename:
            filename_to_load = provider_manual_filename + date_suffix
            # This is the filename that will be stored on S3, we always want a date.
            filename = (
                provider_manual_filename + date_utc + ".csv"
            )
        else:
            filename_to_load = "deel_members" + date_suffix
            filename = filename_prefix + date_utc + ".csv"
        file_paths = [create_file(provider, filename, "full")]

        if send_changelog:
            filename_changelog_to_load = (
                provider.get("manual_filename") + "_changelog" + date_suffix
                if provider.get("manual_filename")
                else "deel_members_changelog" + date_suffix
            )
            filename_changelog = (
                provider_manual_filename
                + "_changelog_"
                + date_utc
                + ".csv"
                if provider.get("manual_filename")
                else filename_prefix
                + "changelog_"
                + date_utc
                + ".csv"
            )
            file_paths.append(create_file(provider, filename_changelog, "delta"))

        file_paths = [f for f in file_paths if f is not None]
        if not file_paths:
            raise AirflowSkipException("There are no files to send")

        if provider_method in ("FTP", "SFTP", "SSH", "GOANYWHERE"):
            path = provider.get("filepath")
            if provider_method == "GOANYWHERE":
                provider_secret = provider_method
            else:
                provider_secret = provider_name
            host = Secrets.get_secret(f"{provider_secret}_HOST".upper())
            username = Secrets.get_secret(f"{provider_secret}_USERNAME".upper())
            password = Secrets.get_secret(f"{provider_secret}_PASSWORD".upper())
            logging.info(
                f"{provider_method} file: {file_paths[0]}, {filename_to_load} to {host}"
            )
            if send_changelog:
                logging.info(
                    f"{provider_method} file: {file_paths[1]}, {filename_changelog_to_load} to {host}"
                )
            if provider.get("method") in ("SFTP", "GOANYWHERE"):
                sftp_file(
                    file_paths[0], filename_to_load, host, username, password, path
                )

                if send_changelog:
                    sftp_file(
                        file_paths[1],
                        filename_changelog_to_load,
                        host,
                        username,
                        password,
                        path,
                    )

            elif provider.get("method") == "FTP":
                ftp_file(
                    file_paths[0], filename_to_load, host, username, password, path
                )
                if send_changelog:
                    ftp_file(
                        file_paths[1],
                        filename_changelog_to_load,
                        host,
                        username,
                        password,
                        path,
                    )
            else:  # SSH
                ssh_file(
                    file_paths[0],
                    filename_to_load,
                    host,
                    username,
                    password.replace("\\n", "\n"),
                    path,
                )
                if send_changelog:
                    ssh_file(
                        file_paths[1],
                        filename_changelog_to_load,
                        host,
                        username,
                        password.replace("\\n", "\n"),
                        path,
                    )

        elif provider.get("method") == "email":
            logging.info("Emailing files: {}".format(" - ".join(file_paths)))
            send_email(
                to=provider.get("to"),
                subject="Deel - {} | Member files".format(provider.get("name")),
                html_content="",
                files=file_paths,
            )

        s3 = S3Interface()
        [s3.archive(path, "ftp_files") for path in file_paths]
        return

    def ftp_file(
        target_file: str,
        filename: str,
        host: str,
        username: str,
        password: str,
        path: str = "/incoming",
    ) -> None:
        """Upload to folder in FTP."""
        with ftplib.FTP_TLS(host, username, password) as session, open(
            target_file, "rb"
        ) as file:
            session.storlines(f"STOR {path}/{filename}", file)
        return

    def sftp_file(
        target_file: str,
        filename: str,
        host: str,
        username: str,
        password: str,
        path: str = "/incoming",
    ) -> None:
        """Upload to folder in SFTP."""
        transport = paramiko.Transport((host, 22))
        transport.connect(None, username, password)
        try:
            with paramiko.SFTPClient.from_transport(transport) as sftp:
                sftp.put(target_file, f"{path}/{filename}")
        finally:
            transport.close()
        return

    def ssh_file(
        target_file: str,
        filename: str,
        host: str,
        username: str,
        key: str,
        path: str = "/incoming",
    ) -> None:
        """SSH to folder in SFTP."""
        private_key_file = io.StringIO()
        private_key_file.write(key)
        private_key_file.seek(0)
        key = paramiko.RSAKey.from_private_key(private_key_file)
        ssh = paramiko.SSHClient()

        ssh.set_missing_host_key_policy(
            paramiko.AutoAddPolicy()
        )  # don't validate hostkey
        ssh.connect(host, username=username, pkey=key)
        try:
            with ssh.open_sftp() as sftp:
                sftp.put(target_file, f"{path}/{filename}")
        finally:
            ssh.close()
        return

    dbt_build = DbtCoreOperator(
        dag=dag,
        task_id="dbt_build",
        dbt_command=f"dbt --use-experimental-parser build -s tag:health_care {DBT_CONFIG}",
        on_failure_callback=dbt_post_execution_callback,
        on_success_callback=dbt_post_execution_callback
    )

    master = BranchPythonOperator(task_id="date_lookup", python_callable=date_lookup)

    dbt_build >> master
    for provider in PROVIDERS:
        master >> PythonOperator(
            task_id=provider.get("name").replace(" ", "_"),
            python_callable=send_files,
            op_kwargs=provider,
        )

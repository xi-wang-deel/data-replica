import os
import json
import datetime
import gzip as gz
import shutil
import logging

from io import StringIO, BytesIO

from airflow.models import Variable
from airflow.providers.amazon.aws.hooks.s3 import S3Hook
from airflow.providers.amazon.aws.hooks.base_aws import AwsBaseHook

from deel_custom_packages.utils.os_utils import OSUtils

from dotenv import load_dotenv

load_dotenv()

log = logging.getLogger("airflow.task")


def aws_secret(secret_id: str) -> str:
    """Please use `Secrets.get_secret()` method from this file instead"""

    log.warning("The method aws_secret was deprecated, please use `Secrets.get_secret()` method from this file instead")

    if Variable.get("airflow_env", "local") == "local":
        return os.getenv(secret_id)

    secret_name = "data/prod/doppler"
    hook = None
    client = None
    if Variable.get("is_old_airflow", "false") != "true":
        hook = AwsBaseHook(client_type="secretsmanager", region_name="eu-west-1")
        client = hook.get_client_type()
    else:
        hook = AwsBaseHook(client_type="secretsmanager")
        client = hook.get_client_type("secretsmanager", region_name="eu-west-1")
    secret_response = client.get_secret_value(SecretId=secret_name)

    if "SecretString" not in secret_response:
        raise Exception(f"Oops.. SecretString not found!\nResponse: {secret_response}")

    secrets = json.loads(secret_response["SecretString"])
    return secrets[secret_id]


class Secrets:
    """
    Operations on AWS secrets
    """
    original_secret_name = "data/prod/doppler"
    current_secrets = [
        "data/prod/doppler",
        "deel-data-platform-api",
        "deel-data-platform-sftp",
        "deel-data-platform-snowflake",
    ]

    @classmethod
    def _get_old_secret_name(cls) -> str:
        """
        get the secrets name
        """
        return cls.original_secret_name

    @classmethod
    def _get_current_secrets(cls) -> list:
        """
        get the secrets name
        """
        return cls.current_secrets

    @classmethod
    def set_secret_name(cls, secret_name: str):
        """
        set the secrets name to work with
        """
        cls.secret_name = secret_name

    @staticmethod
    def _create_client():
        """
        creates am AWS secret manager client
        """
        hook = None
        client = None
        if Variable.get("is_old_airflow", "false") != "true":
            hook = AwsBaseHook(client_type="secretsmanager", region_name="eu-west-1")
            client = hook.get_client_type()
        else:
            hook = AwsBaseHook(client_type="secretsmanager")
            client = hook.get_client_type("secretsmanager", region_name="eu-west-1")

        return client

    @staticmethod
    def __get_all_secrets(secret_name: str = None) -> dict:
        """
        Gets all secrets stored in AWS Secrets Manager.
        It checks for the prefixes SF_, SFTP_, API_ to dermine the secret name to fetch from.
        If it does not find the prefix, it uses the default secret name
        """
        client = Secrets._create_client()
        secret_name = secret_name or Secrets._get_old_secret_name()
        secret_response = client.get_secret_value(SecretId=secret_name)

        if "SecretString" not in secret_response:
            raise Exception(
                f"Oops.. SecretString not found!\nResponse: {secret_response}"
            )

        return json.loads(secret_response["SecretString"])

    @staticmethod
    def get_secret(secret_id: str, secret_name: str = None) -> str:
        """
        Gets the secret value using the secret ID/key.
        If secret name is provided, it will fetch the secret from the provided secret name.
        If secret name is not provided, it will scan all the secrets and return the secret value.
        """
        if Variable.get("airflow_env", "local") == "local":
            return os.getenv(secret_id)

        if secret_name:
            log.info(f"The secret_name parameter is provided, fetching for secret {secret_id} in {secret_name}")
            secret = Secrets.__get_all_secrets(secret_name=secret_name)
            return secret[secret_id]

        secret = None
        for secret_name in Secrets._get_current_secrets():
            try:
                log.info(f"The secret_name parameter is not provided, looking for secret {secret_id} in {secret_name}")
                secrets = Secrets.__get_all_secrets(secret_name=secret_name)
                secret = secrets[secret_id]

                return secret

            except KeyError:
                log.info(f"Secret {secret_id} not found in {secret_name}")
                continue

        raise Exception(f"Secret {secret_id} not found in any of the secrets repos")

    @staticmethod
    def create_or_update_secret(secret_id: str, new_value):
        """
        creates a new secret with the secret_id as they key and new_value. If key already exists overwrites with the
        new value. Returns the new value for the secret.
        """
        client = Secrets._create_client()
        secrets = Secrets.__get_all_secrets()
        secrets[secret_id] = json.dumps(new_value)
        client.update_secret(
            SecretId=Secrets._get_old_secret_name(), SecretString=json.dumps(secrets)
        )
        return Secrets.get_secret(secret_id=secret_id)


class S3Interface(S3Hook):
    def __init__(self, bucket_name: str = Variable.get("s3_bucket", None)):
        super().__init__(aws_conn_id="s3_conn")
        self.bucket_name = bucket_name

    def read(self, folder_name, file_name) -> str:
        """
        Get a file from s3
        """
        key_folder = Variable.get(folder_name, folder_name)

        return self.read_key(
            key=key_folder + "/" + file_name, bucket_name=self.bucket_name
        )

    def get_keys_list(self, prefix, max_items=None):
        """
        Get list of files under a prefix in s3
        """
        return self.list_keys(
            bucket_name=self.bucket_name, prefix=prefix, max_items=max_items
        )

    def remove_files(self, keys):
        """
        Remove file (string) or list of files(list of strings)
        provided in keys parameter from s3
        """
        self.delete_objects(bucket=self.bucket_name, keys=keys)

    def write(
        self,
        file_path,
        key_folder=None,
        replace=True,
        s3_file_name=None,
        extra_args=None,
        encrypt=False,
        gzip=False,
        acl_policy=None,
    ) -> None:
        """
        Write file into a s3 folder
        TODO: Remove key_folder so that only filename is used
        """
        if not s3_file_name:
            s3_file_name = os.path.basename(file_path)

        key = key_folder + "/" + s3_file_name if key_folder else s3_file_name
        filename = str(file_path)
        log.info(f'Writing file "{s3_file_name}" to S3:{self.bucket_name}/{key}')

        if not replace and self.check_for_key(key, self.bucket_name):
            raise ValueError("The key {key} already exists.".format(key=key))

        extra_args = extra_args if extra_args else {}
        if encrypt:
            extra_args["ServerSideEncryption"] = "AES256"
        if gzip:
            filename_gz = ""
            with open(filename, "rb") as f_in:
                filename_gz = f_in.name + ".gz"
                with gz.open(filename_gz, "wb") as f_out:
                    shutil.copyfileobj(f_in, f_out)
                    filename = filename_gz
        if acl_policy:
            extra_args["ACL"] = acl_policy

        client = self.get_conn()
        client.upload_file(filename, self.bucket_name, key, ExtraArgs=extra_args)
        return

    def write_from_buffer(
        self,
        content: StringIO,
        key_folder: str,
        file_name: str,
        replace: bool = True,
        extra_args: dict = None,
        encrypt: bool = False,
        compress: bool = True,
        acl_policy: str = None
    ) -> bool:
        """
        This function writes data to Amazon S3 from an in-memory string buffer, with no need
        to create temporary files before sending data to S3. Be careful when using this function
        for large content.

        Args:
            content (StringIO): A StringBuffer used to write data to Snowflake
        """

        extra_args = extra_args if extra_args else {}

        full_file_path = f"{key_folder}/{file_name}"

        if not replace and self.check_for_key(full_file_path, self.bucket_name):
            raise ValueError(f"The file s3://{self.bucket_name}/{full_file_path} already exists.")

        if compress:
            content_bytes = content.getvalue().encode("utf-8")
            compressed_buffer = BytesIO()

            with gz.GzipFile(fileobj=compressed_buffer, mode="wb") as gz_file:
                gz_file.write(content_bytes)

            compressed_buffer.seek(0)

            content = compressed_buffer
            full_file_path = f"{full_file_path}.gz"

        if encrypt:
            extra_args["ServerSideEncryption"] = "AES256"

        if acl_policy:
            extra_args["ACL"] = acl_policy

        log.info(f"Writing data to s3://{self.bucket_name}/{full_file_path}.")

        s3_client = self.get_conn()

        s3_client.put_object(
            Bucket=self.bucket_name,
            Key=full_file_path,
            Body=content.getvalue(),
            **extra_args
        )

    def stage(self, file_path, replace=True):
        """
        Write file into the s3 stging folder
        """
        return self.write(file_path, "staging", replace)

    def archive(self, file_path, s3_folder, file_type="csv", replace=True):
        """
        Write file into the s3 archive folder
        """
        folder_date = datetime.datetime.utcnow().strftime("%Y%m%d")
        file_date = datetime.datetime.utcnow().strftime("%Y-%m-%d_%H-%M-%S")
        archive_file_name = os.path.basename(file_path).replace(
            f".{file_type}", f"_{file_date}.{file_type}"
        )

        return self.write(
            file_path, f"archives/{s3_folder}/{folder_date}", replace, archive_file_name
        )


def prep_copy_file(
    s3: S3Interface,
    files: list,
    archive_folder: str = None,
    archive: bool = True,
    do_truncate=True,
    add_column_quotes=False,
    destination_table: str = None,
    wipe_local_files: bool = False
):
    # Remove the default after rebooking airflow
    raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
    copy_sql = f"use schema {raw_db}.api;"

    for file_path in files:
        if archive:
            s3.archive(file_path, archive_folder)
        s3.stage(file_path)

        filename = os.path.basename(file_path)
        table_name = (
            destination_table if destination_table else filename.replace(".csv", "")
        )
        headers = get_csv_headers(file_path, add_column_quotes=add_column_quotes)
        s3_stage = "s3_stage"
        sql_truncate = (
            f"""          truncate table {raw_db}.api.{table_name};"""
            if do_truncate
            else ""
        )

        copy_sql = (
            copy_sql
            + sql_truncate
            + f"""

            copy into {raw_db}.api.{table_name}({headers})
            from @{s3_stage}/{filename}
            file_format = (format_name = csv_format skip_header = 1
                FIELD_OPTIONALLY_ENCLOSED_BY = '"');
        """
        )

        if wipe_local_files:
            log.info(f"Removing file {file_path} from Airflow local storage.")
            OSUtils.remove_file(path=file_path)

    return copy_sql


def get_csv_headers(file_path: str, add_column_quotes: bool) -> str:
    with open(file_path, "r") as f:
        headers = f.readline()

    result = headers.rstrip("\n").upper()
    if add_column_quotes:
        result = ",".join([f'"{x}"' for x in result.split(",")])
    return result


def log_output(output, log_level="info"):
    """
    Logs the cmd output line by line
    This prevents the 256 kb per event limit on AWS cloud watch
    """

    log.info("Logging Output...")
    log.info(f"{log.name}")
    print("PRINT LOGGING OUTPUT...")
    for log_line in output.split("\n"):
        if log_level == "info":
            log.info(log_line)
        elif log_level == "warning":
            log.warning(log_line)


def download_file_from_s3(s3_path: str, local_path: str, file_name: str):
    """
    Downloads a file from S3 to the local file system. Checks that the file is already in S3 first, then deletes it
    in the target path before downloading it.

    Args:
        s3_path: The path to the folder containing the file. For example, the path for the S3 file
            s3://deel-data/airflow/dags/dbt/target/manifest.json is airflow/dags/dbt/target/
        local_path: The target folder path. This must be in existence.
        file_name: the file to be downloaded.
    """
    s3 = S3Interface()
    local_file = local_path + file_name
    s3_key = s3_path + file_name
    s3_file_exists = s3.check_for_key(bucket_name=s3.bucket_name, key=s3_key)
    file_metadata = s3.head_object(bucket_name=s3.bucket_name, key=s3_key)
    if s3_file_exists:
        log.info(
            f"""
            Found the file {file_name} in the {s3_path} path.
            Version ID of the file: {file_metadata.get("VersionId")}
            """
        )
        if os.path.exists(local_file):
            log.info(f"file {local_file} already exists, removing it first...")
            os.remove(local_file)
            s3.download_file(
                bucket_name=s3.bucket_name,
                key=s3_key,
                local_path=local_path,
                preserve_file_name=True,
                use_autogenerated_subdir=False,
            )
    else:
        log.info(f"The file {file_name} was not found in the {s3_path} path.")

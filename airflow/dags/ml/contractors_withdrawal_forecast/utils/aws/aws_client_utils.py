import os

import boto3
import botocore

from botocore.exceptions import ClientError

from ml.contractors_withdrawal_forecast.utils.log.log_utils import get_logger


class AwsClientUtils:
    """
    A client to interact with AWS Services.
    """

    def __init__(
        self,
        aws_access_key_id: str = None,
        aws_secret_access_key: str = None,
        aws_region: str = "eu-west-1",
        s3_endpoint: str = None
    ) -> None:
        self.logger = get_logger()

        self.aws_access_key_id = aws_access_key_id
        self.aws_secret_access_key = aws_secret_access_key
        self.aws_region = aws_region
        self.s3_endpoint = s3_endpoint or os.environ.get("S3_ENDPOINT")

        self.aws_session = boto3.session.Session(region_name=self.aws_region)
        self.s3_client = self.get_s3_client()

    def get_s3_client(self) -> botocore.client.BaseClient:
        """
        Initialize and return standard S3 client.
        """
        s3_client = self.aws_session.client(
            service_name="s3",
            config=boto3.session.Config(signature_version="s3v4"),
            aws_access_key_id=self.aws_access_key_id,
            aws_secret_access_key=self.aws_secret_access_key,
            endpoint_url=self.s3_endpoint,
        )
        return s3_client

    def from_S3_to_local(
        self,
        s3_file_path: str,
        folder: str,
        overwrite_if_exists: bool = True
    ):
        """
        Get an S3 Object and store it locally

        Args:
            s3_file_path: S3 full file path
            folder: Target folder to store files after downloading
            overwrite_if_exists: If True, overwrite target files when exists.
        """

        splited_s3_file_path = s3_file_path.lower().replace("s3://", "")
        splited_s3_file_path = splited_s3_file_path.split("/")

        bucket_name, file_key, document_name = (
            splited_s3_file_path[0], "/".join(splited_s3_file_path[1:]), splited_s3_file_path[-1]
        )

        file_path = os.path.join(folder, document_name)

        write_mode = "wb+" if overwrite_if_exists else "wb"

        if not os.path.exists(file_path):
            os.makedirs(folder, exist_ok=True)

        s3_content = self.get_s3_object_reader(bucket=bucket_name, key=file_key)

        with open(file_path, write_mode) as target_file:
            target_file.write(s3_content)

        return open(file_path, "rb")

    def get_s3_object_reader(self, key, bucket):
        try:
            obj = self.s3_client.get_object(Key=key, Bucket=bucket)
        except ClientError as err:
            if err.response["Error"]["Code"] == "ExpiredToken":
                self.__init__()
                obj = self.get_object(key, bucket)
            if err.response["Error"]["Code"] == "NoSuchKey":
                raise KeyError(err.response["Error"])
            if err.response["Error"]["Code"] == "AccessDenied":
                raise KeyError(err.response["Error"])
            else:
                raise err
        return obj["Body"].read()

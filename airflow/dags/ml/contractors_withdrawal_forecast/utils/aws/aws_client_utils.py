import os
import re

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

    def __get_split_s3_path(self, s3_file_path: str) -> tuple[str, str, str]:
        """
        Decompose an S3 file path into bucket, file key and document name

        Args:
            s3_file_path: A string containing S3 full file path

        Returns:
            (bucket_name, file_key, file_name): A tuple containing bucket name, file key
                                                and file name in this order.
        """

        split_s3_file_path = re.sub("([S|s])3://", "", s3_file_path)
        split_s3_file_path = split_s3_file_path.split("/")

        return (
            split_s3_file_path[0],
            "/".join(split_s3_file_path[1:]),
            split_s3_file_path[-1]
        )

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
        bucket_name, file_key, document_name = self.__get_split_s3_path(
            s3_file_path=s3_file_path
        )

        file_path = os.path.join(folder, document_name)

        write_mode = "wb+" if overwrite_if_exists else "wb"

        if not os.path.exists(file_path):
            os.makedirs(folder, exist_ok=True)

        s3_content = self.get_s3_object_reader(bucket=bucket_name, key=file_key)

        with open(file_path, write_mode) as target_file:
            target_file.write(s3_content)

        return open(file_path, "rb")

    def from_local_to_s3(
        self,
        local_file_path: str,
        s3_file_path: str
    ) -> None:
        """
        Uploads local files to S3

        Args:
            local_file_path: A string containing the local file path
            s3_file_path: A string containing the target S3 file path

        Returns:
            None
        """
        bucket_name, file_key, file_name = self.__get_split_s3_path(
            s3_file_path=s3_file_path
        )

        self.s3_client.upload_file(
            local_file_path,
            bucket_name,
            file_key
        )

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

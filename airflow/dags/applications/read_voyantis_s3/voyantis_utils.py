import logging
import boto3
from botocore.exceptions import ClientError
from airflow.exceptions import AirflowSkipException
from airflow.models import Variable

log = logging.getLogger("airflow.task")


def assume_role(target_account_role_arn, role_session_name="CrossAccountCopySession"):
    """
    Assumes an IAM role in the target account to get temporary security credentials.

    :param target_account_role_arn: ARN of the target account IAM role
    :param role_session_name: Session name for the assumed role
    :return: Temporary session for the target account
    """
    sts_client = boto3.client("sts")

    try:
        assumed_role = sts_client.assume_role(
            RoleArn=target_account_role_arn, RoleSessionName=role_session_name
        )
        credentials = assumed_role["Credentials"]

        # Create a session for the target account with the assumed role credentials
        session = boto3.Session(
            aws_access_key_id=credentials["AccessKeyId"],
            aws_secret_access_key=credentials["SecretAccessKey"],
            aws_session_token=credentials["SessionToken"],
        )
        return session.client("s3")
    except ClientError as e:
        log.info(f"Error assuming role: {e}")
        return None


def copy_files_between_buckets(
    source_bucket: str,
    destination_bucket: str,
    prefix: str = "",
    destination_prefix: str = "",
):
    """
    Copy files from a source S3 bucket in another AWS account to a destination S3 bucket in your AWS account.

    :param source_bucket: The name of the source S3 bucket (other AWS account).
    :param destination_bucket: The name of the destination S3 bucket (your AWS account).
    :param prefix: The S3 prefix (folder) for files to copy from the source bucket. (Optional)
    :param destination_prefix: The S3 prefix (folder) to place copied files in the destination bucket. (Optional)
    """
    arn = Variable.get(
        "VOYANTIS_DEEL_S3_ACCESS_ROLE",
        "arn:aws:iam::891980223452:role/VoyantisDeelS3Access",
    )
    source_s3 = assume_role(arn)

    dest_s3 = boto3.client("s3")

    source_objects = source_s3.list_objects_v2(Bucket=source_bucket, Prefix=prefix)
    if "Contents" not in source_objects:
        log.info(f"No files found in source bucket {source_bucket}.")
        return

    dest_objects = dest_s3.list_objects_v2(
        Bucket=destination_bucket, Prefix=destination_prefix + prefix
    )
    dest_files = set()
    if "Contents" in dest_objects:
        dest_files = {
            obj["Key"].split(destination_prefix)[1] for obj in dest_objects["Contents"]
        }
    desk_keys_list = []
    for obj in source_objects["Contents"]:
        source_file_key = obj["Key"]

        if source_file_key not in dest_files and source_file_key.endswith(".csv"):

            dest_key = destination_prefix + source_file_key
            desk_keys_list.append(dest_key)

            file_obj = source_s3.get_object(Bucket=source_bucket, Key=source_file_key)
            file_content = file_obj["Body"].read()

            dest_s3.put_object(
                Bucket=destination_bucket,
                Key=dest_key,
                Body=file_content,
            )
            log.info(
                f"Copying new file {source_file_key} to destination bucket {destination_bucket}/{dest_key}"
            )
        else:
            log.info(
                f"File {source_file_key} already exists in destination bucket, skipping."
            )

    if len(desk_keys_list) < 1:
        raise AirflowSkipException("No new file found")

    return "|".join(desk_keys_list)

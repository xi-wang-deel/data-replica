import json
import logging

from airflow.models import Variable
from deel_custom_packages.utils.aws_utils import Secrets, S3Interface
from deel_custom_packages.utils.os_utils import OSUtils

log = logging.getLogger("airflow.task")


def upload_s3(file_path):
    env = Variable.get("airflow_env", "dev")
    s3_bucket = Variable.get("s3_bucket", "deel-data-dev")
    airflow_folder = "airflow" if env == "prod" else f"airflow_{env}"
    s3_key = f"{airflow_folder}/airflow_configs"  # the file name is derived from the file path
    s3 = S3Interface(s3_bucket)
    s3.write(
        file_path,
        s3_key,
    )


def encrypt_file(file_path):
    """Encrypts a file using a Fernet key stored in AWS Secrets."""
    from cryptography.fernet import Fernet

    key = Secrets.get_secret(f"{Variable.get('airflow_env', 'dev')}_fernet_key".upper())
    fernet = Fernet(key)

    with open(file_path, "r") as f:
        vars = json.load(f)

    encrypted_vars = fernet.encrypt(json.dumps(vars).encode())
    with open(file_path, "wb") as f:
        f.write(encrypted_vars)
    log.info(f"Encrypted file: {file_path}")


def encrypt_and_upload(file_path):
    """Encrypts a file using a Fernet key stored in AWS Secrets and uploads it to s3."""
    try:
        encrypt_file(file_path)
        upload_s3(file_path)
    except Exception as e:
        raise e
    finally:
        OSUtils.remove_file(file_path)

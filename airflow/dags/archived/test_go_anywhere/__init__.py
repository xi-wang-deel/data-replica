from datetime import datetime
from airflow.decorators import dag, task
from deel_custom_packages.utils.aws_utils import Secrets
from deel_custom_packages.utils.os_utils import get_current_folder_name
import paramiko


@dag(
    dag_id=get_current_folder_name(),  # test_go_anywhere
    schedule=None,
    start_date=datetime(2024, 4, 19),
)
def test_sftp():
    @task
    def test_connect() -> None:
        """Upload to folder in SFTP."""
        # Connect
        host = Secrets.get_secret("GOANYWHERE_HOST")
        username = Secrets.get_secret("GOANYWHERE_USER")
        password = Secrets.get_secret("GOANYWHERE_PASSWORD")
        transport = paramiko.Transport((host, 22))
        transport.connect(None, username, password)
        print("connecting...")
        sftp = paramiko.SFTPClient.from_transport(transport)
        # Upload
        if sftp:
            print("connected!!")
        else:
            print("connection failed")
        # Close
        print("connected")
        sftp.close()
        transport.close()
        return

    test_connect()


test_sftp()

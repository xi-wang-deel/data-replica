
from airflow import AirflowException
from io import StringIO
import logging
import paramiko
import paramiko.ssh_exception

log = logging.getLogger("airflow.task")


class SFTPClient:
    """
    SFTPClient class for connecting to an SFTP server.
    It requires a connection dictionary with the following keys:
    - hostname: str
    - username: str
    - private_key_content: str
    - password: str
    - port: int
    It can however be adjusted to handle other connection options.
    """
    def __init__(self, **credentials):
        self.hostname = credentials.get("hostname")
        self.username = credentials.get("username")
        self.private_key_content = credentials.get("private_key_content")
        self.password = credentials.get("password")
        self.port = credentials.get("port", 22)
        self.transport = None
        self.sftp = None

    def connect(self):
        """
        Creates the SFTP connection and starts an SFTP session.
        """
        try:
            private_key_file = StringIO(self.private_key_content)
            private_key = paramiko.RSAKey.from_private_key(private_key_file, password=self.password)

            self.transport = paramiko.Transport((self.hostname, self.port))
            self.transport.connect(username=self.username, pkey=private_key)

            self.sftp = paramiko.SFTPClient.from_transport(self.transport)
            log.info("SFTP connection established successfully.")

        except Exception as e:
            self.close()
            raise paramiko.ssh_exception.NoValidConnectionsError(f"Failed to establish SFTP connection: {e}")

    def test_connection(self):
        """
        Tests the connection to the SFTP server.
        """
        if self.sftp:
            try:
                self.sftp.listdir(".")
                log.info("Connection test successful.")
            except Exception as e:
                raise AirflowException(f"Connection test failed: {e}")
        else:
            raise paramiko.ssh_exception.NoValidConnectionsError("SFTP connection not established.")

    def create_directory(self, remote_directory: str):
        """
        Creates a directory on the SFTP server.
        """
        try:
            self.sftp.mkdir(remote_directory)
            log.info(f"Directory created: {remote_directory}")
        except IOError:
            log.info(f"Directory {remote_directory} already exists or could not be created.")
        except Exception as e:
            raise AirflowException(f"Failed to create directory: {e}")

    def upload_file(self, local_file_path: str, remote_file_path: str):
        """
        Uploads a file to the SFTP server.
        """
        try:
            self.sftp.put(local_file_path, remote_file_path)
            log.info(f"File uploaded to {remote_file_path}")
        except Exception as e:
            raise AirflowException(f"Failed to upload file: {e}")

    def delete_file(self, remote_file_path: str):
        """
        Deletes a file from the SFTP server.
        """
        try:
            self.sftp.remove(remote_file_path)
            log.info(f"File {remote_file_path} deleted successfully.")
        except Exception as e:
            raise AirflowException(f"Failed to delete file: {e}")

    def list_files(self, remote_directory: str):
        """
        Lists the files in a directory on the SFTP server.
        """
        try:
            files = self.sftp.listdir_attr(remote_directory)
            for file in files:
                log.info(f"{file.filename} - Size: {file.st_size} bytes - Last Modified: {file.st_mtime}")
        except Exception as e:
            raise AirflowException(f"Failed to list files: {e}")

    def list_directories(self, remote_directory: str):
        """
        Lists the directories in a directory on the SFTP server.
        """
        try:
            all_items = self.sftp.listdir_attr(remote_directory)
            directories = [item.filename for item in all_items]

            log.info(f"Directories in {remote_directory}: {', '.join(directories)}")
        except Exception as e:
            raise AirflowException(f"Failed to list directories: {e}")

    def close(self):
        """
        Closes SFTP connection.
        """
        if self.sftp:
            self.sftp.close()
        if self.transport:
            self.transport.close()
        log.info("SFTP connection closed.")

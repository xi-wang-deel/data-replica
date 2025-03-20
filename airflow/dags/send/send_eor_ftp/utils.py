import os
import datetime
import ftplib
import paramiko
import looker_sdk
from deel_custom_packages.utils.aws_utils import S3Interface, Secrets

providers = {
    "Unisure": {
        "type": "FTP",
        "looker_id": "19",
        "filename_date": True,
        "filepath": "/incoming",
        "file_pattern": ["Unisure_deel_members_*"],
    },
    "Sterling": {
        "type": "SFTP",
        "looker_id": "31",
        "filename_date": False,
        "filepath": "/incoming",
        "file_pattern": ["Sterling_deel_members_*"],
    },
    "Ben": {
        "type": "SFTP",
        "looker_id": "530",
        "filename_date": True,
        "filepath": "",
        "file_pattern": ["Ben_deel_members_*"],
    },
}


def load_provider_ftp(**kwargs) -> str:
    """Wrapper function to store Looker csv and (S)FTP for provider."""
    s3 = S3Interface()

    provider = kwargs["provider"]
    if provider not in providers:
        return f'Provider "{provider}" is not covered'

    filename_no_date = provider + "_deel_members" + ".csv"
    filename = (
        provider
        + "_deel_members_"
        + datetime.datetime.utcnow().strftime("%Y%m%d")
        + ".csv"
    )
    filename_to_load = (
        filename if providers[provider]["filename_date"] else filename_no_date
    )
    target_file = "/tmp/" + filename
    looker_id = providers[provider]["looker_id"]
    path = providers[provider]["filepath"]

    # TODO: REMOVE THIS IF ONCE THANKS BEN ISSUES ARE SORTED
    if provider == "Ben":
        get_thanks_ben_data(target_file)
    else:
        create_looker_csv(looker_id, target_file)
    s3.archive(target_file, "ftp_files")

    # Need to add these to doppler
    host = Secrets.get_secret(f"{provider}_host".upper())
    username = Secrets.get_secret(f"{provider}_username".upper())
    password = Secrets.get_secret(f"{provider}_password".upper())

    if providers[provider]["type"] == "FTP":
        ftp_file(
            target_file,
            filename_to_load[len(provider) + 1 :],
            host,
            username,
            password,
            path,
        )
    elif providers[provider]["type"] == "SFTP":
        sftp_file(
            target_file,
            filename_to_load[len(provider) + 1 :],
            host,
            username,
            password,
            path,
        )

    return f"Loaded file to {provider}"


def create_looker_csv(look_id: str, target_file: str) -> None:
    """Env variables or looker.ini, then run look."""
    sdk = looker_sdk.init40()
    look = sdk.run_look(
        look_id=look_id,
        limit=-1,
        apply_formatting=False,
        apply_vis=True,
        result_format="csv",
    )
    with open(target_file, "w") as file:
        file.write(look)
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
    # Connect
    transport = paramiko.Transport((host, 22))
    transport.connect(None, username, password)
    sftp = paramiko.SFTPClient.from_transport(transport)
    # Upload
    sftp.put(target_file, f"{path}/{filename}")
    # Close
    sftp.close()
    transport.close()
    return


# TODO: Remove this method after thanks ben issues are sorted.
def get_thanks_ben_data(target_file):
    """Get Thanks Ben data."""
    import csv
    from deel_custom_packages.utils.snowflake_utils import execute_query
    import logging
    import os

    log = logging.getLogger("airflow.task")
    base_path = os.path.dirname(os.path.abspath(__file__))
    sql_file = os.path.join(base_path, "temp_thanks_ben.sql")
    with open(sql_file, "r") as file:
        sql = file.read()
    data = execute_query(sql, returns_results=True)

    if not data:
        return
    keys = data[0].keys()
    with open(target_file, "w", newline="") as output_file:
        dict_writer = csv.DictWriter(output_file, fieldnames=keys)
        dict_writer.writeheader()
        dict_writer.writerows(data)
    log.info(f"Thanks Ben data written to {target_file}")
    return


# Looker SDK
os.environ["LOOKERSDK_BASE_URL"] = Secrets.get_secret("LOOKER_BASE_URL")
os.environ["LOOKERSDK_CLIENT_ID"] = Secrets.get_secret("AIRFLOW_LOOKER_CLIENT_ID")
os.environ["LOOKERSDK_CLIENT_SECRET"] = Secrets.get_secret(
    "AIRFLOW_LOOKER_CLIENT_SECRET"
)
os.environ["LOOKERSDK_VERIFY_SSL"] = Secrets.get_secret("LOOKER_VERIFY_SSL")

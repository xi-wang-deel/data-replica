from concurrent.futures import ThreadPoolExecutor, as_completed
from requests.adapters import HTTPAdapter
from urllib3.util import Retry
from typing import Tuple, Callable, Any, List
import csv
import logging
import math
import os
import random
import requests
import select
import subprocess
from enum import Enum
from airflow.models import Variable
from airflow.datasets import Dataset

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s %(name)s %(levelname)s: %(message)s"
)
log = logging.getLogger(__name__)

S3_BUCKET = Variable.get("S3_BUCKET", "deel-data-dev")


# Enum for airflow datasets
class DatasetEnum(Enum):
    CORE_DEEL_DATABASES = Dataset(
        uri=f"s3://{S3_BUCKET}/airflow/datasets/core_deel_databases", extra={}
    )
    DBT_DS_MONTHLY__RUN_DBT_MODELS = Dataset(
        uri="dbt_ds_monthly.run_dbt_models", extra={}
    )
    DBT_PDH_GOLDEN_DEEL_REFRESH__DBT_BUILD = Dataset(
        uri="dbt_pdh_golden_deel_refresh.dbt_build", extra={}
    )
    DBT_CORE_DEEL_DATABASES__CHECK_DBT_EXECUTION = Dataset(
        uri="dbt_core_deel_databases.check_dbt_execution", extra={}
    )


def is_prod() -> bool:
    """
    Check if the environment variable 'IS_PROD_AIRFLOW' is set to 'true' from
    the Airflow plugin.

    Returns:
        bool: True if 'is_prod' is set to 'true', False otherwise.
    """
    return os.getenv("IS_PROD_AIRFLOW", "false") == "true"
    # return Variable.get("is_prod", "false") == "true"


def make_request(
    url: str,
    headers: dict = None,
    params: dict = None,
    req_timeout=60,
    request_type: str = "GET",
    data: str = None,
    **kwargs,
) -> requests.models.Response:
    """Helper function for HTTP requests"""
    session = requests.Session()
    retry = Retry(
        total=3,
        status_forcelist=[429, 500, 502, 503, 504],
        allowed_methods=["HEAD", "GET", "OPTIONS"],
        backoff_factor=1,
    )

    adapter = HTTPAdapter(max_retries=retry)

    if headers:
        session.headers.update(headers)
    session.mount("http://", adapter)
    session.mount("https://", adapter)

    session.auth = kwargs.get("auth")
    request = getattr(session, request_type.lower())
    if request_type == "POST":
        response = request(url, timeout=req_timeout, params=params, data=data)
    else:
        response = request(url, timeout=req_timeout, params=params)

    return response


def write_dict_csv(filename: str, data: dict, delimeter: str = ",") -> str:
    """
    Writes data from a dic into a csv file and saves it into the /tmp dir

    :filename: Name of the file -> my_file.csv
    :data: dict containing the list of unique headers and a list of dicts containing
     data ->
        {
            'headers': ['a', 'b', 'c'],
            'rows': [
                {'a': 'some val', 'b': 'another val'},
                ..,
                {'b': 'some b val', 'c': 'some c val'}
            ]
        }
    """

    file_path = os.path.join("/tmp", filename)

    with open(file_path, "w") as f:
        writer = csv.DictWriter(
            f,
            fieldnames=data["headers"],
            quotechar='"',
            quoting=csv.QUOTE_NONNUMERIC,
            escapechar="\\",
            delimiter=delimeter,
        )
        writer.writeheader()
        try:
            writer.writerows(data["rows"])
        except Exception as e:
            api_headers = data["headers"]
            raise OSError(
                f'Failed writing file "{filename}".\nIncoming API header:'
                f" {api_headers}\nError: {e}"
            )

    return file_path


def exe_cmd(cmd: str, file_name: str = None) -> Tuple[int, str]:
    """Create a .sh file and run it"""

    if file_name is None:
        random_number = random.randrange(100)
        file_name = f"/tmp/cmd_command_{random_number}.sh"

    with open(file_name, "w+") as f:
        f.write(cmd)

    cmd_run = subprocess.Popen(
        ["sh", file_name],
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    )

    output_file = "/tmp/cmd_output.txt"

    with open(output_file, "wb") as f:
        dataend = False
        while cmd_run.returncode is None or not dataend:
            cmd_run.poll()
            dataend = False

            ready = select.select([cmd_run.stdout, cmd_run.stderr], [], [], 1.0)

            if cmd_run.stderr in ready[0]:
                data = cmd_run.stderr.read(1024)
                if len(data) > 0:
                    f.write(data)

            if cmd_run.stdout in ready[0]:
                data = cmd_run.stdout.read(1024)
                if len(data) == 0:  # Read of zero bytes means EOF
                    dataend = True
                else:
                    f.write(data)

    try:
        cmd_run.wait(timeout=60 * 40)
    except subprocess.TimeoutExpired as e:
        raise TimeoutError(
            f"The command is taking too long. Terminating the execution!\n{e}"
        )

    with open(output_file, "rb") as f:
        cmd_output = f.read().decode("utf-8")

    return cmd_run.returncode, cmd_output


def write_csv_object(filename: str, csv_data: str) -> str:
    """
    Writes CSV data from a CSV object (string or file-like object) to a CSV file
    and saves it into the /tmp directory.

    :filename: Name of the file -> my_file.csv
    :csv_data: CSV object (could be a string or file-like object containing CSV data)
    """

    file_path = os.path.join("/tmp", filename)
    csv_lines = csv_data.splitlines() if isinstance(csv_data, str) else csv_data

    with open(file_path, "w") as f:
        csv_reader = csv.reader(csv_lines)
        csv_writer = csv.writer(
            f, quotechar='"', quoting=csv.QUOTE_NONNUMERIC, escapechar="\\"
        )

        try:
            for row in csv_reader:
                csv_writer.writerow(row)
        except Exception as e:
            raise OSError(f'Failed writing file "{filename}". Error: {e}')

    return file_path


def write_generator_object(filename: str, data_generator: iter) -> str:
    """
    Writes data from a generator into a csv file and saves it into the /tmp dir

    :filename: Name of the file -> my_file.csv
    :data_generator: generator containing the list of unique headers and a list of dicts containing
    """

    file_path = os.path.join("/tmp", filename)
    csv_headers = next(data_generator).replace(".", "_")
    rows = 0

    with open(file_path, "w") as f:
        f.write(csv_headers + "\n")

        for line in data_generator:
            f.write(line + "\n")
            rows += 1

    headers = [header.strip('"').strip("'") for header in csv_headers.split(",")]

    return {
        "file_path": file_path,
        "rows": rows,
        "headers": headers,
    }


def encrypt_file(file_path: str, public_key_str: str) -> str:
    """
    Encrypt a file using a PGP public key string.

    Args:
        file_path (str): Path to the file to encrypt.
        public_key_str (str): ASCII-armored PGP public key string.

    Returns:
        str: Path to the encrypted file (.pgp).
    """
    import pgpy
    public_key, _ = pgpy.PGPKey.from_blob(public_key_str)

    with open(file_path, "rb") as f:
        file_data = f.read()

    message = pgpy.PGPMessage.new(file_data, file=True)
    encrypted_message = public_key.encrypt(message)

    encrypted_path = file_path + ".pgp"
    with open(encrypted_path, "w", encoding="utf-8") as f:
        f.write(str(encrypted_message))

    log.info(f"File {file_path} encrypted successfully, saved as {encrypted_path}.")

    return encrypted_path


def run_in_parallel(
    func: Callable,
    args: List[Any],
    max_workers: int = 10,
    show_progress: bool = True,
    task_name: str = "Task"
):
    """
    Runs a function in parallel over a list of items using a thread pool.

    Args:
        func (Callable): The function to execute. Must accept one argument (the item).
        args (List[Any]): List of args to process.
        max_workers (int): Number of concurrent threads.
        show_progress (bool): Whether to log.info progress logs.
        task_name (str): Name to use in logs.

    Returns:
        List[Any]: List of results from the function (in order of completion).
    """
    total_tasks = len(args)
    total_batches = math.ceil(total_tasks / max_workers)
    results = []

    if show_progress:
        log.info(
            f"Starting {task_name.lower()}s in batches of {max_workers} "
            f"(Total: {total_tasks}, ~{total_batches} batches)"
        )

    completed = 0
    batch = 0

    with ThreadPoolExecutor(max_workers=max_workers) as executor:
        futures = {executor.submit(func, arg): arg for arg in args}

        for i, future in enumerate(as_completed(futures), start=1):
            item = futures[future]
            try:
                result = future.result()
                results.append(result)
                if show_progress:
                    log.info(f"[{i}/{total_tasks}] {task_name} for {item}")
            except Exception as e:
                if show_progress:
                    log.info(f"[{i}/{total_tasks}] {task_name} for {item} failed: {e}")
                results.append(None)

            completed += 1
            if show_progress and (completed % max_workers == 0 or completed == total_tasks):
                batch += 1
                log.info(f"\nBatch {batch}/{total_batches} completed.\n")

    return results

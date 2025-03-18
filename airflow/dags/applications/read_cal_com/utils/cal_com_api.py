import os
import uuid
import json
import asyncio
import time
import aiohttp
from urllib.parse import urljoin
import aiohttp.client_exceptions
from airflow.models import Variable
from deel_custom_packages.utils.aws_utils import Secrets
from deel_custom_packages.utils.airflow_utils import log
from typing import List, Dict, Any


API_KEY = Secrets.get_secret("CAL_COM_API_KEY")
BASE_URL = "https://api.cal.com/v1/"
REQUEST_COUNT = 0
START_TIME = time.time()


def async_retry(retries=3, delay=3):
    """Decorator for retrying async API calls"""

    def decorator(func):

        async def wrapper(*args, **kwargs):
            attempts = 0
            error = ""
            while attempts < retries:
                try:
                    return await func(*args, **kwargs)
                except aiohttp.client_exceptions.ClientResponseError as e:
                    log.info(f"Retry Attempt {attempts + 1} FAILED!")
                    log.error(f"STATUS: {e.status}, MESSAGE: {e.message}")
                    error = e
                    time.sleep(delay)
                    attempts += 1
            raise aiohttp.client_exceptions.ClientError(error.message)

        return wrapper

    return decorator


class CalComAPI:
    """
    A class to interact with the CalCom API for fetching booking data.

    Attributes:
        take (int): The number of records to take per API call.
        endpoint (str): The endpoint to hit on the CalCom API.
        tasks (int): The number of parallel tasks to run.
        local_file_path (str): The local file path to save the fetched data.
    """

    def __init__(
        self,
        endpoint: str = "bookings",
        tasks: int = 10,
        local_file_path: str = "/tmp",
        start_page: int = None,
        end_page: int = None,
    ) -> None:
        """
        Initializes the CalComAPI with the specified parameters.

        Args:
            take (int): Number of records to fetch per API call. Default is 250.
            endpoint (str): API endpoint to interact with. Default is "bookings".
            tasks (int): Number of parallel tasks for fetching data. Default is 10.
            local_file_path (str): Directory path to save fetched data. Default is "/tmp".
        """
        self.url = urljoin(BASE_URL, endpoint)
        self.endpoint = endpoint
        self.tasks = tasks
        self.local_file_path = local_file_path
        self.start_page = start_page
        self.end_page = end_page

    @staticmethod
    def resolve_nested_key(data: Dict[str, Any], key_path: str, delimiter: str = ".") -> Any:
        """
        Resolves a nested key in a dictionary using a key path string.

        Args:
            data (Dict[str, Any]): The dictionary to resolve the key path in.
            key_path (str): The key path, e.g., "bookings.data".
            delimiter (str): The delimiter separating keys in the key path. Default is ".".

        Returns:
            Any: The value at the specified key path, or None if the path does not exist.
        """
        keys = key_path.split(delimiter)
        for key in keys:
            if isinstance(data, dict) and key in data:
                data = data[key]
            else:
                return None
        return data

    def append_params_to_response(self, response_json: dict, params: dict, append_params: list, key_path: str):
        data = self.resolve_nested_key(data=response_json, key_path=key_path)
        append_data = {param: params[param] for param in append_params}

        return [{**row, **append_data} for row in data if data]

    @async_retry(retries=3, delay=60)
    async def fetch_page(
        self, session: aiohttp.ClientSession, params: dict, params_to_append: list, key_path: str
    ) -> List[Dict[str, Any]]:
        """
        Fetches a single page of data from the API with rate limiting.

        Args:
            session (aiohttp.ClientSession): The HTTP session to use for making requests.
            params (dict): Query parameters for the request.
            params_to_append (list): Extra parameters to append to the response.
            key_path (str): Key path for response manipulation.

        Returns:
            List[Dict[str, Any]]: A list of records from the API.
    """
        global REQUEST_COUNT, START_TIME
        threshold = 490
        period = 60
        elapsed_time = time.time() - START_TIME

        if elapsed_time > period:
            START_TIME = time.time()
            REQUEST_COUNT = 0
            log.info("Rate limit window reset.")

        if REQUEST_COUNT >= threshold:
            sleep_time = period - elapsed_time
            log.warning(
                f"Rate limit threshold reached ({REQUEST_COUNT} requests). "
                f"Sleeping for {sleep_time:.2f} seconds."
            )
            await asyncio.sleep(max(0, sleep_time))
            START_TIME = time.time()
            REQUEST_COUNT = 0

        # Increment the request count
        REQUEST_COUNT += 1
        log.info(f"fetching data from url {self.url} with params {params}")
        params["apiKey"] = API_KEY
        async with session.get(
            self.url, params=params, raise_for_status=True
        ) as response:
            response.raise_for_status()
            res_json = await response.json()
            res_json = self.append_params_to_response(res_json, params, params_to_append, key_path)
            log.info(f"Page fetched: {len(res_json)} records.")
            return res_json

    async def fetch_booking_data(self) -> List[Dict[str, Any]]:
        """
        Fetches all pages of data from the CalCom API.

        Returns:
            List[Dict[str, Any]]: A list containing all booking records fetched.
        """
        async with aiohttp.ClientSession() as session:
            if self.start_page:
                page = int(self.start_page)
            elif Variable.get("cal_bookings_v1_last_page"):
                page = int(Variable.get("cal_bookings_v1_last_page"))
            else:
                page = 1
            all_data = []
            loop = True
            params = {"take": 250, "expand": "team"}
            while loop:
                # Creating a batch of tasks to fetch pages in parallel
                tasks = [
                    self.fetch_page(
                        session=session,
                        params={**params, "page": page + i},
                        params_to_append=["page"],
                        key_path="bookings",
                    )
                    for i in range(self.tasks)]
                responses = await asyncio.gather(*tasks)
                # Process the responses and check for termination condition
                batch_data = []
                for data in responses:
                    is_end_page = page >= int(self.end_page) if self.end_page else False
                    if len(data) < params["take"] or is_end_page:
                        loop = False
                        log.info(f"End page reached: {page}")
                        Variable.set("cal_bookings_v1_last_page", page)
                    if data:  # exclude empty pages if any.
                        batch_data.extend(data)
                all_data.extend(batch_data)
                page += self.tasks  # Increment page by the number of parallel tasks
        return all_data

    def write_to_file(self, data: List[Dict[str, Any]]) -> str:
        """
        Writes the fetched data to a JSON file.

        Args:
            data (List[Dict[str, Any]]): The data to write to the file.

        Returns:
            str: The file path where the data was saved.
        """
        uq_id = uuid.uuid1().hex
        file_name = f"cal_{self.endpoint}_{uq_id}.json"
        filepath = os.path.join(self.local_file_path, file_name)
        with open(filepath, "w") as f:
            json.dump(data, f)
        log.info(f"File written to: {self.local_file_path}")
        return filepath

    def extract_booking_data(self) -> str:
        """
        Orchestrates the process of fetching data and writing it to a file.

        Returns:
            str: The file path where the data was saved.
        """
        log.info("Extracting Data....")
        data = asyncio.run(self.fetch_booking_data())
        file_path = self.write_to_file(data)
        log.info(f"Fetched {len(data)} records.")
        return file_path


if __name__ == "__main__":
    cal = CalComAPI(tasks=5).extract_booking_data()

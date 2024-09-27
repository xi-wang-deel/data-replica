import os
import uuid
import json
import asyncio
import time
import aiohttp
from urllib.parse import urljoin
import aiohttp.client_exceptions
from deel_custom_packages.utils.aws_utils import Secrets
from deel_custom_packages.utils.airflow_utils import log
from typing import List, Dict, Any


API_KEY = Secrets.get_secret("CAL_COM_API_KEY")
BASE_URL = "https://api.cal.com/v1/"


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
        take: int = 250,
        endpoint: str = "bookings",
        tasks: int = 10,
        local_file_path: str = "/tmp",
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
        self.take = take
        self.endpoint = endpoint
        self.tasks = tasks
        self.local_file_path = local_file_path

    @staticmethod
    def append_page_to_response(response_json, page):
        return [
            {**row, "page": page}
            for row in response_json.get("bookings")
            if response_json.get("bookings")
        ]

    @async_retry(retries=3)
    async def fetch_page(
        self, session: aiohttp.ClientSession, page: int
    ) -> List[Dict[str, Any]]:
        """
        Fetches a single page of data from the CalCom API.

        Args:
            session (aiohttp.ClientSession): The HTTP session to use for making requests.
            page (int): The page number to fetch.

        Returns:
            List[Dict[str, Any]]: A list of booking records for the specified page.
        """
        log.info(f"fetching page: {page}")
        params = {"apiKey": API_KEY, "take": self.take, "page": page, "expand": "team"}
        async with session.get(
            self.url, params=params, raise_for_status=True
        ) as response:
            response.raise_for_status()
            res_json = await response.json()
            res_json = self.append_page_to_response(res_json, page)
            log.info(f"Page {page} fetched: {len(res_json)} records.")
            return res_json

    async def fetch_all_data(self) -> List[Dict[str, Any]]:
        """
        Fetches all pages of data from the CalCom API.

        Returns:
            List[Dict[str, Any]]: A list containing all booking records fetched.
        """
        async with aiohttp.ClientSession() as session:
            page = 1
            all_data = []
            loop = True
            while loop:
                # Creating a batch of tasks to fetch pages in parallel
                tasks = [self.fetch_page(session, page + i) for i in range(self.tasks)]
                responses = await asyncio.gather(*tasks)
                # Process the responses and check for termination condition
                batch_data = []
                for data in responses:
                    if len(data) < self.take:
                        loop = False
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

    def extract(self) -> str:
        """
        Orchestrates the process of fetching data and writing it to a file.

        Returns:
            str: The file path where the data was saved.
        """
        log.info("Extracting Data....")
        data = asyncio.run(self.fetch_all_data())
        file_path = self.write_to_file(data)
        log.info(f"Fetched {len(data)} records.")
        return file_path


if __name__ == "__main__":
    cal = CalComAPI(tasks=5).extract()

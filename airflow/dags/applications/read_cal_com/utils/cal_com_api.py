import os
import uuid
import json
import asyncio
import aiohttp
import logging
from urllib.parse import urljoin
from deel_custom_packages.utils.aws_utils import aws_secret
from typing import List, Dict, Any

API_KEY = aws_secret("CAL_COM_API_KEY")
BASE_URL = "https://api.cal.com/v1/"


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
        logging.info(f"fetching page: {page}")
        params = {"apiKey": API_KEY, "take": self.take, "page": page}
        async with session.get(
            self.url,
            params=params,
        ) as response:
            response.raise_for_status()
            res_json = await response.json()
            res_json = [
                {**row, "page": page}
                for row in res_json.get("bookings")
                if res_json.get("bookings")
            ]
            logging.info(f"Page {page} fetched: {len(res_json)}")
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
        logging.info(f"File written to: {self.local_file_path}")
        return filepath

    def extract(self) -> str:
        """
        Orchestrates the process of fetching data and writing it to a file.

        Returns:
            str: The file path where the data was saved.
        """
        logging.info("Extracting Data....")
        data = asyncio.run(self.fetch_all_data())
        file_path = self.write_to_file(data)
        logging.info(f"Fetched {len(data)} records.")
        return file_path

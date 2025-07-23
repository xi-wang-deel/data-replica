import json
import logging
import pandas as pd

from datetime import datetime, timezone

from deel_custom_packages.hooks.api_hook import BaseApiHook

from concurrent.futures import ThreadPoolExecutor, as_completed


class CognismApiHook(BaseApiHook):
    """
    An Airflow API Hook responsible for interacting with the Cognism API
    executing operations as Data Enrichment.

    Args:
        base_url (str): The base Cognism API Base URL.
        api_token (str): The Cognism API authentication Token.

    Returns:
        CognismApiHook: An instance of CognismApiHook
    """

    def __init__(self, base_url: str, api_token: str, **kwargs):

        super().__init__(
            host=base_url,
            max_retries=2,
            backoff_factor=2,
            wait_time=60,
            generate_api_logs=False,
            **kwargs
        )

        self.headers = self.__get_authorization_headers(
            api_token=api_token
        )

    @staticmethod
    def __format_error_response(request_kwargs: dict, error_message: str, enrichment_date: str) -> dict:
        """
        A private function responsible for formatting the error response
        returned by the Cognism API.

        Args:
            request_kwargs (dict): The request parameters used to call the API.
            error_message (str): The error message returned by the API.
            enrichment_date (str): Formatted enrichment date.

        Returns:
            dict: A dictionary containing the formatted error response.
        """

        return [{
            "unique_key": request_kwargs.get("unique_id", ""),
            "input_parameters": request_kwargs.get("input_parameters", {}),
            "error_message": error_message,
            "enrichment_platform": "AIRFLOW",
            "enrichment_engine": "COGNISM_API",
            "enriched_at": enrichment_date,
            "enrichment_type": request_kwargs.get("enrichment_type", ""),
            "response_status": "ERROR"
        }]

    @staticmethod
    def format_enrichment_api_response(function):
        """
        A private api call wrapper that formats the cognism API responses
        according to its results retrieving a formated result for error or
        success calls.

        Returns:
            dict: A dictionary containing a formated API response.
        """

        def enrichmment_api_response_wrapper(*args, **kwargs):

            enrichment_date = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S.%f")

            try:
                api_response: dict = function(*args, **kwargs)

                api_response_metadata: dict = {
                    "unique_key": kwargs.get("unique_id", ""),
                    "enrichment_platform": "AIRFLOW",
                    "enrichment_engine": "COGNISM_API",
                    "enriched_at": enrichment_date,
                    "response_status": "SUCCESS",
                    "enrichment_type": kwargs.get("enrichment_type", ""),
                    **api_response
                }

                api_response_metadata.pop("results", None)

                api_response_results: list[dict] = api_response.get("results", [])

                api_response_results = [
                    {**api_response_metadata, **api_response_result}
                    for api_response_result in api_response_results
                ]

                return api_response_results
            except Exception as ex:
                logging.warning(f'Handling API Call Failure. Details: {ex}.')
                return CognismApiHook.__format_error_response(
                    request_kwargs=kwargs,
                    error_message=ex.args[0],
                    enrichment_date=enrichment_date
                )

        return enrichmment_api_response_wrapper

    @staticmethod
    def format_search_api_response(function):
        """
        A private api call wrapper that formats the cognism API responses
        according to its results retrieving a formated result for error or
        success calls.

        Returns:
            dict: A dictionary containing a formated API response.
        """

        def search_api_response_wrapper(*args, **kwargs):

            enrichment_date = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S.%f")

            try:
                api_response: dict = function(*args, **kwargs)

                api_response_metadata: dict = {
                    "unique_key": kwargs.get("unique_id", ""),
                    "search_criteria": kwargs.get("input_parameters", {}),
                    "enrichment_platform": "AIRFLOW",
                    "enrichment_engine": "COGNISM_API",
                    "enriched_at": enrichment_date,
                    "response_status": "SUCCESS",
                    "enrichment_type": kwargs.get("enrichment_type", ""),
                    "result_count": api_response.get("totalResults", 0)
                }

                if kwargs.get("render_search_results", False):
                    api_response_metadata["results"] = api_response.get("results", [])

                return [api_response_metadata]
            except Exception as ex:
                logging.warning(f'Handling API Call Failure. Details: {ex}.')
                return CognismApiHook.__format_error_response(
                    request_kwargs=kwargs,
                    error_message=ex.args[0],
                    enrichment_date=enrichment_date
                )

        return search_api_response_wrapper

    def __get_authorization_headers(self, api_token: str) -> dict:
        """
        A private function responsible for returning the Authorization headers
        used to call the Cognism API.

        Args:
            api_token (str): The Cognism API authentication Token.

        Returns:
            dict: A dictionary containing the Authorization Headers.
        """

        return {
            "Authorization": f"Bearer {api_token}",
            "Content-Type": "application/json"
        }

    def __get_enrichment_dataframes(self, enrichment_data: list[dict]) -> tuple:
        """
        This method handles the API received responses and divide it in two
        main dataframes, which are: enriched data and enrichment failures.

        Args:
            enrichment_data (list[dict]): A list of dictionaries containing the API responses.

        Returns:
            A tuple containg two pandas dataframes with the following data respectivelly
            enriched data and enrichment failures.
        """

        try:

            self.log.info("Getting enriched data dataframes.")

            df_enriched_data: pd.DataFrame = pd.DataFrame(data=enrichment_data)

            if df_enriched_data.shape[0] == 0:
                self.log.info("There is no enriched data to format, returning empty Dataframes.")
                return pd.DataFrame(), pd.DataFrame()

            df_success_enriched_data: pd.DataFrame = df_enriched_data[df_enriched_data['response_status'] == 'SUCCESS']
            df_success_enriched_data = df_success_enriched_data.dropna(axis=1, how='all')

            df_enrichment_failures: pd.DataFrame = df_enriched_data[df_enriched_data['response_status'] == 'ERROR']
            df_enrichment_failures = df_enrichment_failures.dropna(axis=1, how='all')

            if df_enrichment_failures.shape[0] > 0:
                df_enrichment_failures = df_enrichment_failures[
                    [
                        'unique_key', 'input_parameters', 'error_message',
                        'enrichment_platform', 'enrichment_engine', 'enriched_at',
                        'enrichment_type', 'response_status'
                    ]
                ]

            self.log.info(f"Successfully Enriched records found: {df_success_enriched_data.shape[0]} Records.")

            self.log.info(f"Enrichment failures found: {df_enrichment_failures.shape[0]} Records.")

            return df_success_enriched_data, df_enrichment_failures
        except Exception as ex:
            raise RuntimeError(
                f"Error on refining enrichment dataframes. Details: {ex}"
            )

    def __search_data_wrapper(
        self,
        search_api_callback,
        input_parameters: list[dict],
        max_parallelism: int = 50,
        fetch_size: int = 1,
        page_cursor: str = "",
        enrichment_type: str = "CONTACT_SEARCH",
        render_search_results: bool = False
    ) -> tuple[pd.DataFrame, pd.DataFrame]:
        """
        This function receives a list of salesforce objects to search and returns a pandas
        Dataframe containing the detailed info about the salesforce objects.

        Args:
            search_api_callback (func): The search API endpoint callback method.
            input_parameters (list[dict]): A list of dictionaries containing the keys UNIQUE_KEY as a unique ID
                                           and INPUT_PARAMETERS as the cognism API input parameters.
            max_parallelism (int): An integer value containing the maximum number of parallel api calls.
            fetch_size (int): API Search fetch size, this parameter will be used to slice the API requests.
            page_cursor (str): The cursor used to paginate the API results, if empty goes to the first page.
            render_search_results (bool): If True, the search results will be included in the response.

        Returns:
            tuple[pd.DataFrame, pd.DataFrame]: df_search_data, df_search_failures
        """

        try:
            search_results = []

            with ThreadPoolExecutor(max_workers=max_parallelism, thread_name_prefix="cognism-data-search") as executor:
                search_tasks = [
                    executor.submit(
                        search_api_callback,
                        unique_id=search_filters["UNIQUE_KEY"],
                        input_parameters=eval(str(search_filters["SEARCH_FILTERS"])),
                        page_size=fetch_size,
                        page_cursor=page_cursor,
                        enrichment_type=enrichment_type,
                        render_search_results=render_search_results
                    )
                    for search_filters in input_parameters
                ]

                for completed_task in as_completed(search_tasks):
                    search_results.extend(completed_task.result())

            df_search_data, df_search_failures = (
                self.__get_enrichment_dataframes(
                    enrichment_data=search_results
                )
            )

            return df_search_data, df_search_failures
        except Exception as ex:
            raise RuntimeError(
                f"Error when calling search endpoint. Details: {ex}."
            )

    def __redeem_enriched_data_wrapper(
        self,
        redeem_api_callback,
        input_parameters: list[str],
        max_parallelism: int = 50,
        fetch_size: int = 20
    ) -> tuple[pd.DataFrame, pd.DataFrame]:
        """
        This function receives a list of salesforce objects to redeem and returns a pandas
        Dataframe containing the detailed info about the salesforce objects.

        Args:
            redeem_api_callback (func): The redeem API endpoint callback method.
            input_parameters (list[str]): A list of cognism redeem Ids to be used in contacts redeem.
            max_parallelism (int): An integer value containing the maximum number of parallel api calls.
            fetch_size (int): API Redeem fetch size, this parameter will be used to slice the API requests.

        Returns:
            tuple[pd.DataFrame, pd.DataFrame]: df_redeem_data, df_redeem_failures
        """

        try:
            redeem_results = []

            redeem_rounds = [
                input_parameters[index : index + fetch_size]
                for index in range(0, len(input_parameters), fetch_size)
            ]

            with ThreadPoolExecutor(max_workers=max_parallelism, thread_name_prefix="cognism-data-redeem") as executor:
                redeem_tasks = [
                    executor.submit(
                        redeem_api_callback,
                        input_parameters=redeem_round
                    )
                    for redeem_round in redeem_rounds
                ]

                for completed_task in as_completed(redeem_tasks):
                    redeem_results.extend(completed_task.result())

            df_redeem_data, df_redeem_failures = (
                self.__get_enrichment_dataframes(
                    enrichment_data=redeem_results
                )
            )

            return df_redeem_data, df_redeem_failures
        except Exception as ex:
            raise RuntimeError(
                f"Error when calling reedem endpoint. Details: {ex}."
            )

    def __enrich_data_wrapper(
        self,
        enrichment_api_callback,
        objects_to_enrich: list[dict],
        enrichment_type: str,
        max_parallelism: int = 50
    ):
        """
        This function handles the Cognism Enrichment API calls and returns two
        pandas dataframes, one containing the successfull API requestes, and a second one
        containing the failed API requests.

        Args:
            enrichment_api_callback (func): An API enrichment function callback wich will be
                                            responsible for handling the API calls.
            objects_to_enrich (list[dict]): A list of dictionaries containing the keys UNIQUE_KEY as a unique ID
                                            and INPUT_PARAMETERS as the cognism API input parameters.
            max_parallelism (int): An integer value containing the maximum number of parallel api calls.

        Returns:
            tuple[pd.Dataframe]: df_enriched_data, df_enrichment_failures
        """

        try:
            processed_data = []

            with ThreadPoolExecutor(max_workers=max_parallelism, thread_name_prefix="enrich-contacts") as executor:
                enrichment_tasks = [
                    executor.submit(
                        enrichment_api_callback,
                        unique_id=object["UNIQUE_KEY"],
                        input_parameters=eval(str(object["INPUT_PARAMETERS"])),
                        enrichment_type=enrichment_type
                    )
                    for object in objects_to_enrich
                ]

                for completed_task in as_completed(enrichment_tasks):
                    processed_data.extend(completed_task.result())

            df_enriched_data, df_enrichment_failures = (
                self.__get_enrichment_dataframes(
                    enrichment_data=processed_data
                )
            )

            return df_enriched_data, df_enrichment_failures
        except Exception as ex:
            raise RuntimeError(
                f"Error when calling the data enrichment API. Details: {ex}."
            )

    @format_search_api_response
    def __call_search_contacts_api(
        self,
        unique_id: str,
        input_parameters: dict,
        page_size: int = 1,
        page_cursor: str = "",
        enrichment_type: str = "CONTACT_SEARCH",
        render_search_results: bool = False
    ) -> dict:
        """
        This function call the Congnism /api/search/contact endpoint
        and returns a dictionary containing the search results for the Given
        Salesforce contact.

        Args:
            unique_id (str): The original reference of Salesforce ID.
            input_parameters (dict): The input filter parameters used to call Cognism API.
            page_size (int): The number of results to be retrieved per API call.
            page_cursor (str): The cursor used to paginate the API results, if empty goes to the first page.
            enrichment_type (str): The type of enrichment being performed.

        Returns:
            dict: A dictionary containing the API returned value.
        """
        self.log.debug(
            f"Calling Cognism Contact Search API for Salesforce ID: {unique_id}."
            f" Enrichment Type: {enrichment_type}. Render Search Results: {render_search_results}."
        )

        return self.post(
            endpoint=f"/api/search/contact/search?indexSize={page_size}&lastReturnedKey={page_cursor}",
            data=json.dumps(input_parameters)
        )

    @format_enrichment_api_response
    def __call_enrich_contact_api(
        self,
        unique_id: str,
        input_parameters: dict,
        enrichment_type: str = "CONTACT_ENRICHMENT"
    ) -> dict:
        """
        This function call the Congnism /api/search/contact/enrich endpoint
        and returns a dictionary containing the enriched data for the Given
        Salesforce contact.

        Args:
            unique_id (str): The original reference of Salesforce ID.
            input_parameters (dict): The input filter parameters used to call Cognism API.

        Returns:
            dict: A dictionary containing the API returned value.
        """
        self.log.debug(
            f"Calling Cognism Account enrichment API for Salesforce Contact/Lead ID: {unique_id}."
            f" Enrichment Type: {enrichment_type}."
        )

        return self.post(
            endpoint="api/search/contact/enrich",
            data=json.dumps(input_parameters)
        )

    @format_enrichment_api_response
    def __call_enrich_account_api(
        self,
        unique_id: str,
        input_parameters: dict,
        enrichment_type: str = "ACCOUNT_ENRICHMENT"
    ) -> dict:
        """
        This function call the Congnism /api/search/account/enrich endpoint
        and returns a dictionary containing the enriched data for the Given
        Salesforce account.

        Args:
            unique_id (str): The original reference of Salesforce ID.
            input_parameters (dict): The input filter parameters used to call Cognism API.

        Returns:
            dict: A dictionary containing the API returned value.
        """
        self.log.debug(
            f"Calling Cognism Account enrichment API for Salesforce Account ID: {unique_id}. "
            f"Enrichment Type: {enrichment_type}."
        )

        return self.post(
            endpoint="/api/search/account/enrich",
            data=json.dumps(input_parameters)
        )

    @format_enrichment_api_response
    def __call_redeem_contacts_api(
        self,
        input_parameters: list[str],
        enrichment_type: str = "CONTACT_REDEEM"
    ) -> dict:
        """
        This function makes bulk calls to the cognism redeem contacts API
        which returns details about the contacts to enrich.

        Args:
            input_parameters (list[str]): A list of cognism IDs that will be used to redeem the API results.

        Returns:
            dict: A dictionary containing the API results.
        """
        self.log.info(
            f"Calling Cognism contact redeem API Enrichment Type: {enrichment_type}."
        )

        return self.post(
            endpoint="/api/search/contact/redeem",
            data=json.dumps({"redeemIds": input_parameters})
        )

    @format_enrichment_api_response
    def __call_redeem_accounts_api(self, input_parameters: list[str], enrichment_type: str = "ACCOUNT_REDEEM") -> dict:
        """
        This function makes bulk calls to the cognism redeem accounts API
        which returns details about the accounts to enrich.

        Args:
            input_parameters (list[str]): A list of cognism IDs that will be used to redeem the API results.

        Returns:
            dict: A dictionary containing the API results.
        """
        self.log.debug(
            f"Calling Cognism account redeem API Enrichment Type: {enrichment_type}."
        )

        return self.post(
            endpoint="/api/search/account/redeem",
            data=json.dumps({"redeemIds": input_parameters})
        )

    def search_contacts(
        self,
        input_parameters: list[dict],
        fetch_size: int = 1,
        page_cursor: str = "",
        enrichment_type: str = "CONTACT_SEARCH",
        max_parallelism: int = 50,
        render_search_results: bool = False
    ) -> dict:
        """
        This function receives a salesforce contact id and calls the cognism
        search endpoint to retrieve detailed information about the contact.

        Args:
            unique_id (str): The original reference of Salesforce ID.
            input_parameters (dict): The input filter parameters used to call Cognism API.
            fetch_size (int): The number of results to be retrieved per API call.
            page_cursor (str): The cursor used to paginate the API results, if empty goes to the first page.
            enrichment_type (str): The type of enrichment being performed.
            max_parallelism (int): An integer value containing the maximum number of parallel api calls.
            render_search_results (bool): If True, the search results will be included in the response.

        Returns:
            dict: A dictionary containing the API returned value.
        """

        return self.__search_data_wrapper(
            search_api_callback=self.__call_search_contacts_api,
            input_parameters=input_parameters,
            max_parallelism=max_parallelism,
            fetch_size=fetch_size,
            page_cursor=page_cursor,
            enrichment_type=enrichment_type,
            render_search_results=render_search_results
        )

    def redeem_contacts(
        self,
        cognism_ids: list[str],
        max_parallelism: int = 50,
        fetch_size: int = 5
    ) -> tuple[pd.DataFrame, pd.DataFrame]:
        """
        This function receives a list of salesforce account user ids
        and calls the cognism redeem endpoint to retrieve detailed
        information about salesforce contacts and leads.

        Args:
            cognism_ids (list[str]): A list of cognism ids to retrieve detailed information.
            max_parallelism (int): An integer value containing the maximum number of parallel api calls.
            fetch_size (int): API Redeem fetch size, this parameter will be used to slice the API requests.

        Returns:
            tuple[pd.DataFrame, pd.DataFrame]: df_redeem_data, df_redeem_failures
        """

        return self.__redeem_enriched_data_wrapper(
            redeem_api_callback=self.__call_redeem_contacts_api,
            input_parameters=cognism_ids,
            max_parallelism=max_parallelism,
            fetch_size=fetch_size
        )

    def redeem_accounts(
        self,
        cognism_ids: list[str],
        max_parallelism: int = 50,
        fetch_size: int = 10
    ) -> tuple[pd.DataFrame, pd.DataFrame]:
        """
        This function receives a list of salesforce account ids and
        calls the cognism redeem endpoint to retrieve detailed
        information about salesforce accounts.

        Args:
            cognism_ids (list[str]): A list of cognism ids to retrieve detailed information.
            max_parallelism (int): An integer value containing the maximum number of parallel api calls.
            fetch_size (int): API Redeem fetch size, this parameter will be used to slice the API requests.

        Returns:
            tuple[pd.DataFrame, pd.DataFrame]: df_redeem_data, df_redeem_failures
        """

        return self.__redeem_enriched_data_wrapper(
            redeem_api_callback=self.__call_redeem_accounts_api,
            input_parameters=cognism_ids,
            max_parallelism=max_parallelism,
            fetch_size=fetch_size
        )

    def enrich_contacts(
        self,
        objects_to_enrich: list[dict],
        max_parallelism: int = 50
    ) -> tuple[pd.DataFrame, pd.DataFrame]:
        """
        This function calls the Cognism contacts enrichment API and returns two Pandas
        Dataframes, one containing the API success responses and one containing the API
        failures.

        Args:
            objects_to_enrich (list[dict]): A list of dictionaries containing the keys UNIQUE_KEY as a unique ID
                                            and INPUT_PARAMETERS as the cognism API input parameters.
            max_parallelism (int): An integer value containing the maximum number of parallel api calls.

        Returns:
            tuple[pd.Dataframe]: df_enriched_data, df_enrichment_failures
        """

        return self.__enrich_data_wrapper(
            enrichment_api_callback=self.__call_enrich_contact_api,
            objects_to_enrich=objects_to_enrich,
            enrichment_type="CONTACT_ENRICHMENT",
            max_parallelism=max_parallelism
        )

    def enrich_accounts(
        self,
        objects_to_enrich: list[dict],
        max_parallelism: int = 50
    ) -> tuple[pd.DataFrame, pd.DataFrame]:
        """
        This function calls the Cognism accounts enrichment API and returns two Pandas
        Dataframes, one containing the API success responses and one containing the API
        failures.

        Args:
            objects_to_enrich (list[dict]): A list of dictionaries containing the keys UNIQUE_KEY as a unique ID
                                            and INPUT_PARAMETERS as the cognism API input parameters.
            max_parallelism (int): An integer value containing the maximum number of parallel api calls.

        Returns:
            tuple[pd.Dataframe]: df_enriched_data, df_enrichment_failures
        """

        return self.__enrich_data_wrapper(
            enrichment_api_callback=self.__call_enrich_account_api,
            objects_to_enrich=objects_to_enrich,
            enrichment_type="ACCOUNT_ENRICHMENT",
            max_parallelism=max_parallelism
        )

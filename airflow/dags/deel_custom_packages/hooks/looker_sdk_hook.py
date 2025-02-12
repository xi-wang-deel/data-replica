import os
import time
import attrs

import looker_sdk as looker

from looker_sdk.error import SDKError

from datetime import datetime, timezone
from typing import Any, Union

from airflow.hooks.base import BaseHook

from enum import Enum


class LookerDatasets(Enum):
    NONE = None
    ALL_DASHBOARDS = "all_dashboards"
    ALL_BOARDS = "all_boards"
    ALL_BOARD_SECTIONS = "all_board_sections"
    ALL_BOARD_ITEMS = "all_board_items"
    CONTENT_VALIDATION = "content_validation"
    DASHBOARD_ELEMENTS = "dashboard_elements"
    ALL_LOOKML_MODELS = "all_lookml_models"


class LookerSDKHook(BaseHook):
    """
    An Airflow hook responsible for handling Looker
    SDK calls, including data retrival and consistency
    to be consumed by Airflow Operators.
    """

    def __init__(
        self,
        looker_base_url: str,
        looker_credentials_client_id: str,
        looker_credentials_client_secret: str,
    ):
        self.looker_base_url = looker_base_url

        self.__looker_credentials_client_id = looker_credentials_client_id
        self.__looker_credentials_client_secret = looker_credentials_client_secret
        self.__looker_client = None

    def looker_sdk_initialize(self):
        """
        A method that sets the needed configurations to the Looker SDK.

        Returns:
            None
        """
        os.environ["LOOKERSDK_BASE_URL"] = self.looker_base_url
        os.environ["LOOKERSDK_VERIFY_SSL"] = "True"
        os.environ["LOOKERSDK_CLIENT_ID"] = self.__looker_credentials_client_id
        os.environ["LOOKERSDK_CLIENT_SECRET"] = self.__looker_credentials_client_secret

        self.__looker_client = looker.init40()

    def __serialize_content(
        self, instance: Any, field: Any, value: Any
    ) -> Union[str, Any]:
        """
        Serialize Looker data to JSON compatible values,
        this function is used as a callback to the attrs.asdict function.

        Args:
            instance (Any): The object instance containing the field to be serialized.
            field (Any): The field to have the values serialized.
            value (Any): The value to be serialized.
        """

        if isinstance(value, datetime):
            self.log.debug(
                f"Serializing the datetime result field {field} to datetime.isoformat"
            )
            return value.isoformat()

        self.log.debug(f"No serialization rule found for {field} returning raw value.")
        return value

    def __handle_sdk_request(
        self,
        looker_callback,
        timeout: int = 900,
        max_retries: int = 3,
        current_retry: int = 0,
        backoff: int = 30,
        backoff_factor: int = 1,
        **kwargs,
    ) -> dict:
        """
        A private method responsible for handling looker SDK interactions
        adding retries and formating the API outputs.

        Args:
            looker_callback: The looker SDK function to be called to retrived data.
            timeout (int): An integer value in seconds for looker API calls timeout.
            max_retries (int): Maxium number of API call retries in case of failure.
            current_retry (int): Current retry used by recursive call to check how many
                                 retries the API have already had.
            backoff (int): An integer value in seconds to wait between API call retries.
            backoff_factor (int): An integer value to increase the wait time between API calls
                                  to cover scenarios of temporary unavailability.

        Returns:
            dict: A dictionary containing looker SDK returns.
        """

        try:
            self.log.info(f"Calling looker SDK with timeout {timeout} seconds.")
            self.log.info(f"Calling looker SDK with kwargs {kwargs}.")
            response = looker_callback(transport_options={"timeout": timeout}, **kwargs)

            if isinstance(response, list):
                looker_data = [self.__parse_record(record) for record in response]
            else:
                looker_data = self.__parse_record(response)

            return looker_data

        except SDKError as error:
            if current_retry < max_retries:
                self.log.warning(
                    f"Error on calling looker API retying in {backoff*backoff_factor} seconds."
                    f"Details: {error.message}."
                )

                time.sleep(backoff * backoff_factor)

                return self.__handle_sdk_request(
                    looker_callback=looker_callback,
                    timeout=timeout,
                    max_retries=max_retries,
                    current_retry=current_retry + 1,
                    backoff=backoff,
                    backoff_factor=backoff_factor + 1,
                    **kwargs,
                )
            else:
                raise RuntimeError(
                    f"Looker SDK call has still failed after {current_retry} retries. Details: {error.message}."
                )

    def __parse_record(self, record: Any) -> dict:
        """
        Parse a looker data record to dictionary objects.

        Args:
            record (Any): A looker API record object.

        Returns:
            dict: A python dicionary containing the parsed records.
        """

        parsed_record = attrs.asdict(record, value_serializer=self.__serialize_content)

        parsed_record["inserted_at"] = datetime.now(timezone.utc).isoformat()

        return parsed_record

    def get_dashboards(self, timeout: int = 900) -> dict:
        """
        Retrived looker dashboards throgh the looker SDK method
        all_dashboards.

        Args:
            timeout (int): An integer value in seconds for looker API calls timeout.
        Returns:
            dict: A dictionary containing looker SDK response.
        """

        return self.__handle_sdk_request(
            looker_callback=self.__looker_client.all_dashboards, timeout=timeout
        )

    def get_dashboard_elements(self, dashboards: list[int], timeout: int = 900) -> dict:
        """
        Retrived looker dashboard elements throgh the looker SDK method
        search_dashboard_elements.

        Args:
            dashboards (list[str]): A list of dashboard ids to be used to query elements.
            timeout (int): An integer value in seconds for looker API calls timeout.
        Returns:
            dict: A dictionary containing looker SDK response.
        """

        return self.__handle_sdk_request(
            looker_callback=self.__looker_client.search_dashboard_elements,
            timeout=timeout,
            dashboard_id=dashboards,
        )

    def get_all_boards(self, timeout: int = 900, **kwargs) -> dict:
        """
        Retrived looker boards throgh the looker SDK method
        all_boards.

        Args:
            timeout (int): An integer value in seconds for looker API calls timeout.
        Returns:
            dict: A dictionary containing looker SDK response.
        """

        return self.__handle_sdk_request(
            looker_callback=self.__looker_client.all_boards,
            timeout=timeout,
            **kwargs,
        )

    def get_all_board_sections(self, timeout: int = 900, **kwargs) -> dict:
        """
        Retrieves looker board secxtions through the looker SDK method
        all_board_sections.

        Args:
            timeout (int): An integer value in seconds for looker API calls timeout.
        Returns:
            dict: A dictionary containing looker SDK response.
        """

        return self.__handle_sdk_request(
            looker_callback=self.__looker_client.all_board_sections,
            timeout=timeout,
            **kwargs,
        )

    def get_all_board_items(self, timeout: int = 900, **kwargs) -> dict:
        """
        Retrived looker board items throgh the looker SDK method
        all_board_items.

        Args:
            timeout (int): An integer value in seconds for looker API calls timeout.
        Returns:
            dict: A dictionary containing looker SDK response.
        """

        return self.__handle_sdk_request(
            looker_callback=self.__looker_client.all_board_items,
            timeout=timeout,
            **kwargs,
        )

    def get_content_validation(self, timeout: int = 900) -> dict:
        """
        Retrived looker content validation data throgh the looker SDK method
        content_validation.

        Args:
            timeout (int): An integer value in seconds for looker API calls timeout.
        Returns:
            dict: A dictionary containing looker SDK response.
        """

        return self.__handle_sdk_request(
            looker_callback=self.__looker_client.content_validation, timeout=timeout
        )

    def get_lookml_models(
        self, fields: list[str] = ["name", "explores"], timeout: int = 900
    ) -> dict:
        """
        Retrived looker content validation data throgh the looker SDK method
        all_lookml_models.

        Args:
            fields: list[str]: A list of fields retrived from looker SDK call.
            timeout (int): An integer value in seconds for looker API calls timeout.
        Returns:
            dict: A dictionary containing looker SDK response.
        """

        return self.__handle_sdk_request(
            looker_callback=self.__looker_client.all_lookml_models,
            timeout=timeout,
            fields=",".join(fields),
        )

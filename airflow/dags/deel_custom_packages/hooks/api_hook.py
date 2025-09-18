from airflow.hooks.base import BaseHook
from datetime import datetime
from deel_custom_packages.utils.api_utils import log_api_metadata, resolve_nested_key
from requests.auth import AuthBase
from requests.exceptions import RequestException
import inspect
import itertools
import json
import requests
import time
import logging

log = logging.getLogger("airflow.task")


class BaseApiHook(BaseHook):
    """
        This class should be inherited by all API hooks. It provides the following functionalities:
        - Handles all API requests, including retries, backoff, and error handling.
        - Logs metadata for API requests in Snowflake.

        Attributes:
            host (str): The base URL for the API.
            auth (AuthBase | tuple | None): Authentication credentials for the API.
            headers (dict | None): Headers to include in the API requests.
            max_retries (int): Maximum number of retries for failed requests.
            backoff_factor (int): Factor by which the backoff time increases after each retry.
            session (requests.Session): Session object to manage and persist settings across requests.
            kwargs (dict): Additional keyword arguments.

        Methods:
            _request_with_retries(method, url, data_keypath=None, output_type="json", **kwargs):
                Makes an API request with retries and backoff.
            request_handler(http_method, endpoint, data_keypath=None, output_type="json", **kwargs):
                Handles the API request by constructing the URL and calling the request method.
            get(endpoint, data_keypath, output_type="json", **kwargs):
                Makes a GET request to the specified endpoint.
            post(endpoint, data_keypath, output_type="json", **kwargs):
                Makes a POST request to the specified endpoint.
            put(endpoint, data_keypath, output_type="json", **kwargs):
                Makes a PUT request to the specified endpoint.
            delete(endpoint, data_keypath, output_type="json", **kwargs):
                Makes a DELETE request to the specified endpoint.
    """
    def __init__(
        self,
        host: str,
        auth: AuthBase | tuple | None = None,
        headers: dict | None = None,
        max_retries: int = 3,
        backoff_factor: int = 2,
        wait_time: int = None,
        generate_api_logs: bool = True,
        **kwargs
    ):
        self.host = host
        self.auth = auth
        self.headers = headers
        self.max_retries = max_retries
        self.backoff_factor = backoff_factor
        self.wait_time = wait_time
        self.generate_api_logs = generate_api_logs
        self.session = requests.Session()
        self.kwargs = kwargs

    def _request_with_retries(
        self, method: str, url: str, data_keypath: str = None, output_type: str = "json", **kwargs
    ):
        retries = 0
        backoff = 1
        while retries < self.max_retries:
            try:
                log.info(f"Attempt {retries + 1}/{self.max_retries} Making {method.upper()} request to {url} with params {kwargs.get('params')}")  # noqa: E501
                request_started_at = datetime.now()
                request_params = inspect.signature(self.session.request).parameters
                request_kwargs = {k: v for k, v in kwargs.items() if k in request_params}
                response = self.session.request(method, url, auth=self.auth, headers=self.headers, **request_kwargs)
                request_ended_at = datetime.now()

                if output_type == "json":
                    try:
                        json_response = response.json()
                        data = resolve_nested_key(json_response, data_keypath)
                        if kwargs.get("actual_data_keypath"):
                            actual_data = resolve_nested_key(json_response, kwargs.get("actual_data_keypath"))
                            num_rows = len(actual_data) if actual_data else 0
                        else:
                            num_rows = len(data) if data else 0
                    except json.decoder.JSONDecodeError:
                        log.error(f"Failed to parse JSON response: {response.text}")
                        data = None
                        num_rows = 0
                elif output_type == "text":
                    data, data_copy = itertools.tee(response.iter_lines(decode_unicode=True))
                    num_rows = sum(1 for _ in data_copy)

                else:
                    raise AttributeError(f"Unsupported output type '{output_type}'")

                if self.generate_api_logs:
                    log_api_metadata(
                        dag_id=self.kwargs['dag'].dag_id,
                        task_id=self.kwargs['task_instance'].task_id,
                        request_method=method,
                        operator=self.__class__.__name__,
                        url=url,
                        rows_retrieved=num_rows if response.status_code == 200 else 0,
                        request_started_at=request_started_at,
                        request_ended_at=request_ended_at,
                        status_code=response.status_code,
                        error_message=response.text if response.status_code != 200 else None,
                        parameters=kwargs.get("params"),
                    )

                if kwargs.get("skip_if_error") and response.status_code != 200:
                    log.warning(f"Skipping request due to error: {response.text}")
                    return None

                response.raise_for_status()

                return data

            except RequestException as e:
                retries += 1
                if retries == self.max_retries:
                    log.error(f"Request failed after {self.max_retries} attempts: {e}")
                    raise
                else:
                    log.warning(
                        f"Attempt {retries} failed: {e}. Retrying in {self.wait_time} seconds..."
                    )
                    if self.wait_time:
                        time.sleep(self.wait_time)
                    else:
                        time.sleep(backoff)
                        backoff *= self.backoff_factor

    def request_handler(
        self,
        http_method: str,
        endpoint: str,
        data_keypath: str = None,
        output_type: str = "json",
        is_full_url: bool = False,
        **kwargs
    ):
        http_method = http_method.lower()
        if is_full_url:
            # useful for APIs that return the full url to the resources we need
            url = endpoint
        else:
            url = f"{self.host.strip('/')}/{endpoint.strip('/')}"
        if http_method not in ["get", "post", "put", "delete", "patch"]:
            raise AttributeError(f"Unsupported HTTP method '{http_method}'")

        return self._request_with_retries(
            method=http_method, url=url, data_keypath=data_keypath, output_type=output_type, **kwargs
        )

    def get(self, endpoint: str, data_keypath: str = None, output_type="json", is_full_url: bool = False, **kwargs):
        return self.request_handler(
            "get",
            endpoint=endpoint,
            data_keypath=data_keypath,
            output_type=output_type,
            is_full_url=is_full_url,
            **kwargs
        )

    def post(self, endpoint: str, data_keypath: str = None, output_type="json", is_full_url: bool = False, **kwargs):
        return self.request_handler(
            "post",
            endpoint=endpoint,
            data_keypath=data_keypath,
            output_type=output_type,
            is_full_url=is_full_url,
            **kwargs
        )

    def put(self, endpoint: str, data_keypath: str = None, output_type="json", is_full_url: bool = False, **kwargs):
        return self.request_handler(
            "put",
            endpoint=endpoint,
            data_keypath=data_keypath,
            output_type=output_type,
            is_full_url=is_full_url,
            **kwargs
        )

    def delete(self, endpoint: str, data_keypath: str = None, output_type="json", is_full_url: bool = False, **kwargs):
        return self.request_handler(
            "delete",
            endpoint=endpoint,
            data_keypath=data_keypath,
            output_type=output_type,
            is_full_url=is_full_url,
            **kwargs
        )

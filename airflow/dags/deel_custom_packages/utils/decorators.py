"""
All custom deel decorators.
"""

import aiohttp
import time
from deel_custom_packages.utils.airflow_utils import log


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


def retry(retries=3, delay=3):
    """Decorator for retrying API calls"""

    def decorator(func):

        def wrapper(*args, **kwargs):
            attempts = 0
            error = ""
            while attempts < retries:
                try:
                    return func(*args, **kwargs)
                except Exception as e:
                    log.info(f"Retry Attempt {attempts + 1} FAILED!")
                    log.error(e)
                    error = e
                    time.sleep(delay)
                    attempts += 1
            raise (error)

        return wrapper

    return decorator

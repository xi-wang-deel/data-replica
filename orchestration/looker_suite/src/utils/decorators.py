import functools
import requests
from ..utils.formatters import get_logger

logger = get_logger()


def handle_api_errors(func):
    @functools.wraps(func)
    def wrapper(*args, **kwargs):
        try:
            resp = func(*args, **kwargs)
            resp.raise_for_status()
            return resp
        except requests.HTTPError as e:
            if e.response.status_code != 404:  # To avoid to print error when not on Dev Mode
                logger.error(f"HTTP error: {e.response.status_code} - {e.response.text}")
            raise
        except requests.RequestException as e:
            logger.error(f"Request failed: {e}")
            raise
    return wrapper


def ensure_dev_mode(method):
    """Decorator to ensure developer mode is active before making API calls."""
    @functools.wraps(method)
    def wrapper(self, *args, **kwargs):
        try:
            return method(self, *args, **kwargs)
        except requests.HTTPError as e:
            if e.response.status_code == 404:
                logger.info("Not in development mode. Switching to 'dev' mode ...")
                self.client.enter_developer_mode().raise_for_status()
                return method(self, *args, **kwargs)
            raise
    return wrapper

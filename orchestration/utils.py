import requests
import logging
from requests.adapters import HTTPAdapter
from urllib3.util import Retry

logging.basicConfig(level=logging.INFO, format='%(asctime)s %(name)s %(levelname)s:%(message)s')
log = logging.getLogger(__name__)


def make_request(url: str, headers: dict=None) -> requests.models.Response:
    session = requests.Session()
    retry = Retry(
        total=3,
        status_forcelist=[429, 500, 502, 503, 504],
        method_whitelist=["HEAD", "GET", "OPTIONS"]
    )
    
    adapter = HTTPAdapter(max_retries=retry)

    if headers: session.headers.update(headers)
    session.mount('http://', adapter)
    session.mount('https://', adapter)

    try:
        response = session.get(url, timeout=5)
    except Exception as e:
        log.error('Requests failed.. ', e.__class__.__name__)
        raise

    return response
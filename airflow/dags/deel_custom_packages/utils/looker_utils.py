import os
import logging
import looker_sdk
from deel_custom_packages.utils.aws_utils import Secrets


class DeelLooker:
    logging.basicConfig(level=logging.INFO)

    def __init__(self, func: str = None, func_kwargs: dict = None):
        self.func = func
        self.func_kwargs = func_kwargs

    def _authenticate(self):
        os.environ["LOOKERSDK_BASE_URL"] = Secrets.get_secret("LOOKER_BASE_URL")
        os.environ["LOOKERSDK_VERIFY_SSL"] = "True"
        os.environ["LOOKERSDK_CLIENT_ID"] = Secrets.get_secret("AIRFLOW_LOOKER_CLIENT_ID")
        os.environ["LOOKERSDK_CLIENT_SECRET"] = Secrets.get_secret(
            "AIRFLOW_LOOKER_CLIENT_SECRET"
        )
        return looker_sdk.init40()

    def make_request(self):
        sdk = self._authenticate()
        output_func = getattr(sdk, self.func)
        return output_func(**self.func_kwargs)

    def transform(self):
        raise NotImplementedError

    def load(self):
        raise NotImplementedError

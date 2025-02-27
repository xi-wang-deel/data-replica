from deel_custom_packages.hooks.api_hook import BaseApiHook
from deel_custom_packages.utils.aws_utils import Secrets


class StripeHook(BaseApiHook):
    """
    StripeHook is a custom hook that interacts with the Stripe API.
    Attributes:
        host (str): The base URL for the Stripe API.
        token (str): The API token for authenticating requests.
        headers (dict): The headers used for the API requests, including the authorization token.
    Methods:
        __init__(*args, **kwargs): Initializes the StripeHook with the specified arguments and keyword arguments.
    """
    host = "https://api.stripe.com/"

    def __init__(self, *args, **kwargs):

        super().__init__(
            host=self.host,
            headers={
                "authorization": f"Bearer {Secrets.get_secret('STRIPE_API_KEY')}",
                "Content-Type": "application/x-www-form-urlencoded"
            },
            *args,
            **kwargs
        )

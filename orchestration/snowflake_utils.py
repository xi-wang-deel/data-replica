import os

import snowflake.connector
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.backends import default_backend


SNOWFLAKE_ACCOUNT = os.environ['SNOWFLAKE_DRONE_USER']
DRONE_USER = os.environ['SNOWFLAKE_DRONE_USER']
DRONE_PRIVATE_KEY = os.environ['SNOWFLAKE_DRONE_USER_PRIVATE_KEY']
DRONE_PASS_PHRASE = os.environ['SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE']


def snowflake_connection():
    """
    Create a connection to Snowflake
    """
    p_key= serialization.load_pem_private_key(
        DRONE_PRIVATE_KEY.encode(),
        password=DRONE_PASS_PHRASE.encode(),
        backend=default_backend()
    )

    pkb = p_key.private_bytes(
        encoding=serialization.Encoding.DER,
        format=serialization.PrivateFormat.PKCS8,
        encryption_algorithm=serialization.NoEncryption())


    return snowflake.connector.connect(
                user=DRONE_USER,
                account=SNOWFLAKE_ACCOUNT,
                private_key=pkb
            )


import snowflake.connector
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.backends import default_backend

from secrets import(
    SNOWFLAKE_ACCOUNT,
    SNOWFLAKE_DRONE_USER,
    SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PATH,
    SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE
)


def snowflake_connection():
    """
    Create a connection to Snowflake
    """
    with open(SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PATH, "rb") as key:
        p_key= serialization.load_pem_private_key(
            key.read(),
            password=SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE.encode(),
            backend=default_backend()
        )

    pkb = p_key.private_bytes(
        encoding=serialization.Encoding.DER,
        format=serialization.PrivateFormat.PKCS8,
        encryption_algorithm=serialization.NoEncryption())


    return snowflake.connector.connect(
                user=SNOWFLAKE_DRONE_USER,
                account=SNOWFLAKE_ACCOUNT,
                private_key=pkb
            )


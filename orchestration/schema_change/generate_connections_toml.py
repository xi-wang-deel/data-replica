import os
import toml
from orchestration.utils.secrets import (
    SNOWFLAKE_ACCOUNT,
    SNOWFLAKE_DRONE_USER,
    SNOWFLAKE_DRONE_USER_PRIVATE_KEY,
    SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE,
)


def create_connections_toml(
    sf_role="LOADER", sf_warehouse="LOADING", sf_database="RAW"
):
    """
    Generate a connections.toml file for Snowflake authentication.
    """

    key_path = "snowflake_schema_change.p8"

    with open(key_path, "w") as key_file:
        key_file.write(SNOWFLAKE_DRONE_USER_PRIVATE_KEY)

    # Define the connection details
    connections = {
        "snowflake": {
            "account": SNOWFLAKE_ACCOUNT,
            "user": SNOWFLAKE_DRONE_USER,
            "role": sf_role,
            "warehouse": sf_warehouse,
            "database": sf_database,
            "private_key_file": key_path,
            "private_key_file_pwd": SNOWFLAKE_DRONE_USER_PRIVATE_KEY_PASSPHRASE,
        }
    }

    print("Generated connections:", connections)

    # Write the connections.toml file
    toml_file_path = "connections.toml"
    with open(toml_file_path, "w") as toml_file:
        toml.dump(connections, toml_file)

    with open(toml_file_path, "r") as toml_file:
        content = toml_file.read()
        print("connections.toml content:")
        print(content)

    print(
        f"connections.toml file has been created at {os.path.abspath(toml_file_path)}"
    )


if __name__ == "__main__":
    create_connections_toml()

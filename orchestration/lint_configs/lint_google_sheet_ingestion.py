from enum import Enum
from jsonschema import Draft7Validator
from orchestration.utils.gsheet_utils import GoogleSheetClient
from orchestration.utils.github_utils import get_pr_file_changes
from typing import Any, Dict, List
import logging
import os
import sys
import yaml

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(name)s %(levelname)s: %(message)s")


def define_schema() -> Dict[str, Any]:
    """
    Define and return a JSON schema for validating the send_dynamic_sftp configuration.
    """
    return {
        "type": "array",
        "items": {
            "type": "object",
            "properties": {
                "table_name": {"type": "string"},
                "sheet_url": {"type": "string"},
                "named_range": {"type": "string"},
                "schedule": {"type": "string"},
                "owner": {"type": "string"},
            },
            "required": [
                "table_name",
                "sheet_url",
                "named_range",
                "schedule",
                "owner",
            ],
            "additionalProperties": False,
        },
    }


def get_config_yaml(file_path: str) -> Any:
    """
    Load the YAML configuration file.
    """
    with open(file_path, "r") as file:
        logging.info(f"Loading YAML configuration from {file_path}")
        return yaml.safe_load(file)


def check_unique_names(configs: List[Dict[str, str]]) -> bool:
    """
    Ensure that each configuration has a unique name.
    """
    names = set()
    for config in configs:
        if config["table_name"] in names:
            logging.error(f"Duplicate name found: {config['table_name']}")
            return False
        names.add(config["table_name"])
    return True


def validate_configs(configs: List[Dict[str, str]], schema: Dict[str, Any]) -> bool:
    """
    Validate the configurations against the schema.
    """
    validator = Draft7Validator(schema)
    errors = list(validator.iter_errors(configs))
    if errors:
        for error in errors:
            logging.error(f"Validation error: {error.message}")
        return False
    logging.info("Configuration validation successful.")
    return True


def get_added_tables(file_path: str) -> List[str]:
    """
    Get all added configurations
    """
    added_lines = [file["added_lines"] for file in get_pr_file_changes() if file["file_path"] == file_path][0]
    added_configs = []
    for line in added_lines:
        if line.startswith("- table_name:"):
            added_configs.append(line.split(":")[-1].strip())

    return added_configs


def test_connections(configs: List[Dict[str, str]]):
    service_account_info = {
        "type": os.environ.get("DATA_PROD_DOPPLER_GOOGLE_SHEET_SERVICE_ACCOUNT_TYPE"),
        "project_id": os.environ.get("DATA_PROD_DOPPLER_GOOGLE_SHEET_SERVICE_ACCOUNT_PROJECT_ID"),
        "private_key_id": os.environ.get("DATA_PROD_DOPPLER_GOOGLE_SHEET_SERVICE_ACCOUNT_PRIVATE_KEY_ID"),
        "private_key": os.environ.get("DATA_PROD_DOPPLER_GOOGLE_SHEET_SERVICE_ACCOUNT_PRIVATE_KEY"),
        "client_email": os.environ.get("DATA_PROD_DOPPLER_GOOGLE_SHEET_SERVICE_ACCOUNT_CLIENT_EMAIL"),
        "client_id": os.environ.get("DATA_PROD_DOPPLER_GOOGLE_SHEET_SERVICE_ACCOUNT_CLIENT_ID"),
        "auth_uri": os.environ.get("DATA_PROD_DOPPLER_GOOGLE_SHEET_SERVICE_ACCOUNT_AUTH_URI"),
        "token_uri": os.environ.get("DATA_PROD_DOPPLER_GOOGLE_SHEET_SERVICE_ACCOUNT_TOKEN_URI"),
        "auth_provider_x509_cert_url": os.environ.get("DATA_PROD_DOPPLER_GOOGLE_SHEET_SERVICE_ACCOUNT_AUTH_PROVIDER_X509_CERT_URL"),  # noqa: E501
        "client_x509_cert_url": os.environ.get("DATA_PROD_DOPPLER_GOOGLE_SHEET_SERVICE_ACCOUNT_CLIENT_X509_CERT_URL"),
        "universe_domain": os.environ.get("DATA_PROD_DOPPLER_GOOGLE_SHEET_SERVICE_ACCOUNT_UNIVERSE_DOMAIN"),
    }
    failed_worksheet_id_check = 0
    failed_named_range_check = 0
    for config in configs:
        logging.info(f"Testing connection for {config['table_name']}...")
        try:
            sheet_url = config["sheet_url"]
            named_range = config["named_range"]
            gsheet_client = GoogleSheetClient(
                service_account_info=service_account_info,
            )
            gsheet_client.connect()
            check_worksheet_id = gsheet_client.check_worksheet_id_in_url(sheet_url=sheet_url) or False
            check_named_range = gsheet_client.named_range_exists(sheet_url=sheet_url, named_range=named_range) or False
            if not check_worksheet_id:
                failed_worksheet_id_check += 1
            if not check_named_range:
                failed_named_range_check += 1

        except Exception as e:
            logging.error(f"Failed to connect to {config['table_name']}: {e}")

    if failed_worksheet_id_check == 0 and failed_named_range_check == 0:
        logging.info("All connections tested successfully.")
        return True
    else:
        logging.error("Failed to connect to one or more tables.")
        return False


def test_schedules(configs: List[Dict[str, str]]):
    class Schedules(Enum):
        MINUTES_15 = "*/15 * * * *"
        MINUTES_30 = "*/30 * * * *"
        HOURS_01 = "0 * * * *"
        HOURS_02 = "0 */2 * * *"
        HOURS_03 = "0 */3 * * *"
        HOURS_06 = "0 */6 * * *"
        HOURS_12 = "0 */12 * * *"
        DAYS_01 = "0 0 * * *"

    results = []
    for config in configs:
        logging.info(f"Testing schedule for {config['table_name']}...")
        try:
            schedule = Schedules[config["schedule"]].value
            logging.info(f"Schedule for {config['table_name']} is {schedule}")
        except Exception as e:
            logging.error(f"Failed to map schedule to {config['table_name']}: {e}")
            results.append(config["table_name"])

    if results:
        logging.error(f"Failed to map schedule to the following tables: {', '.join(results)}")
        return False
    logging.info("All schedules tested successfully.")
    return True


def main():
    # Path to the YAML file
    file_path = "airflow/dags/applications/read_google_sheets/config.yaml"

    # Load the configuration and schema
    configs = get_config_yaml(file_path)
    added_tables = get_added_tables(file_path)
    added_configs = [config for config in configs if config["table_name"] in added_tables]
    schema = define_schema()

    # Validate schema and unique names
    is_valid_schema = validate_configs(added_configs, schema)
    has_unique_names = check_unique_names(added_configs)
    has_valid_connections = test_connections(added_configs)
    has_valid_schedules = test_schedules(added_configs)

    # Exit with error code if validation fails
    if not is_valid_schema or not has_unique_names or not has_valid_connections or not has_valid_schedules:
        sys.exit(1)


if __name__ == "__main__":
    main()

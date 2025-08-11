import logging
import sys
from typing import Any, Dict, List
from jsonschema import Draft7Validator
import yaml
from orchestration.utils.linting_utils import validate_cron_schedule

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
                "name": {"type": "string"},
                "owner": {"type": "string"},
                "schedule_interval": {"type": "string"},
                "secret": {"type": "string"},
                "schema": {"type": "string"},
                "table": {"type": "string"},
                "sftp_folder_name": {"type": "string"},
                "file_prefix": {"type": "string"},
                "description": {"type": "string"},
                "client_type": {"type": "string"},
                "append_date": {"type": "boolean"},
                "date_format": {"type": "string"},
                "data_filters": {"type": "array"},
                "file_delimeter": {"type": "string"},
                "encrypt_data": {"type": "boolean"},
                "exclude_columns": {"type": "array"},
                "dbt_command": {"type": "string"},
                "sftp_include_date_folder": {"type": "boolean"},
            },
            "required": [
                "name",
                "owner",
                "schedule_interval",
                "secret",
                "schema",
                "table",
                "sftp_folder_name",
                "file_prefix",
                "description",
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
        if config["name"] in names:
            logging.error(f"Duplicate name found: {config['name']}")
            return False
        names.add(config["name"])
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


def main():
    # Path to the YAML file
    file_path = "airflow/dags/send/send_dynamic_sftp/config.yaml"

    # Load the configuration and schema
    configs = get_config_yaml(file_path)
    schema = define_schema()

    combined_check = [
        validate_configs(configs, schema),
        check_unique_names(configs),
        validate_cron_schedule(configs),
    ]

    # Exit with error code if validation fails
    if not all(combined_check):
        sys.exit(1)


if __name__ == "__main__":
    main()

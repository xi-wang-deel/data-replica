import logging
import os
import sys
from pathlib import Path
from typing import Any, Collection, Dict, List
from typing_extensions import TypeAlias

import yaml
from jsonschema import Draft7Validator

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s %(name)s %(levelname)s: %(message)s"
)

JsonType: TypeAlias = Dict[str, Collection[str]]


def define_schema() -> JsonType:
    """
    Defining and returning a JSON schema for validating the structure of alert configuration data
    """
    return {
        "type": "array",
        "items": {
            "type": "object",
            "properties": {
                "name": {"type": "string"},
                "owner": {"type": "string"},
                "type": {"type": "string"},
                "schedule_interval": {"type": "string"},
                "channel": {"type": "string"},
                "message": {"type": "string"},
                "query_path": {"type": "string"},
                "model": {"type": "string"},
                "dbt_command": {"type": "string"},
                "slack_users_column": {"type": "string"},
                "slack_users_column_type": {"type": "string"},
            },
            "required": [
                "name",
                "owner",
                "type",
                "schedule_interval",
                "channel",
                "message",
            ],
            "additionalProperties": False,
        },
    }


def get_script_directory() -> Path:
    """
    Fetching the path to the alert configuration YAML file
    """
    script_directory = Path(os.environ.get("GITHUB_WORKSPACE"))
    relative_path_to_yaml = Path("airflow/dags/notifications/slack_alerts_config.yaml")
    yaml_path = script_directory / relative_path_to_yaml
    return yaml_path


def get_config_yaml(yaml_path: Path) -> Any:
    """
    Reading in the alert configuration data from the YAML file
    """
    with Path.open(yaml_path, "r") as file:
        logging.info(f"loading {yaml_path}")
        alert_configs = yaml.safe_load(file)
    return alert_configs


def check_unique_name(alert_configs: List[Dict[str, str]]):
    names = set()
    for alert in alert_configs:
        if alert["name"] in names:
            logging.info(f"The alert name {alert['name']} already exists. Alert name has to be unique.")
            return False
        else:
            names.add(alert["name"])
    return True


def check_dag_owner(alert_configs: List[Dict[str, str]]):
    def get_owner(owner_name) -> str:
        """
        Get a DAG owner full name and team
        """
        for group in dag_owners["groups"]:
            if group["name"] == owner_name:
                return group["owner"]["name"]

        raise KeyError(f"The name {owner_name} not found in dbt/models/groups.yml")

    owners_file = "dbt/models/groups.yml"
    with open(owners_file) as file:
        dag_owners = yaml.safe_load(file)

    invalid_owners = set()
    for alert in alert_configs:
        try:
            get_owner(alert["owner"])
        except KeyError:
            invalid_owners.add(alert["owner"])
    if invalid_owners:
        logging.info(f"The following DAG owners are invalid. Ensure they exists in dbt/groups.yml: {invalid_owners}")
        return False
    return True


def validate_alert_configs(
    alert_configs: List[Dict[str, str]], schema: JsonType
) -> bool:
    """
    Validating the alert configuration data against the JSON schema
    """
    validator = Draft7Validator(schema)
    # collecting errors to avoid early return
    errors = tuple(validator.iter_errors(instance=alert_configs))

    if errors:
        for error in errors:
            logging.error(f"Validation error: {error.message}")
        # error(s) found
        return False
    else:
        logging.info("Validation successful")
        # no error found
        return True


def check_model_and_query_path(alert_configs: List[Dict[str, str]]):
    for alert in alert_configs:
        if alert.get("model") and alert.get("query_path"):
            logging.error("""
                We only need model going forward, which is already defined in the alert configuration.
                Please remove query_path from the alert configuration.
            """)

    return True


def main() -> None:
    yaml_path = get_script_directory()
    alert_configs = get_config_yaml(yaml_path)
    schema = define_schema()
    valid = validate_alert_configs(alert_configs, schema)
    valid_alert_name = check_unique_name(alert_configs)
    valid_owner = check_dag_owner(alert_configs)
    valid_model_query = check_model_and_query_path(alert_configs)
    if not valid or not valid_alert_name or not valid_owner or not valid_model_query:
        sys.exit(1)


if __name__ == "__main__":
    main()

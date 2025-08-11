import logging
import os
import sys
from pathlib import Path
from typing import Any, Collection, Dict, List
from typing_extensions import TypeAlias
import subprocess
import yaml
from jsonschema import Draft7Validator
from orchestration.utils.linting_utils import validate_cron_schedule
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
                "schedule_datasets": {"type": "array"},
                "channel": {"type": "string"},
                "message": {"type": "string"},
                "model": {"type": "string"},
                "dbt_command": {"type": "string"},
                "slack_users_column": {"type": "string"},
                "slack_users_column_type": {"type": "string"},
            },
            "required": [
                "name",
                "owner",
                "type",
                "channel",
                "message",
                "model",
            ],
            "oneOf": [
                {
                    "required": [
                        "schedule_interval"
                    ]
                },
                {
                    "required": [
                        "schedule_datasets"
                    ]
                }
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
        alert_configs: List[Dict[str, str]], schema: JsonType) -> bool:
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


def validate_yml_model_attributes(alert_configs: List[Dict[str, str]]) -> bool:
    """
    Validates that the `model` attribute in each alert configuration exists as a valid dbt model.

    This function checks if the `model` attribute specified in each alert configuration is present
    in the `dbt/models/outbound_integrations/slack_alerts` directory. It uses a shell command to list
    all SQL files in the directory, extracts their base names (without the `.sql` extension), and
    compares them against the `model` attributes in the alert configurations.

    Args:
        alert_configs (List[Dict[str, str]]): A list of alert configuration dictionaries.

    Returns:
        bool: True if all `model` attributes are valid dbt models, False otherwise.
    """
    slack_alerts_models_path = "dbt/models/outbound_integrations/slack_alerts"
    cmd = f"find {slack_alerts_models_path} -type f -name '*.sql' | sed 's|.*/||;s|\\.sql$||'"
    result = subprocess.run(cmd, shell=True, capture_output=True, text=True)
    slack_alert_models = result.stdout.strip().split("\n") if result.stdout else []
    for alert in alert_configs:
        if alert["model"] not in slack_alert_models:
            logging.info(f"`{alert['model']}` is not a valid dbt model in `outbound_integrations/slack_alerts` folder")
            return False
    return True


def main() -> None:
    yaml_path = get_script_directory()
    alert_configs = get_config_yaml(yaml_path)
    schema = define_schema()
    combined_check = [
        validate_alert_configs(alert_configs, schema),
        check_unique_name(alert_configs),
        check_dag_owner(alert_configs),
        validate_yml_model_attributes(alert_configs),
        validate_cron_schedule(alert_configs),
    ]
    if not all(combined_check):
        sys.exit(1)


if __name__ == "__main__":
    main()

import sys
from typing import Collection, Dict
from typing_extensions import TypeAlias
from orchestration.utils.config_lint import get_config_yaml, get_script_directory, validate_configs
from orchestration.utils.linting_utils import validate_cron_schedule


JsonType: TypeAlias = Dict[str, Collection[str]]

relative_path = 'airflow/dags/dbt_dags/dbt_dynamic_dags/config.yaml'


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
                "schedule_interval": {"type": "string"},
                "dbt_models_tags": {"type": "string"},
                "description": {"type": "string"},
                "sla_time_minutes": {"type": "integer"},
                "connector_id": {"type": "string"},
                "custom_dbt_command": {"type": "string"},
                "start_date": {"type": "string"},
                "fivetran_timeout": {"type": "integer"},
                "fivetran_deferrable": {"type": "boolean"},
                "dataset": {"type": "array", "items": {"type": "string"}},
            },
            "required": [
                "name",
                "owner",
                "schedule_interval",
                "dbt_models_tags",
                "description",
            ],
            "additionalProperties": False,
        },
    }


def main() -> None:
    yaml_path = get_script_directory(relative_path=relative_path)
    configs = get_config_yaml(yaml_path)
    combined_check = [
        validate_configs(configs, define_schema()),
        validate_cron_schedule(configs),
    ]
    if not all(combined_check):
        sys.exit(1)


if __name__ == "__main__":
    main()

import logging
import os
from pathlib import Path
from typing import Any, Collection, Dict, List
from typing_extensions import TypeAlias

import yaml
from jsonschema import Draft7Validator

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s %(name)s %(levelname)s: %(message)s"
)

JsonType: TypeAlias = Dict[str, Collection[str]]


def get_script_directory(relative_path: str = None) -> Path:
    """
    Fetching the path to the configuration YAML file
    """
    script_directory = Path(os.environ.get("GITHUB_WORKSPACE"))
    relative_path_to_yaml = Path(relative_path)
    yaml_path = script_directory / relative_path_to_yaml
    return yaml_path


def get_config_yaml(yaml_path: Path) -> Any:
    """
    Reading in the configuration data from the YAML file
    """
    with Path.open(yaml_path, "r") as file:
        logging.info(f"loading {yaml_path}")
        configs = yaml.safe_load(file)
    return configs


def validate_configs(
    configs: List[Dict[str, str]], schema: JsonType
) -> bool:
    """
    Validating the configuration data against the JSON schema
    """
    validator = Draft7Validator(schema)
    # collecting errors to avoid early return
    errors = tuple(validator.iter_errors(instance=configs))

    if errors:
        for error in errors:
            logging.error(f"Validation error: {error.message}")
        # error(s) found
        return False
    else:
        logging.info("Validation successful")
        # no error found
        return True

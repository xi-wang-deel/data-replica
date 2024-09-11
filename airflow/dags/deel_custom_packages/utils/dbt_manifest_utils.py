import json
import os
from typing import Dict, Any, Optional
from dbt_manifest_data_model import Manifest
import logging

# Set up logging
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
logger = logging.getLogger(__name__)


def load_dbt_manifest(manifest_path: Optional[str] = None) -> Dict[str, Any]:
    """
    Load the dbt manifest file.

    Args:
    manifest_path (str, optional): Path to the manifest.json file.
                                   If not provided, it will try to find it in the default location.

    Returns:
    dict: The loaded manifest as a dictionary.

    Raises:
    FileNotFoundError: If the manifest file cannot be found.
    json.JSONDecodeError: If the manifest file is not valid JSON.
    """
    if manifest_path is None:
        # Try to find the manifest in the default dbt location
        default_paths = [
            "target/manifest.json",
            "dbt_packages/target/manifest.json",
            os.path.expanduser("~/.dbt/target/manifest.json")
        ]
        for path in default_paths:
            if os.path.exists(path):
                manifest_path = path
                break
        else:
            raise FileNotFoundError("Could not find manifest.json in default locations.")

    logger.info(f"Attempting to load dbt manifest from: {manifest_path}")

    try:
        with open(manifest_path, 'r') as file:
            manifest = json.load(file)
        logger.info("Successfully loaded dbt manifest")
        return manifest
    except FileNotFoundError:
        logger.error(f"Manifest file not found at {manifest_path}")
        raise
    except json.JSONDecodeError as e:
        logger.error(f"Error decoding JSON from manifest file: {str(e)}")
        raise
    except Exception as e:
        logger.error(f"Unexpected error loading manifest: {str(e)}")
        raise


def validate_manifest(json_file_path: str) -> Dict[str, Any]:
    logger.info(f"Starting validation of manifest from {json_file_path}")

    # Read the JSON file
    try:
        manifest = load_dbt_manifest(json_file_path)
        # Use the manifest data here
    except Exception as e:
        print(f"Error loading manifest: {str(e)}")

    # Attempt to parse the JSON data into a Manifest object
    try:
        Manifest.model_validate(manifest)
        logger.info("Successfully validated manifest")

    except Exception as e:
        logger.error(f"Failed to validate or parse manifest: {str(e)}")
        return {"valid": False, "error": str(e)}

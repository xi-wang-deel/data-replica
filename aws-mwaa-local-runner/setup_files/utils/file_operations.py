import os
import json
from dotenv import load_dotenv
from .logging_operations import log
from .common_functions import (
    replace_placeholders_in_dict,
    TEMPLATES_PATH,
    DEEL_AIRFLOW_PATH,
    ENV_FILE_PATH,
)


def load_template(template_name):
    """
    Load a template file.
    """

    template_path = os.path.join(
        TEMPLATES_PATH,
        template_name,
    )
    try:
        with open(template_path, "r") as file:
            if template_name.endswith(".json"):
                return json.load(file)
            return file.read()
    except FileNotFoundError:
        log.error(f"Template file {template_path} not found.")
        raise
    except json.JSONDecodeError:
        log.error(f"Failed to parse JSON file {template_path}.")
        raise
    except Exception as e:
        log.error(
            f"An error occurred while loading the template file {template_path}: {e}"
        )
        raise


def save_file(data, output_dir, filename: str):
    """Save data to a file. Supports JSON and plain text."""
    try:
        os.makedirs(output_dir, exist_ok=True)
        output_path = os.path.join(output_dir, filename)

        with open(output_path, "w") as file:
            if filename.endswith(".json"):
                json.dump(data, file, indent=4)
            else:
                file.write(data)

        # log.info(f"File saved to {output_path}")
        return output_path
    except Exception as e:
        log.error(f"Failed to save file {output_path}: {e}")
        raise


def generate_airflow_connection_file():
    """Generate the Airflow connections file from the template and environment variables."""
    # Load environment variables from .env file
    load_dotenv(ENV_FILE_PATH, override=True)

    # Load the template file
    data = load_template("airflow_connections_template.json")

    # Replace placeholders with environment variables
    replace_placeholders_in_dict(data)

    # Save the modified data to the new file
    output_file_path = save_file(
        data=data, output_dir=DEEL_AIRFLOW_PATH, filename="airflow_connections.json"
    )

    log.info(f"Airflow connections file generated and saved to {output_file_path}")


def generate_airflow_variables_file():
    """Generate the Airflow variables file from the template."""

    data = load_template("airflow_variables_template.json")

    # No changes needed in the template file, so just save it
    output_file_path = save_file(
        data=data, output_dir=DEEL_AIRFLOW_PATH, filename="airflow_variables.json"
    )
    log.info(f"Airflow variables file generated and saved to {output_file_path}")


def generate_dbt_profiles_file():
    """Generate the Docker profiles file from the template and environment variables, if it does not exist."""

    filename = "profiles_docker.yml"
    # Only generate the file is it does not already exist.
    destination_path = os.path.join(DEEL_AIRFLOW_PATH, filename)
    if os.path.exists(destination_path):
        log.info(f"{destination_path} already exists, skipping generation.")
        return

    # Get data and save it to the file
    data = load_template("profiles_docker_template.yml")
    output_file_path = save_file(
        data=data, output_dir=DEEL_AIRFLOW_PATH, filename=filename
    )
    log.info(f"Docker profiles file generated and saved to {output_file_path}")


def generate_env_file():
    """Set up the .env file from the template if it does not exist."""

    if os.path.exists(ENV_FILE_PATH):
        log.info(f"{ENV_FILE_PATH} already exists, skipping setup.")
        return
    data = load_template(".env_template")
    output_file_path = save_file(
        data=data, output_dir=os.path.dirname(ENV_FILE_PATH), filename=".env"
    )
    log.info(f".env file generated and saved to {output_file_path}")


def generate_files_from_templates():
    """Generate the Airflow connections, variables, and dbt profiles files."""
    generate_airflow_variables_file()
    generate_airflow_connection_file()
    generate_dbt_profiles_file()


if __name__ == "__main__":
    generate_files_from_templates()

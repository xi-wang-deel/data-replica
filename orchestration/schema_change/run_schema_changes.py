import os
import subprocess
import logging
from orchestration.schema_change.generate_connections_toml import (
    create_connections_toml,
)

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)


def run_schemachange():
    """
    Run schemachange to apply Snowflake schema migrations.
    """
    try:
        default_warehouse = "ci_testing"
        default_role = "cloner"
        schema_change_dbs = {
            "raw": {"role": default_role, "wh": default_warehouse},
            "transformation": {"role": default_role, "wh": default_warehouse},
            "analytics": {"role": default_role, "wh": default_warehouse},
        }

        for db, config in schema_change_dbs.items():
            migration_folder = f"schema_change/migrations/{db}"

            role = config["role"]
            wh = config["wh"]

            create_connections_toml(sf_role=role, sf_warehouse=wh, sf_database=db)

            result = subprocess.run(
                ["chmod", "600", "connections.toml"],
                check=True,
                capture_output=True,
                text=True,
            )

            # Construct the schemachange command
            schemachange_command = [
                "schemachange",
                "-f",
                migration_folder,
                "--connections-file-path",
                "connections.toml",
                "--connection-name",
                "snowflake",
                "-c",
                f"RAW.SCHEMACHANGE.CHANGE_HISTORY_{db}",
                "--create-change-history-table",
            ]

            # Log the command being executed
            logger.info("Running schemachange with the following command:")
            logger.info(" ".join(schemachange_command))

            # Run the schemachange command
            result = subprocess.run(
                schemachange_command, check=True, capture_output=True, text=True
            )
            logger.info("schemachange output:")
            logger.info(result.stdout)

    except subprocess.CalledProcessError as e:
        logger.error("schemachange failed with the following error:")
        logger.error(e.stderr)
        raise
    except Exception as e:
        logger.error("An error occurred while running schemachange:")
        logger.error(str(e))
        raise
    finally:
        # Clean up the private key file
        if os.path.exists("connections.toml"):
            os.remove("connections.toml")


if __name__ == "__main__":
    run_schemachange()

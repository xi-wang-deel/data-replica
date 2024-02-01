import yaml
import logging
import os

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s %(name)s %(levelname)s: %(message)s"
)
script_directory = os.environ.get("GITHUB_WORKSPACE")
relative_path_to_yaml = "/airflow/dags/notifications/slack_alerts_config.yaml"

yaml_path = script_directory + relative_path_to_yaml
with open(yaml_path, 'r') as file:
    logging.info(f"loading {yaml_path}")
    alert_configs = yaml.safe_load(file)

required_keys = [
    "name",
    "owner",
    "type",
    "schedule_interval",
    "channel",
    "message",
    "query_path",
]
missing_keys = {}
for alert in alert_configs:
    if not set(required_keys).issubset(set(alert.keys())):
        missing_keys[alert["name"]] = [key for key in required_keys if key not in alert.keys()]

if missing_keys:
    raise KeyError(f"The following keys are missing in the respective config: {missing_keys}")
else:
    logging.info("All expected keys found in all configs. Exiting...")

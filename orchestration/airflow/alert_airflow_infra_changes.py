from orchestration.utils.github_utils import (
    get_pr_owner_slack_id,
    get_pr_files,
    get_pr_link,
)
from orchestration.utils.slack_utils import send_slack_message
import os


def generate_slack_message(workflow: str, slack_user_id: str) -> dict:
    """
    Compose slack message to be sent to user making changes
    """
    airflow_infra_files = [
        "airflow/plugins/env_var_plugin.py",
        "airflow/requirements.txt",
        "airflow/startup.sh",
    ]
    # TODO: REMOVE push-dev-test AFTER TESTS ARE COMPLETE.
    if workflow in ("data-push", "push-dev-test"):
        action = "pushed"
        env = "prod"
    elif workflow == "data-pr":
        action = "committed"
        env = "dev"
    else:
        raise ValueError(f"Invalid workflow: {workflow}")

    changed_files = get_pr_files(wanted_folders=["airflow"])

    changed_airflow_files = [file["filename"] for file in changed_files["airflow"]]
    changed_infra_files = [
        file for file in changed_airflow_files if file in airflow_infra_files
    ]
    message = None

    if changed_infra_files:
        pr_link = get_pr_link()
        message = (
            f":red-siren: \n"
            f"Hi <@{slack_user_id}>\n"
            f"You just {action} an Airflow infra change in this <{pr_link}|PR>.\n"
            f"Please restart Airflow {env} to test your changes. "
            f"Ensure you select the latest S3 file versions before restarting.\n"
            "cc: <!subteam^S06H6R3UG7K>"  # data_platform
        )

        return message


if __name__ == "__main__":
    workflow = os.getenv("GITHUB_WORKFLOW")
    slack_user_id = get_pr_owner_slack_id()
    message = generate_slack_message(workflow=workflow, slack_user_id=slack_user_id)
    channel = "C02CWS21V5G" if workflow == "data-push" else slack_user_id

    if message:
        send_slack_message(channel=channel, message=message)

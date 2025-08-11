from orchestration.utils.github_utils import (
    get_pr_owner_slack_id,
    get_pr_files,
    get_pr_link,
)
from orchestration.utils.slack_utils import send_slack_message
from datetime import datetime
import os


def generate_slack_message(workflow: str, slack_user_id: str) -> dict:
    """
    Compose slack message to be sent to user making changes
    """
    # TODO: REMOVE push-dev-test AFTER TESTS ARE COMPLETE.
    if workflow in ("data-push", "push-dev-test"):
        action = "pushed"
    elif workflow == "data-pr":
        action = "committed"
    else:
        raise ValueError(f"Invalid workflow: {workflow}")

    dbt_changes = get_pr_files(wanted_folders=["dbt"])["dbt"]
    merged_date = datetime.now().strftime("%Y-%m-%d")

    if dbt_changes:
        pr_link = get_pr_link()
        files_list = "\n".join(
            [f"- {os.path.basename(file['filename'])}" for file in dbt_changes
             if file['filename'].startswith('dbt/models/transformation/intermediate/core/product_data_hub/features')]
        )
        message = (
            f"*:warning: PDH Model Updated*\n"
            f"<@{slack_user_id}> just {action} an PDH feature change in this <{pr_link}|PR>.\n"
            f"Files changed:\n{files_list}\n"
            f"Merged date: {merged_date}\n"
        )

        return message


if __name__ == "__main__":
    workflow = os.getenv("GITHUB_WORKFLOW")
    slack_user_id = get_pr_owner_slack_id()
    message = generate_slack_message(workflow=workflow, slack_user_id=slack_user_id)
    channel = "C097MNBL519" if workflow == "data-push" else slack_user_id
    if message:
        send_slack_message(channel=channel, message=message)

from orchestration.utils.github_utils import get_pr_owner_slack_id, get_pr_link, get_workflow_link
from orchestration.utils.slack_utils import send_slack_message
import os


def alert_message(workflow: str, slack_user_id: str, pr_link: str, workflow_run_link: str) -> str:
    """
    Compose a message to send when a workflow fails
    """
    msg = (
        f":red-siren: Workflow failure alert!\n"
        f"Hi <@{slack_user_id}>\n"
        f"Your {workflow} workflow failed!\n"
        f"Please see the links below to debug.\n"
        f"PR Link: {pr_link}\n"
        f"Workflow run link: {workflow_run_link}\n"
        f"cc: <!subteam^S07T0112Q5U>"  # @data-platform-oncall-engineers
    )
    return msg


if __name__ == "__main__":
    workflow = os.getenv("GITHUB_WORKFLOW")
    slack_user_id = get_pr_owner_slack_id()
    pr_link = get_pr_link()
    workflow_run_link = get_workflow_link()
    message = alert_message(
        workflow=workflow,
        slack_user_id=slack_user_id,
        pr_link=pr_link,
        workflow_run_link=workflow_run_link
    )
    channel = "C042220D28M" if workflow == "data-push" else slack_user_id  # sends to data_team_pull_requests channel

    if message:
        send_slack_message(channel=channel, message=message)

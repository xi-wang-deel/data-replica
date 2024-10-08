from orchestration.utils.logging_utils import log
import requests
import os


def send_slack_message(channel: str, message: str, is_ci: bool = False):
    """
    Sends a message to a Slack channel or user.
    Parameters:
    - channel: The ID of the channel or user to send the message to
    - message: The message text to send
    """
    url = "https://slack.com/api/chat.postMessage"
    token = os.getenv("DATA_PROD_DOPPLER_SLACK_AIRFLOW_TOKEN")
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json"
    }
    payload = {
        "channel": channel,
        "text": message
    }

    try:
        response = requests.post(url, headers=headers, json=payload)
        if response.status_code == 200:
            log.info("Message sent successfully!")
    except requests.exceptions.RequestException as e:
        log.error(f"An error occurred: {e}")

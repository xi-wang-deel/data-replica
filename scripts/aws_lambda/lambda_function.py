import json
import logging
from urllib.request import Request, urlopen
from urllib.error import URLError, HTTPError

# Read all the environment variables
SLACK_WEBHOOK_URL = (
    "https://hooks.slack.com/services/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"
)
SLACK_USER = "AWS SNS via Lambda"
SLACK_CHANNEL = "#deel-data"

logger = logging.getLogger()
logger.setLevel(logging.INFO)


def lambda_handler(event, context):
    logger.info("Event: " + str(event))
    # Read message posted on SNS Topic
    json_message = json.loads(event["Records"][0]["Sns"]["Message"])["detail"]
    message = json.dumps(json_message, indent=4)
    logger.info("Message: " + str(message))
    # Construct a new slack message
    slack_message = {
        "channel": SLACK_CHANNEL,
        "username": SLACK_USER,
        "text": "%s" % (message),
    }
    # Post message on SLACK_WEBHOOK_URL
    req = Request(SLACK_WEBHOOK_URL, json.dumps(slack_message).encode())
    try:
        response = urlopen(req, context="")
        response.read()
        logger.info("Message posted to %s", slack_message["channel"])
    except HTTPError as e:
        logger.error("Request failed: %d %s", e.code, e.reason)
    except URLError as e:
        logger.error("Server connection failed: %s", e.reason)

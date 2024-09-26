from datetime import datetime, timedelta

from dag_owners.owners import get_owner

from deel_custom_packages.utils.slack_utils import slack


dag_default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2024, 9, 23),
    "retries": 1,
    "on_failure_callback": slack.send_dag_failure_alert,
    "retry_delay": timedelta(minutes=1)
}

tags = ["data_science", "ml"]

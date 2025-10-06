import logging
from typing import Dict, List
from croniter import croniter


def validate_cron_schedule(
    alert_configs: List[Dict[str, str]],
    alert_name_key: str = "name",
    schedule_interval_key: str = "schedule_interval"
) -> bool:
    """
    Validates that the `schedule_interval` attribute in each alert configuration is a valid cron schedule.
    """
    valid_cron_schedules = True
    for alert in alert_configs:
        name = alert[alert_name_key]
        schedule = None if alert.get("schedule_datasets", None) else alert[schedule_interval_key]
        if schedule and not croniter.is_valid(schedule):
            logging.error(f"The cron schedule {schedule} on alert {name} is not valid")
            valid_cron_schedules = False

    return valid_cron_schedules

from airflow.models import DagBag, Variable
from airflow.utils.dates import days_ago
from datetime import datetime, time
from croniter import croniter


DEFAULT_MAX_DB_ENTRY_AGE_IN_DAYS = float(
    Variable.get("airflow_db_cleanup__max_db_entry_age_in_days", 14)
)


def frequency_in_days(cron_schedule):
    """
    Calculate the number of days between two successive occurrences of a cron schedule.

    Args:
        cron_schedule (str): The cron schedule string.

    Returns:
        int: The number of days between two successive occurrences of the cron schedule.
    """
    if cron_schedule is None:
        return None
    start_date = datetime.combine(datetime.today(), time.min)

    cron_1 = croniter(cron_schedule, start_date)
    next_schedule_1 = cron_1.get_next(datetime)
    cron_2 = croniter(cron_schedule, next_schedule_1)
    next_schedule_2 = cron_2.get_next(datetime)
    # using next_schedule_1 and next_schedule_2 to calculate the maximum days possible between scheduled runs
    days_difference = (next_schedule_2 - next_schedule_1).days

    return days_difference


def dagrun_maxdate() -> dict:
    """
    get the time between two Dag run schedules in days, then multiply the DEFAULT_MAX_DB_ENTRY_AGE_IN_DAYS
    variable, and use this to calculate the oldest date for each dagrun such that the will be at least
    DEFAULT_MAX_DB_ENTRY_AGE_IN_DAYS number of dagruns after this date. If a dag has catchup = True, get the start date
    and delete dagruns older than this day.
    """
    dag_bag = DagBag()

    if not dag_bag.import_errors:
        oldest_dagrun_date = {}
        for dag_id, dag in dag_bag.dags.items():
            dsc = dag.schedule_interval
            schedule_interval = dsc if dag.schedule_interval and croniter.is_valid(dsc) else None
            max_date = days_ago(DEFAULT_MAX_DB_ENTRY_AGE_IN_DAYS * (frequency_in_days(schedule_interval) or 0 + 7))
            oldest_dagrun_date[dag_id] = max_date
            catchup = dag.catchup if dag.catchup else False
            start_date = dag.start_date if dag.start_date else max_date
            if catchup:
                oldest_dagrun_date[dag_id] = start_date

        return oldest_dagrun_date

from airflow.decorators import dag, task
from datetime import timedelta, datetime
from deel_custom_packages.utils.airflow_utils import log
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from maintenance.github_branch_cleanup.utils import (
    data_repo_auth,
    delete_branch,
    get_old_branches,
    get_slack_users,
)


default_args = {
    "owner": "Martin Wanjiru",
    "depends_on_past": False,
    "start_date": datetime(2024, 7, 1),
    "retries": 1,
    "on_failure_callback": slack.send_dag_failure_alert,
    "retry_delay": timedelta(minutes=1),
}


@dag(
    dag_id=get_current_folder_name(),
    schedule_interval="0 9 * * 2",
    max_active_runs=1,
    catchup=False,
    tags=["github", "maintenance"],
    default_args=default_args,
    description="Clean up branches older than 90 days",
)
def main():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        log.info("starting DAG run...")

    @task
    def get_branches(min_branch_age, max_branch_age=None):
        repo = data_repo_auth()
        return get_old_branches(repo=repo, min_branch_age=min_branch_age, max_branch_age=max_branch_age)

    @task
    def send_slack_alert(branches, is_warning):
        return get_slack_users(branches=branches, is_warning=is_warning)

    @task
    def delete_branches(branches):
        # TODO delete this if condition after the date below.
        if datetime.now() >= datetime(2024, 7, 9):
            repo = data_repo_auth()
            for branch in branches:
                delete_branch(repo=repo, branch_name=branch["branch_name"])
        else:
            log.info("deletion not started")

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("DAG run successfully.")

    t_start_task = start_task()
    t_get_83_day_old = get_branches.override(task_id="get_83_day_old_branches")(min_branch_age=83, max_branch_age=90)
    t_get_90_day_old = get_branches.override(task_id="get_90_day_old_branches")(min_branch_age=90)
    t_delete_branches = delete_branches(t_get_90_day_old)
    t_send_warning_alert = send_slack_alert.override(task_id="send_warning_alert")(t_get_83_day_old, is_warning=True)
    t_send_deletion_alert = send_slack_alert.override(task_id="send_deletion_alert")(t_get_90_day_old, is_warning=False)
    t_end_task = end_task()

    (
        t_start_task
        >> t_get_83_day_old
        >> t_send_warning_alert
        >> t_end_task
    )
    (
        t_start_task
        >> t_get_90_day_old
        >> t_delete_branches
        >> t_send_deletion_alert
        >> t_end_task
    )


main()

from airflow import AirflowException
from collections import defaultdict
from datetime import datetime, timedelta, timezone
from deel_custom_packages.utils.aws_utils import Secrets
from deel_custom_packages.utils.airflow_utils import log
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import execute_query
from deel_custom_packages.utils.os_utils import get_current_folder_path
from github import Github
from typing import Dict
import os
import pandas as pd


WAREHOUSE = os.getenv("SNOWFLAKE_RAW_WAREHOUSE", "AIRFLOW")


def data_repo_auth():
    """
    authenticate the data repo
    """
    access_token = Secrets.get_secret("GITHUB_AUTH_TOKEN")
    g = Github(access_token)
    repo = g.get_repo("letsdeel/data")

    return repo


def get_old_branches(repo, min_branch_age: int, max_branch_age: int = None) -> list[Dict]:
    """
    Returns branches whose age in days is between min_branch_date and max_branch_age. If max_branch_age is not passed,
    it gets the branches older than min_branch_age The key is github user email and the value is a list of branches.
    """
    branches = repo.get_branches()

    old_branches = []
    log.info("getting all the branches, this might take some time...")
    for branch in branches:
        branch_name = branch.name
        last_commit = repo.get_branch(branch_name).commit
        last_commit_date = last_commit.commit.author.date
        last_commit_author_email = last_commit.commit.author.email
        current_date = datetime.now(timezone.utc)
        default_cutoff_date = datetime(1970, 1, 1, 0, 0, 0, tzinfo=timezone.utc)
        min_cutoff_date = current_date - timedelta(days=min_branch_age)
        max_cutoff_date = current_date - timedelta(days=max_branch_age) if max_branch_age else default_cutoff_date
        if min_cutoff_date >= last_commit_date >= max_cutoff_date:
            branch_details = {
                "branch_name": branch_name,
                "email": last_commit_author_email.replace("letsdeel.com", "deel.com"),
                "last_commit_date": last_commit_date,
            }
            old_branches.append(branch_details)

    log.info("branches retrieved successfully")
    return old_branches


def delete_branch(repo, branch_name):
    """
    deletes a branch
    """
    try:
        repo.get_git_ref(f'heads/{branch_name}').delete()
        log.info(f"Deleting branch {branch_name} successful")
    except Exception as e:
        return AirflowException(f"Failed to delete branch '{branch_name}': {str(e)}")


def get_slack_users(branches: list[Dict], is_warning: bool, **context):
    """
    Get the slack user for github user
    """

    if len(branches) == 0:
        log.warning("There are no branches to get Slack users. Skipping slack alert sending.")
        return {}

    query = """
        with deel_domain as (
            select
                user_id,
                replace(email, 'letsdeel.com', 'deel.com') as deel_email,
            from transformation.stg_github.stg_github_deel__github_user_email
            where
                (split_part(email, '@', 2) = 'deel.com' or split_part(email, '@', 2) = 'letsdeel.com')
            qualify row_number() over(partition by user_id order by _fivetran_synced) = 1
        )
        ,github as (
            select
                main.user_id,
                replace(main.email, 'letsdeel.com', 'deel.com') as email,
                deel_domain.deel_email
            from transformation.stg_github.stg_github_deel__github_user_email as main
            join deel_domain on deel_domain.user_id = main.user_id
        )
        select
            github.email,
            github.deel_email,
            -- slack.id as slack_id,
        from github
        left join raw.api.slack_users slack on slack.email = github.deel_email
    """
    # TODO change user slack ID source to query source once raw.api.slack_users is updated
    users = execute_query(query=query, warehouse=WAREHOUSE, returns_results=True)
    branches_df = pd.DataFrame(branches)
    users_csv_df = pd.read_csv(f"{get_current_folder_path()}/slack_users.csv")
    users_df = pd.DataFrame(users)
    users_df.columns = users_df.columns.str.lower()
    users_df = pd.merge(users_df, users_csv_df, on="deel_email", how="left")
    users_df.columns = users_df.columns.str.lower()

    result = pd.merge(branches_df, users_df, on="email", how="left")
    branches_list = result.to_dict(orient="records")
    branches_dict = defaultdict(list)
    for branch in branches_list:
        if branch["slack_id"]:
            user = branch["slack_id"]
        else:
            log.info(f"could not find a slack ID for {branch['email']}")
            user = branch["email"]
        branches_dict[user].append(branch["branch_name"])

    branches_dict = dict(branches_dict)

    deletion_message = """
        The following braches older than 90 days have been deleted.
        see <https://letsdeel.slack.com/archives/C06UBNGSDJ4/p1719914861890259|announcement> for details.
    """
    warning_message = """
        :warninglight: Hello team,
        The branches listed below are approaching 90 days of inactivity. To keep our repository clean and up-to-date,
        we plan to delete these branches if they do not receive any new commits within the next 7 days.
        Please note that any open pull requests from these branches will also be closed.
        If you need more time, add a new commit to the branches.
        see <https://letsdeel.slack.com/archives/C06UBNGSDJ4/p1719914861890259|announcement> for details.
    """
    unknown_users_branches = ""
    for user, branch_list in branches_dict.items():
        if isinstance(user, str) and user.startswith("U"):
            warning_message += f"<@{user}>```\n"
            deletion_message += f"<@{user}>```\n"
            for branch in branch_list:
                warning_message += f"   - {branch}\n"
                deletion_message += f"   - {branch}\n"
            warning_message += "```\n"
            deletion_message += "```\n"
        else:
            for branch in branch_list:
                unknown_users_branches += f"   - {branch}\n"

    if unknown_users_branches:
        additional_message = "we could not find the owners of these branches, ```\n" + unknown_users_branches + "```"
        warning_message += additional_message
        deletion_message += additional_message

    message = warning_message if is_warning else deletion_message
    slack.send_message(message=message, context=context, channel="C042220D28M")  # data_team_pull_requests

    return branches_dict

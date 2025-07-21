import json
import logging
import requests
import subprocess
import select
from requests.adapters import HTTPAdapter
from urllib3 import __version__ as urllib3_version
from urllib3.util import Retry
from orchestration.utils.secrets import PR_NUMBER, COMMIT_SHA, GIT_BUILD_EVENT, GITHUB_AUTH_TOKEN, WORKFLOW_RUN_ID
from orchestration.utils.snowflake_utils import execute_query
from typing import List, Dict

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s %(name)s %(levelname)s: %(message)s"
)
log = logging.getLogger(__name__)

REPO = "data"


class BColors:
    HEADER = "\033[95m"
    OKBLUE = "\033[94m"
    OKCYAN = "\033[96m"
    OKGREEN = "\033[92m"
    WARNING = "\033[93m"
    FAIL = "\033[91m"
    ENDC = "\033[0m"
    BOLD = "\033[1m"
    UNDERLINE = "\033[4m"


def get_pr_files(wanted_folders: list = None) -> dict:
    """Get the files from the pull request by folders"""
    global PR_NUMBER

    if PR_NUMBER:
        pr_endpoint = f"https://api.github.com/repos/letsdeel/data/pulls/{PR_NUMBER}/files?per_page=100"
        headers = {
            "Authorization": "token " + GITHUB_AUTH_TOKEN,
            "Accept": "application/vnd.github.v3+json",
        }
    elif GIT_BUILD_EVENT == "push":
        pr_endpoint = (
            f"https://api.github.com/repos/letsdeel/data/commits/{COMMIT_SHA}/pulls"
        )
        headers = {
            "Authorization": "token " + GITHUB_AUTH_TOKEN,
            "Accept": "application/vnd.github.groot-preview+json",
        }

        res = make_request(pr_endpoint, headers=headers).json()
        PR_NUMBER = [pr["number"] for pr in res][0]

        return get_pr_files(wanted_folders)

    else:
        raise Exception("No PR number found")

    res = make_request(pr_endpoint, headers=headers)
    logging.debug("pr_endpoint -> " + pr_endpoint)
    logging.debug("headers -> " + json.dumps(headers))
    file_response = res.json()
    logging.debug("API Response -> ")
    logging.debug(json.dumps(file_response))
    while "next" in res.links.keys():
        res = make_request(res.links["next"]["url"], headers=headers)
        file_response.extend(res.json())

    files = {f: [] for f in wanted_folders} if wanted_folders else {}
    for f in file_response:
        file_parts = f["filename"].split("/")

        if wanted_folders and file_parts[0] not in files:
            continue

        files[file_parts[0]].append({"filename": f["filename"], "status": f["status"]})

    return files


def make_request(url: str, headers: dict = None) -> requests.models.Response:
    session = requests.Session()

    # adding this to avoid conflict between allowed_methods and method_whitelist.
    if urllib3_version < "2.0.0":
        retry = Retry(
            total=3,
            status_forcelist=[429, 500, 502, 503, 504],
            method_whitelist=["HEAD", "GET", "OPTIONS"],
            backoff_factor=1,
        )
    else:
        retry = Retry(
            total=3,
            status_forcelist=[429, 500, 502, 503, 504],
            allowed_methods=["HEAD", "GET", "OPTIONS"],
            backoff_factor=1,
        )
    adapter = HTTPAdapter(max_retries=retry)

    if headers:
        session.headers.update(headers)
    session.mount("http://", adapter)
    session.mount("https://", adapter)

    response = session.get(url, timeout=5)
    return response


def exe_cmd(file_name: str, cmd: str, output: bool = True):
    """Create a .sh file and run it"""
    with open(file_name, "w+") as f:
        f.write(cmd)

    cmd_run = subprocess.Popen(
        ["sh", file_name],
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    )

    output_file = "cmd_output.txt"

    with open(output_file, "wb") as f:
        dataend = False
        while cmd_run.returncode is None or not dataend:
            cmd_run.poll()
            dataend = False

            ready = select.select([cmd_run.stdout, cmd_run.stderr], [], [], 1.0)

            if cmd_run.stderr in ready[0]:
                data = cmd_run.stderr.read(1024)
                if len(data) > 0:
                    f.write(data)

            if cmd_run.stdout in ready[0]:
                data = cmd_run.stdout.read(1024)
                if len(data) == 0:  # Read of zero bytes means EOF
                    dataend = True
                else:
                    f.write(data)

    try:
        cmd_run.wait(timeout=60 * 40)
    except subprocess.TimeoutExpired as e:
        raise TimeoutError(
            f"The tests are taking too long. Terminating the execution!\n{e}"
        )

    with open(output_file, "rb") as f:
        cmd_output = f.read().decode("utf-8")

    if output:
        if cmd_run.returncode != 0:
            log.error(f"***** Oops.. something failed: *****\n{cmd_output}")
            raise Exception("Oops.. Something failed")
        else:
            log.info(cmd_output)

    return cmd_run.returncode, cmd_output


def comment_on_pr(
        token: str = GITHUB_AUTH_TOKEN,
        repo_name: str = REPO,
        pr_number: str = PR_NUMBER,
        comment_body: str = None
        ):
    """
    Function to comment on a pull request on GitHub.

    Parameters:
        token (str): GitHub authentication token. Defaults to GITHUB_AUTH_TOKEN from AWS Secrets.
        repo_name (str): Name of the repository. Defaults to "data".
        pr_number (str): Pull request number. Defaults to PR_NUMBER from github environment.
        comment_body (str): Body of the comment to be posted.

    Raises:
        HTTPError: If an HTTP error occurs during the POST request.
        Exception: If any other error occurs during the POST request.

    Logs:
        Logs HTTP errors or any other exceptions that occur during the POST request.
        Logs successful posting of the comment.
    """
    pr_url = f"https://api.github.com/repos/letsdeel/{repo_name}/pulls/{pr_number}"
    comment_url = f"https://api.github.com/repos/letsdeel/{repo_name}/issues/{pr_number}/comments"
    headers = {
        "Authorization": f"token {token}",
        "Content-Type": "application/json"
    }
    pr_owner_login = None

    try:
        pr = requests.get(pr_url, headers=headers)
        pr_data = pr.json()
        pr_owner_login = pr_data["user"]["login"]

    except Exception as err:
        log.error(f"An error occurred: {err}")

    if pr_owner_login:
        comment_body = f"Hi @{pr_owner_login}\n" + comment_body

    data = {
        "body": comment_body
    }

    try:
        response = requests.post(comment_url, json=data, headers=headers)
        response.raise_for_status()
    except requests.exceptions.HTTPError as http_err:
        log.error(f"HTTP error occurred: {http_err}")
    except Exception as err:
        log.error(f"An error occurred: {err}")
    else:
        log.info("Comment posted successfully.")


def get_pr_labels(
        token: str = GITHUB_AUTH_TOKEN,
        repo_name: str = REPO,
        pr_number: str = PR_NUMBER
        ):
    """
    Function to get the labels of a pull request on GitHub.

    Parameters:
        token (str): GitHub authentication token. Defaults to GITHUB_AUTH_TOKEN from AWS Secrets.
        repo_name (str): Name of the repository. Defaults to "data".
        pr_number (str): Pull request number. Defaults to PR_NUMBER from github environment.

    Raises:
        HTTPError: If an HTTP error occurs during the GET request.
        Exception: If any other error occurs during the GET request.
    """
    url = f"https://api.github.com/repos/letsdeel/{repo_name}/issues/{pr_number}/labels"
    headers = {
        "Authorization": f"token {token}",
        "Content-Type": "application/json"
    }

    try:
        response = requests.get(url=url, headers=headers)
        response.raise_for_status()
        return response.json()
    except requests.exceptions.HTTPError as http_err:
        log.error(f"HTTP error occurred: {http_err}")
    except Exception as err:
        log.error(f"An error occurred: {err}")


def get_pr_owner_slack_id(repo_name: str = REPO, pr_number: str = PR_NUMBER) -> str:
    """
    Returns slack ID of the owner of the PR
    """
    pr_url = f"https://api.github.com/repos/letsdeel/{repo_name}/pulls/{pr_number}"
    headers = {
        "Authorization": f"token {GITHUB_AUTH_TOKEN}",
        "Content-Type": "application/json"
    }

    pr_owner_login = None
    try:
        pr = requests.get(pr_url, headers=headers)
        pr_data = pr.json()
        pr_owner_login = pr_data["user"]["login"]

    except Exception as err:
        log.error(f"An error occurred: {err}")

    query = f"""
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
                u.login,
                replace(main.email, 'letsdeel.com', 'deel.com') as email,
                deel_domain.deel_email
            from transformation.stg_github.stg_github_deel__github_user_email main
            join transformation.stg_github.stg_github_deel__github_user u on u.user_id = main.user_id
            join deel_domain on deel_domain.user_id = main.user_id
        )
        ,base as (
            select
                github.login,
                slack.slack_user_id as slack_id,
            from github
            left join transformation.stg_slack_deel.stg_slack_deel__users slack
                on slack.profile_email = github.deel_email
        )
        select
            slack_id
            from base
        where login = '{pr_owner_login}'
        group by all
    """
    query_results = execute_query(query, returns_results=True)
    pr_owner_slack_id = query_results[0]["SLACK_ID"] if query_results else None

    return pr_owner_slack_id


def get_pr_link(repo_name: str = REPO, pr_number: str = PR_NUMBER) -> str:
    """
    Returns link of the PR
    """
    return f"https://github.com/letsdeel/{repo_name}/pull/{pr_number}"


def get_workflow_link(repo_name: str = REPO, workflow_run_id: str = WORKFLOW_RUN_ID) -> str:
    """
    Returns link of the workflow run
    """
    return f"https://github.com/letsdeel/{repo_name}/actions/runs/{workflow_run_id}"


def get_pr_file_changes(pr_number: int = PR_NUMBER, repo: str = REPO, token: str = GITHUB_AUTH_TOKEN) -> List[Dict]:
    """
    Gets the changed lines for each file in the PR
    """
    url = f"https://api.github.com/repos/letsdeel/{repo}/pulls/{pr_number}/files"
    headers = {
        "Authorization": f"token {token}",
        "Accept": "application/vnd.github.v3+json"
    }

    response = requests.get(url, headers=headers)
    response.raise_for_status()

    results = []

    for file in response.json():
        patch = file.get("patch")
        if not patch:
            continue

        added_lines = []
        deleted_lines = []

        for line in patch.splitlines():
            if line.startswith("@@"):
                continue
            elif line.startswith("+") and not line.startswith("+++"):
                added_lines.append(line[1:].rstrip())
            elif line.startswith("-") and not line.startswith("---"):
                deleted_lines.append(line[1:].rstrip())

        results.append({
            "file_path": file["filename"],
            "added_lines": added_lines,
            "deleted_lines": deleted_lines
        })

    return results

from orchestration.utils.github_utils import make_request
from orchestration.utils.snowflake_utils import snowflake_connection
from orchestration.utils.secrets import COMMIT_SHA, GITHUB_AUTH_TOKEN, PROD_DBS


def get_pr_from_commit() -> list:
    """
    Get the PR number/s that belong to the commit
    """
    endpoint = f"https://api.github.com/repos/letsdeel/data/commits/{COMMIT_SHA}/pulls"
    headers = {
        "Authorization": "token " + GITHUB_AUTH_TOKEN,
        "Accept": "application/vnd.github.groot-preview+json",
    }
    pr_response = make_request(endpoint, headers=headers).json()

    return [pr["number"] for pr in pr_response]


def drop_pr_dbs(pr_number):
    """
    Drop databases related with the PR
    """
    con = snowflake_connection()
    for db in PROD_DBS:
        try:
            con.cursor().execute(
                f"grant ownership on database PR{pr_number}_{db} to role cloner revoke"
                " current grants "
            )
        except: # noqa
            continue

    [
        con.cursor().execute(f"drop database if exists PR{pr_number}_{db}")
        for db in PROD_DBS
    ]
    con.close()
    return


if __name__ == "__main__":
    pulls = get_pr_from_commit()
    if pulls:
        [drop_pr_dbs(pr) for pr in pulls]

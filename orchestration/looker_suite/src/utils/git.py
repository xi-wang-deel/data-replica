import subprocess
from ..utils.formatters import get_logger

logger = get_logger()


def get_current_branch():
    """Returns the current git branch name."""
    try:
        result = subprocess.run(
            ['git', 'rev-parse', '--abbrev-ref', 'HEAD'],
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            check=True,
            text=True
        )
        return result.stdout.strip()
    except subprocess.CalledProcessError:
        return None


def merge_with_master_and_push(current_branch=None):

    if current_branch == "master":
        raise ValueError("Cannot merge master into itself.")

    commands = [
        f"git pull origin {current_branch} ",
        "git merge --no-edit origin/master",
        f"git push --set-upstream origin {current_branch} ",
    ]

    for cmd in commands:
        try:
            subprocess.run(cmd, shell=True, check=True)
        except subprocess.CalledProcessError as e:
            logger.error(f"Command failed: {cmd}")
            raise RuntimeError(f"Git command failed: {cmd}") from e


def get_last_commit_unix(branch: str) -> int:
    try:
        subprocess.run(
            ["git", "fetch", "origin", branch],
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            check=True
        )

        result = subprocess.run(
            ["git", "log", "-1", "--format=%ct", f"origin/{branch}"],
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            check=True
        )
        return int(result.stdout.strip())

    except subprocess.CalledProcessError as e:
        logger.error(f"Error getting last commit time for branch '{branch}': {e.stderr.strip()}")
        return -1

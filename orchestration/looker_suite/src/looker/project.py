from ..utils.formatters import print_lookml_lint_response
from ..looker.client import LookerClientBase
from ..looker.api import LookerAPI
from ..utils.decorators import ensure_dev_mode
from ..utils.git import get_last_commit_unix
from ..utils.formatters import get_logger
from datetime import datetime, timezone
import logging
import sys


logger = get_logger()


class LookerProjectManager:
    def __init__(self, client: LookerClientBase, api: LookerAPI):
        self.client = client
        self.api = api

    @ensure_dev_mode
    def run_checkout_branch(self, branch_name: str) -> str:
        max_attempts = 2

        for attempt in range(1, max_attempts + 1):
            logging.info(f"Switching to branch: {branch_name}")
            resp = self.api.checkout_branch(branch_name)

            if resp.status_code == 401:
                logging.error("Authentication failed. Please log in again in Chrome to refresh your Looker session.")
                sys.exit(1)

            resp.raise_for_status()
            resp_data = resp.json()

            is_successful = (
                resp_data.get("operations")
                and isinstance(resp_data["operations"], list)
                and resp_data["operations"][0].get("error") is False
            )

            if branch_name != "master":
                is_successful = is_successful and resp_data.get("branch", {}).get("remote_name") == branch_name

            if not is_successful:
                if attempt < max_attempts:
                    logging.warning("Branch not found, trying to pull the branches ...")
                    self.run_pull_active_branches()
                    continue
                else:
                    results = resp_data["operations"][0].get("results", [])
                    error_message = "\n".join(results)
                    if error_message == "base branch or ref required when checking out a new branch":
                        error_message = f"Branch '{branch_name}' not found."
                    logging.error(f"{error_message}")
                    sys.exit(1)

            last_commit = get_last_commit_unix(branch_name)
            current_commit = resp_data.get("branch", {}).get("commit_at")

            if last_commit != current_commit:
                expected_utc = (
                    datetime.fromtimestamp(int(last_commit), tz=timezone.utc)
                    .strftime('%Y-%m-%d %H:%M:%S UTC')
                )
                got_utc = datetime.fromtimestamp(int(current_commit), tz=timezone.utc).strftime('%Y-%m-%d %H:%M:%S UTC')
                logging.warning(
                    f"Last commit time mismatch.Expected: {expected_utc}, Got: {got_utc}"
                )

                if attempt < max_attempts:
                    self.run_pull_branch()
                else:
                    logging.error(f"Failed to switch to branch '{branch_name}' after {max_attempts} attempts.")
                    sys.exit(1)
            else:
                logging.info(f"Successfully switched to branch '{branch_name}' latest version.")
                return resp_data

    @ensure_dev_mode
    def run_pull_active_branches(self) -> str:
        logging.info("Pulling branches ...")
        resp = self.api.pull_active_branches()
        resp.raise_for_status()
        return resp.text

    @ensure_dev_mode
    def run_pull_branch(self) -> str:
        logging.info("Pulling latest changes from the remote branch ...")
        resp = self.api.pull_branch()
        resp.raise_for_status()
        return resp.text

    def run_lint(self) -> str:
        logging.info("Running lint ...")
        resp = self.api.lint()
        resp.raise_for_status()
        print_lookml_lint_response(resp.json())
        return resp.text

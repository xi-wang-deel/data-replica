import argparse
import time
import json

from .src.utils.git import get_current_branch, merge_with_master_and_push
from .src.looker.client import LookerClientBase
from .src.looker.api import LookerAPI
from .src.looker.project import LookerProjectManager
from .src.utils.kpi import send_form_data
from .src.utils.formatters import get_logger
logger = get_logger()


def parse_cli_args():
    parser = argparse.ArgumentParser(description="Looker development CLI")
    subparsers = parser.add_subparsers(dest="command", required=True)

    current_branch_name = get_current_branch()

    def add_common_arguments(subparser):
        subparser.add_argument("--pull_active_branches", default="false", choices=["true", "false"],
                               help='Pull all active branches on the Looker project')
        subparser.add_argument("--branch_name", nargs="?", default=current_branch_name,
                               help="Branch to switch to, defaults to current branch if not specified")
        subparser.add_argument("--profile", default="Profile 1", help="Chrome profile to use")
        subparser.add_argument("--merge_with_master", default="false", choices=["true", "false"],
                               help="Automatically update the git repository before running commands")

    checkout_parser = subparsers.add_parser("checkout", help="Switch to a Looker branch")
    add_common_arguments(checkout_parser)

    lint_parser = subparsers.add_parser("lint", help="Run LookML lint")
    add_common_arguments(lint_parser)

    return parser.parse_args()


def main():
    args = parse_cli_args()

    start = time.time()
    resp_checkout = None
    resp_lint = None

    cli = LookerClientBase(profile=args.profile)
    api = LookerAPI(cli)
    pm = LookerProjectManager(cli, api)

    try:
        if args.merge_with_master == "true":
            merge_with_master_and_push(args.branch_name)
        if args.pull_active_branches == "true":
            pm.run_pull_active_branches()
        if args.command == "checkout":
            resp_checkout = pm.run_checkout_branch(args.branch_name)
            mid = time.time()
        elif args.command == "lint":
            resp_checkout = pm.run_checkout_branch(args.branch_name)
            mid = time.time()
            resp_lint = pm.run_lint()
    except SystemExit:
        return logger.critical("Exiting")
    except Exception as e:
        logger.error(f"An error occurred: {e}")
        mid = time.time()
        resp_lint = str(e) if resp_lint is None and resp_checkout is not None else None
        resp_checkout = str(e) if resp_checkout is None else None
    finally:
        if resp_lint is not None:
            end = time.time()
            send_form_data(
                branch_name=args.branch_name,
                checkout_duration=mid - start,
                checkout_response=json.dumps(resp_checkout),
                lint_duration=end - start,
                lint_response=resp_lint
            )


if __name__ == "__main__":
    main()

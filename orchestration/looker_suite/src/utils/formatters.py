import logging
import sys
from colorama import init, Fore, Style
init(autoreset=True)

RED = "\033[91m"
GREEN = "\033[92m"
BOLD = "\033[1m"
RESET = "\033[0m"


def print_lookml_lint_response(resp: dict):
    if resp.get("errors"):
        print(f"{BOLD}{RED}LookML errors or warnings found:{RESET}")
        print(f"{BOLD}Found {len(resp['errors'])} issue(s):{RESET}\n")

        if resp.get("models_not_validated"):
            print(f"{BOLD}Models not validated:{RESET}")
            for model in resp["models_not_validated"]:
                print(f"  {BOLD}Model Name:{RESET}       {model.get('name', 'N/A')}")
                print(f"  {BOLD}Project File ID:{RESET}  {model.get('project_file_id', 'N/A')}")
            print()

        for error in resp["errors"]:
            print("-" * 60)
            if not isinstance(error, dict):
                print(f"{BOLD}Error:{RESET} {error}")
                continue

            print(f"{BOLD}Kind:{RESET}            {error.get('kind', 'N/A')}")
            print(f"{BOLD}Message:{RESET}         {error.get('message', 'N/A')}")
            print(f"{BOLD}File:{RESET}            {error.get('file_path', 'N/A')}")
            print(f"{BOLD}Line:{RESET}            {error.get('line_number', 'N/A')}")

        print("-" * 60)
    else:
        print(f"{BOLD}{GREEN}No LookML errors or warnings found.{RESET}")


class ColorFormatter(logging.Formatter):
    COLORS = {
        logging.DEBUG: Fore.CYAN,
        logging.INFO: Fore.GREEN,
        logging.WARNING: Fore.YELLOW,
        logging.ERROR: Fore.RED,
        logging.CRITICAL: Fore.MAGENTA,
    }

    def format(self, record):
        color = self.COLORS.get(record.levelno, "")
        levelname = f"{color}{record.levelname}{Style.RESET_ALL}"
        message = super().format(record)
        return message.replace(record.levelname, levelname, 1)


def get_logger() -> logging.Logger:
    logger = logging.getLogger()
    if not logger.hasHandlers():
        handler = logging.StreamHandler(sys.stdout)
        handler.setFormatter(ColorFormatter('%(levelname)s - %(message)s'))
        logger.addHandler(handler)
        logger.setLevel(logging.INFO)
    return logger

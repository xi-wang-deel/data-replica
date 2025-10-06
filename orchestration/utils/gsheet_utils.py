from google.oauth2.service_account import Credentials
import gspread
import logging
import time

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(name)s %(levelname)s: %(message)s")
log = logging.getLogger(__name__)
max_retries = 3
wait_time = 60


class GoogleSheetClient():
    def __init__(self, service_account_info: dict, scopes=None):
        self.service_account_info = service_account_info
        self.scopes = scopes

    def connect(self):
        if self.scopes is None:
            self.scopes = [
                "https://www.googleapis.com/auth/spreadsheets",
                "https://www.googleapis.com/auth/drive"
            ]
        self.credentials = Credentials.from_service_account_info(
            self.service_account_info,
            scopes=self.scopes
        )
        self.client = gspread.authorize(self.credentials)

    def open_sheet(self, sheet_url: str):
        """
        Open a Google Sheet by its URL, with retry on failure.
        """
        for retry_num in range(1, max_retries + 1):
            try:
                log.info(f"Opening sheet: {sheet_url} (Attempt {retry_num})")
                return self.client.open_by_url(url=sheet_url)
            except Exception as e:
                if retry_num < max_retries:
                    log.warning(f"Error opening Retrying in {wait_time} seconds... ({retry_num}/{max_retries})")
                    time.sleep(wait_time)
                else:
                    raise Exception(f"Error opening sheet after {max_retries} attempts: {e}")

    def list_named_ranges(self, sheet_url: str):
        """
        Returns all named ranges in the spreadsheet.
        """
        try:
            sheet = self.open_sheet(sheet_url=sheet_url)
            return sheet.list_named_ranges()
        except Exception as e:
            raise Exception(f"Error listing named ranges: {e}")

    def named_range_exists(self, sheet_url: str, named_range: str):
        """
        Check if a named range exists in the sheet.
        """
        try:
            named_ranges = self.list_named_ranges(sheet_url=sheet_url)
            has_named_range = any(nr["name"] == named_range for nr in named_ranges)
            if has_named_range:
                log.info(f"Named range {named_range} exists in sheet.")
                return True
            else:
                log.error(f"Named range {named_range} does not exist in sheet.")
                return False
        except Exception as e:
            log.error(f"Error checking named range: {e}")
            return False

    def check_worksheet_id_in_url(self, sheet_url):
        """
        Check if the worksheet ID is present in the URL.
        """
        has_worksheet_id = "?gid=" in sheet_url
        if has_worksheet_id:
            log.info("Sheet URL contains worksheet ID.")
            return True
        else:
            log.error("Sheet URL does not contain worksheet ID.")
            return False

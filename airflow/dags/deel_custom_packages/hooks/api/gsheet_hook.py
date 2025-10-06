from airflow.hooks.base import BaseHook
from functools import wraps
from google.oauth2.service_account import Credentials
from itertools import zip_longest
from tenacity import retry, stop_after_attempt, wait_fixed, before_sleep_log
import gspread
import logging
import re

MAX_RETRIES = 5
WAIT_TIME = 120
log = logging.getLogger("airflow.task")


def gspread_retry():
    """Decorator factory for retrying API calls with consistent settings."""
    def decorator(func):
        @retry(
            stop=stop_after_attempt(MAX_RETRIES),
            wait=wait_fixed(WAIT_TIME),
            before_sleep=before_sleep_log(log, logging.WARNING),
        )
        @wraps(func)
        def wrapper(*args, **kwargs):
            return func(*args, **kwargs)
        return wrapper
    return decorator


class GoogleSheetClient(BaseHook):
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

    @gspread_retry()
    def open_sheet(self, sheet_url: str):
        """
        Open a Google Sheet by its ID.
        """
        try:
            self.log.info(f"Opening sheet: {sheet_url}")
            return self.client.open_by_url(url=sheet_url)

        except Exception as e:
            raise Exception(f"Error opening sheet: {e}")

    @gspread_retry()
    def get_worksheet(self, sheet_url: str, worksheet_title: str):
        """
        Open a specific worksheet by title.
        """
        sheet = self.open_sheet(sheet_url=sheet_url)
        if sheet:
            try:
                self.log.info(f"Getting worksheet: {worksheet_title}")
                return sheet.worksheet(title=worksheet_title)
            except Exception as e:
                raise Exception(f"Error getting worksheet: {e}")
        return None

    @gspread_retry()
    def get_sheet_name(self, sheet_url: str):
        """
        Get the name of the spreadsheet.
        """
        sheet = self.open_sheet(sheet_url=sheet_url)
        if sheet:
            try:
                self.log.info(f"Getting sheet name: {sheet.title}")
                return sheet.title
            except Exception as e:
                raise Exception(f"Error getting sheet name: {e}")
        return None

    @gspread_retry()
    def get_worksheet_name(self, sheet_url: str, worksheet_id: int):
        """
        Open a specific worksheet by ID.
        """
        sheet = self.open_sheet(sheet_url=sheet_url)
        worksheets = sheet.worksheets()
        target_ws = None
        if worksheets:
            for ws in worksheets:
                if str(ws.id) == str(worksheet_id):
                    target_ws = ws
                    break
            if target_ws:
                try:
                    self.log.info(f"Getting worksheet: {target_ws.title}")
                    return target_ws.title
                except Exception as e:
                    raise Exception(f"Error getting worksheet: {e}")
        return None

    @gspread_retry()
    def get_all_records(self, sheet_url: str, worksheet_title: str):
        """
        Returns all rows as list of dictionaries.
        """
        self.log.info(f"Getting all records from worksheet: {worksheet_title}")
        ws = self.get_worksheet(sheet_url=sheet_url, worksheet_title=worksheet_title)
        if ws:
            return ws.get_all_records()
        return []

    @gspread_retry()
    def list_named_ranges(self, sheet_url: str):
        """
        Returns all named ranges in the spreadsheet.
        """
        sheet = self.open_sheet(sheet_url=sheet_url)
        if sheet:
            try:
                self.log.info("Listing named ranges in sheet.")
                return sheet.list_named_ranges()
            except Exception as e:
                raise Exception(f"Error listing named ranges: {e}")

    @gspread_retry()
    def named_range_exists(self, sheet_url: str, named_range: str):
        """
        Check if a named range exists in the sheet.
        """
        named_ranges = self.list_named_ranges(sheet_url=sheet_url)
        return any(nr["name"] == named_range for nr in named_ranges)

    @gspread_retry()
    def get_data_from_named_range(self, sheet_url: str, named_range: str):
        """
        Get the values of a named range as a list of lists.
        """
        print("running get_data_from_named_range")
        sheet = self.open_sheet(sheet_url=sheet_url)
        if not sheet:
            return []

        try:
            self.log.info(f"Getting data from named range: {named_range}")
            named_ranges = sheet.list_named_ranges()
            target = next((nr for nr in named_ranges if nr["name"] == named_range), None)
            if not target:
                raise ValueError(f"Named range '{named_range}' not found.")
            worksheet_id_from_url = sheet_url.split("?gid=")[-1].split("#")[0] if "?gid=" in sheet_url else None
            worksheet_id_from_named_range = target["range"].get("sheetId")
            worksheet_id = worksheet_id_from_named_range or worksheet_id_from_url
            if not worksheet_id:
                raise ValueError(
                    f"Worksheet ID not found for named range '{named_range}' or from the sheet URL provided."
                    f"The worksheet ID is not available in a named range if there are no multiple named ranges "
                    f"defined in multiple worksheets. "
                    f"Please use a URL from the specific worksheet to be ingested"
                    )
            worksheet_name = self.get_worksheet_name(sheet_url=sheet_url, worksheet_id=worksheet_id)
            start_column_range = target["range"]["startColumnIndex"]
            end_column_range = target["range"]["endColumnIndex"]
            start_row_range = target["range"].get("startRowIndex")
            end_row_range = target["range"].get("endRowIndex")
            start_row = start_row_range + 1 if start_row_range else None
            end_row = end_row_range + 1 if end_row_range else None
            range_a1_notation = self.__range_to_a1_notation(
                start_col=start_column_range,
                end_col=end_column_range,
                start_row=start_row,
                end_row=end_row,
            )
            log.info(f"Getting data from worksheet {worksheet_name} and range: {range_a1_notation}")
            data_list = self.get_worksheet(sheet_url=sheet_url, worksheet_title=worksheet_name).get(range_a1_notation)
            data = self.__list_to_dict(data_list=data_list)

            return data
        except Exception as e:
            raise Exception(f"Error getting data from named range '{named_range}': {e}")

    def __column_index_to_letter(self, index: int) -> str:
        """Convert 0-based column index to Excel-style column letter."""
        result = ""
        index += 1
        while index:
            index, remainder = divmod(index - 1, 26)
            result = chr(65 + remainder) + result
        return result

    def __range_to_a1_notation(self, start_col: int, end_col: int, start_row: int = None, end_row: int = None) -> str:
        """
        Convert a column and optional row range to A1 notation.

        Examples:
            start_col=0, end_col=2 => 'A:B'
            start_col=0, end_col=2, start_row=1, end_row=10 => 'A1:B10'
            start_col=3, end_col=4, start_row=5 => 'D5:D' (open-ended row)
        """
        start_letter = self.__column_index_to_letter(index=start_col)
        end_letter = self.__column_index_to_letter(index=end_col - 1)

        if start_row is None and end_row is None:
            return f"{start_letter}:{end_letter}"

        if start_row is None and end_row is not None:
            return f"{start_letter}1:{end_letter}{end_row}"

        if start_row is not None and end_row is None:
            raise Exception("End row must be provided if start row is provided.")

        return f"{start_letter}{start_row}:{end_letter}{end_row}"

    def __format_column_name(self, name) -> str:
        """
        Convert a string to snake case to make it snowflake column name compatible.
        """
        # replace all hypens with space and brackets with space
        name = name.replace("-", " ").replace("(", " ").replace(")", " ").replace("_", " ")

        # Remove all special characters except letters, numbers, and spaces
        name = re.sub(r'[^A-Za-z0-9 ]+', "", name)

        # Replace one or more spaces with a single underscore
        name = re.sub(r'\s+', "_", name.strip())

        # Add leading underscore if it starts with a digit
        if re.match(r'^\d', name):
            name = "_" + name

        if len(name) > 250:
            self.log.warning(f"Column name {name} is too long. Truncating to 250 characters.")
            name = name[:250]

        return name.upper()

    def __list_to_dict(self, data_list: list, start_row: int = 2) -> tuple:
        """
        Convert a list of lists to a list of dictionaries.
        Usinf zip_longest to handle cases where rows have different lengths due to null values.
        """
        if not data_list or len(data_list) < 2:
            return []

        keys_raw = data_list[0]
        keys = [self.__format_column_name(k) for k in keys_raw]
        data_rows = data_list[1:]

        result = []
        for idx, row in enumerate(data_rows, start=start_row):
            row_dict = dict(zip_longest(keys, row))
            row_dict["_row"] = idx
            result.append(row_dict)

        return result

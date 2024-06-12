import os
import csv
import logging
from datetime import datetime
from typing import List, Tuple, Iterable, Union, Optional

from airflow.models import Variable
from airflow.models.baseoperator import BaseOperator

from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import snowflake_connection


class SQLTestOperator(BaseOperator):

    ui_color = "#C6E9E0"
    date = datetime.utcnow().strftime("%Y%m%d")
    timestamp = datetime.utcnow().strftime("%Y-%m-%d_%H-%M-%S")
    home = Variable.get("dags_home")
    SQL_DIR = os.path.join(home, "sql", "tests")

    def __init__(
        self,
        test_folders: Union[str, List[str]],
        message_type: str = "sql",
        msg_header: Optional[str] = "",
        slack_channel: str = None,
        filename: str = None,
        **kwargs,
    ) -> None:
        """
        Send a slack message to a channel if a given sql query returns any records.

        arg: test_folders -> Folder/s to test under "../dags/sql/tests"
        type: str or List[str]

        arg: msg_header -> Message header. This will be shown on top of the content
        type: str

        arg: message_type -> What type of message to send. There are three types ``sql`` | ``text`` | ``csv``:
            ``sql``  -> Send the sql query
            ``text`` -> Send the returning records from the query as text
            ``csv``  -> Send the returning records from the query in a CSV file. It requires setting ``filename``
        type: str

        arg: filename -> Name of the CSV file. This is required if ``message_type = 'csv'``
        type: str

        slack_conn: Airflow connection name of the slack channel
        type: str
        """
        super().__init__(**kwargs)

        if type(test_folders) is str and test_folders.lower() == "all":
            self.test_folders = "all"
        elif type(test_folders) is str:
            self.test_folders = test_folders.split()
        elif isinstance(test_folders, Iterable) and type(test_folders) is not str:
            self.test_folders = test_folders
        else:
            raise ValueError(f"The value passed is not valid: {test_folders}")

        if message_type.lower() not in ("sql", "text", "csv"):
            raise ValueError('"message_type" must be "sql", "text" "csv"')

        self.file_date = datetime.utcnow().strftime("%Y%m%d")
        self.message_type = message_type.lower()
        self.msg_header = msg_header
        self.slack_channel = slack_channel
        self.output_filename = (
            str(filename) if str(filename).endswith(".csv") else f"{filename}.csv"
        )

    def execute(self, context) -> None:
        files = self._get_sql_files()

        if not files:
            logging.info("There are no files to test")
            return

        conn = snowflake_connection()
        try:
            for file in files:
                filename, extension = os.path.splitext(os.path.basename(file))
                with open(file, "r", encoding="utf-8") as f:
                    sql = f.read()

                header, rows = self._run_sql(sql, conn)
                if not rows:
                    continue

                logging.info("Test {} returned {} records".format(filename, len(rows)))

                if self.message_type == "sql":
                    self._sql_msg(filename.replace(extension, ""), rows, sql, context)
                elif self.message_type == "text":
                    self._text_msg(
                        filename.replace(extension, ""), header, rows, context
                    )
                elif self.message_type == "csv":
                    file_path = self._write_csv(
                        f"{filename}_qa_{self.date}.csv", header, rows
                    )
                    comment = self.msg_header.format(
                        filename=filename,
                        date=self.date,
                        timestamp=self.timestamp,
                        row_count=len(rows),
                    )
                    slack.send_file(
                        file_path=file_path, message=comment, channel=self.slack_channel
                    )

        except Exception as e:
            raise e
        finally:
            conn.close()
        return

    def _sql_msg(self, filename: str, rows: dict, sql: str, context: dict):
        msg = (
            self.msg_header.format(
                filename=filename,
                date=self.date,
                timestamp=self.timestamp,
                row_count=len(rows),
            )
            if self.msg_header
            else f":broken_heart: *Data integrity test _{filename}_ failed*"
        )

        msg += "\nThe test returned {} record".format(len(rows)) + (
            "s\n" if len(rows) > 1 else "\n"
        )
        # msg += f'```{sql}```'
        return slack.send_message(message=msg, context=context, channel=self.slack_channel)

    def _text_msg(self, filename: str, header: list, rows: List[tuple], context: dict):
        msg = (
            self.msg_header.format(
                filename=filename,
                date=self.date,
                timestamp=self.timestamp,
                row_count=len(rows),
            )
            + "\n"
        )

        if len(header) <= 5:
            return self._block_msg(msg, header, rows, context)

        msg += "```"
        msg += ", ".join(["Row"] + header) + "\n"

        for i, row in enumerate(rows):
            row = ", ".join(row)
            msg += f"{i+1}, {row}" + "\n"
        msg += "```"

        return slack.send_message(message=msg, context=context, channel=self.slack_channel)

    def _block_msg(self, msg: str, header: list, rows: List[tuple], context: dict):

        blocks = [
            {
                "type": "header",
                "text": {"type": "plain_text", "emoji": True, "text": msg},
            }
        ]

        for row in rows:
            fields = []
            for i, val in enumerate(row):
                fields.append({"type": "mrkdwn", "text": f"*{header[i]}*"})
                fields.append({"type": "plain_text", "text": val})

            blocks.append({"type": "section", "fields": fields})

        return slack.send_message(message=msg, context=context, channel=self.slack_channel, kwargs={"blocks": blocks})

    def _run_sql(self, sql: str, conn) -> Tuple[list, List[list]]:
        cur = conn.cursor()
        cur.execute(sql)
        header = [str(col[0]).title() for col in cur.description]

        rows = cur.fetchall()
        rows = [[str(val) for val in row] for row in rows]
        return header, rows

    def _write_csv(self, filename: str, header: str, rows: List[tuple]) -> str:
        file_path = os.path.join("/tmp", filename)

        with open(file_path, "w") as f:
            writer = csv.writer(f, quoting=csv.QUOTE_MINIMAL)
            writer.writerow(header)
            writer.writerows(rows)

        return file_path

    def _get_sql_files(self) -> List[str]:

        # Get all dirs if needed
        if type(self.test_folders) == str and self.test_folders.lower() == "all":

            self.test_folders = [
                d
                for d in os.listdir(self.SQL_DIR)
                if os.path.isdir(os.path.join(self.SQL_DIR, d))
            ]

            if not self.test_folders:
                self.test_folders = [self.SQL_DIR]

        # Get SQL files to test
        sql_files = []
        for folder in self.test_folders:
            folder_path = os.path.join(self.SQL_DIR, folder)

            for f in os.listdir(folder_path):
                file_path = os.path.join(folder_path, f)

                if os.path.isfile(file_path) and f.endswith(".sql"):
                    sql_files.append(file_path)

        return sql_files

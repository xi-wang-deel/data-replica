import os
import csv
import logging
from datetime import datetime
from typing import List, Tuple, Iterable, Union, Optional

from airflow.models import Variable
from airflow.models.baseoperator import BaseOperator

from slack_utils import send_slack_file, send_slack
from snowflake_utils import snowflake_connection


class SQLTestOperator(BaseOperator):

    ui_color = '#C6E9E0'
    DBT_HOME = Variable.get('dbt_home')
    SQL_DIR = os.path.join(DBT_HOME, 'sql_tests')

    def __init__(
        self, 
        test_folders: Union[str, List[str]],
        message_type: str='sql',
        msg_header: Optional[str]=None,
        slack_conn: str='slack_conn',
        filename: str=None,
        **kwargs
    ) -> None:
        """
        Send a slack message to a channel if a given sql query returns any records.

        arg: test_folders -> Folder/s to test under "dbt/sql_tests"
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

        if type(test_folders) is str and test_folders.lower() == 'all':
            self.test_folders = 'all'
        elif type(test_folders) is str:
            self.test_folders = test_folders.split()
        elif isinstance(test_folders, Iterable) and type(test_folders) is not str:
            self.test_folders = test_folders
        else:
            raise ValueError(f'The value passed is not valid: {test_folders}')

        if message_type.lower() not in ('sql', 'text', 'csv'):
            raise ValueError('"message_type" must be "sql", "text" "csv"')

        if message_type.lower() == 'csv' and filename is None:
            raise ValueError('"filename" must be set if message_type = "csv"')

        self.file_date = datetime.utcnow().strftime('%Y%m%d')
        self.message_type = message_type.lower()
        self.msg_header = msg_header
        self.slack_conn = slack_conn
        self.output_filename = str(filename) if str(filename).endswith('.csv') else f'{filename}.csv'


    def execute(self, context) -> None:
        files = self._get_sql_files()

        if not files: 
            logging.info('There are no files to test')
            return
        
        conn = snowflake_connection()
        try:
            for file in files:
                filename, extension = os.path.splitext(os.path.basename(file))
                with open(file, 'r', encoding='utf-8') as f:
                    sql = f.read()

                header, rows = self._run_sql(sql, conn)
                if not rows: continue

                logging.info('Test {} returned {} records'.format(filename, len(rows)))

                if self.message_type == 'sql': 
                    self._sql_msg(
                        filename.replace(extension, ''),
                        rows,
                        sql,
                        context
                    )
                elif self.message_type == 'text': 
                    self._text_msg(
                        filename.replace(extension, ''),
                        header,
                        rows,
                        context
                    )
                elif self.message_type == 'csv':
                    file_path = self._write_csv(header, rows)
                    msg = self.msg_header
                    send_slack_file(file_path, comment=msg, connections=self.slack_conn)

        except Exception as e:
            raise e
        finally:
            conn.close()
        return


    def _sql_msg(self, filename:str, rows:dict, sql:str, context:dict):
        msg = self.msg_header.format(filename=filename) if self.msg_header else f':broken_heart: *Data integrity test _{filename}_ failed*'
        msg += '\nThe test returned {} record'.format(len(rows)) + ('s\n' if len(rows) > 1 else '\n')
        msg += f'```{sql}```'
        return send_slack(msg, context, self.slack_conn)


    def _text_msg(self, filename:str, header:list, rows:List[tuple], context:dict):
        date = datetime.utcnow().strftime('%Y%m%d')
        timestamp = datetime.utcnow().strftime('%Y-%m-%d_%H-%M-%S')
        msg = (self.msg_header.format(filename=filename, date=date, timestamp=timestamp) + '\n' if self.msg_header else '')

        if len(header) <= 5:
            return self._block_msg(msg, header, rows, context)
        
        msg += '```'
        msg += ', '.join(['Row'] + header) + '\n'
        
        for i, row in enumerate(rows):
            row = ', '.join(row)
            msg += f'{i+1}, {row}' + '\n'
        msg += '```'

        return send_slack(msg, context, self.slack_conn)


    def _block_msg(self, msg:str, header:list, rows:List[tuple], context:dict):

        blocks = [{'type': 'header', 'text': {'type': 'plain_text', 'emoji': True, 'text': msg}}]

        for row in rows:
            fields = []
            for i, val in enumerate(row):
                fields.append({"type": "mrkdwn", "text": f'*{header[i]}*'})
                fields.append({"type": "plain_text", "text": val})

            blocks.append({'type': 'section', 'fields': fields})

        return send_slack(msg, context, self.slack_conn, {'blocks':blocks})


    def _run_sql(self, sql: str, conn) -> Tuple[list, List[list]]:
        cur = conn.cursor()
        cur.execute(sql)        
        header = [str(col[0]).title() for col in cur.description]

        rows = cur.fetchall()
        rows = [[str(val) for val in row] 
                          for row in rows]
        return header, rows


    def _write_csv(self, header: str, rows: List[tuple]) -> str:
        
        file_path = os.path.join('/tmp', self.output_filename)

        with open(file_path, 'w') as f:
            writer = csv.writer(f, quoting=csv.QUOTE_MINIMAL)
            writer.writerow(header)
            writer.writerows(rows)

        return file_path


    def _get_sql_files(self) -> List[str]:
        
        # Get all dirs if needed
        if type(self.test_folders) == str and self.test_folders.lower() == 'all':

            self.test_folders = [d for d in os.listdir(self.SQL_DIR)
                if os.path.isdir(os.path.join(self.SQL_DIR, d))]

            if not self.test_folders: self.test_folders = [self.SQL_DIR]

        # Get SQL files to test
        sql_files = []
        for folder in self.test_folders:
            folder_path = os.path.join(self.SQL_DIR, folder)

            for f in os.listdir(folder_path):
                file_path = os.path.join(folder_path, f)

                if os.path.isfile(file_path) and f[-4:] == '.sql':
                    sql_files.append(file_path)
                
        return sql_files
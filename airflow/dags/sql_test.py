import os
import csv
import logging
from datetime import datetime
from typing import List, Tuple, Iterable

from airflow.models import Variable
from airflow.models.baseoperator import BaseOperator

from slack_utils import send_slack_file, send_slack
from snowflake_utils import snowflake_connection


class SQLTestOperator(BaseOperator):

    ui_color = '#C6E9E0'

    OUTPUT_FILENAME = 'data_quality_checks'
    DBT_HOME = Variable.get('dbt_home')
    SQL_DIR = os.path.join(DBT_HOME, 'sql_tests')

    def __init__(self, test_folders: Iterable=None, **kwargs) -> None:
        super().__init__(**kwargs)

        if not test_folders or (type(test_folders) is str and test_folders.lower() == 'all'):
            self.test_folders = 'all'
        elif type(test_folders) is str:
            self.test_folders = test_folders.split()
        elif isinstance(test_folders, Iterable):
            self.test_folders = test_folders
        else:
            raise ValueError(f'The value passed is not valid: {test_folders}')

        self.file_date = datetime.utcnow().strftime('%Y%m%d')


    def execute(self, context) -> None:
        conn = snowflake_connection()
        files = self._get_sql_files()

        if not files: 
            logging.info('There are no files to test')
            conn.close()
            return
        
        try:
            for file in files:
                filename, extension = os.path.splitext(os.path.basename(file))
                with open(filename, 'r', encoding='utf-8') as f:
                    sql = f.read()

                header, rows = self._run_sql(sql, conn)
                if not rows: continue

                msg = f':broken_heart: *Data integrity test {send_slack(msg)} faild*\n'
                msg += 'The test returned {} record'.format(len(rows)) + ('s\n' if len(rows) > 1 else '\n')
                msg += f'```{sql}```'
                send_slack(msg)

                # file_path = self._write_csv(filename, header, rows)
        except Exception as e:
            raise e
        finally:
            conn.close()

        # default_msg = f'Here are the data quaility tests for {self.file_date}'
        # send_slack_file(file_path, comment=Variable.get('data_quality_slack_msg', default_msg))
        return


    def _run_sql(self, sql: str, conn) -> Tuple[list, list]:
        cur = conn.cursor()
        cur.execute(sql)        
        header = [col[0] for col in cur.description]
        rows = cur.fetchall()

        return header, rows


    def _write_csv(self, filename: str, header: str, rows: List[tuple]) -> str:
        
        file_path = os.path.join('/tmp', f'{self.OUTPUT_FILENAME}_{self.file_date}.csv')

        with open(file_path, 'a') as f:
            writer = csv.writer(f)
            writer.writerow([filename])
            writer.writerow(header)
            writer.writerows(rows)
            writer.writerow('\n')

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
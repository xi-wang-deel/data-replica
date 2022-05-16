import os
import logging
from datetime import datetime, timezone
from typing import Any, Dict, List, Tuple
from airflow.models.baseoperator import BaseOperator
from snowflake.connector.errors import ProgrammingError

from snowflake_utils import snowflake_connection
from aws_utils import (
    S3Interface,
    aws_secret,
    prep_copy_file
)
from airflow_utils import (
    make_request,
    write_dict_csv
)


class VitallyOpperator(BaseOperator):

    tables = {}
    base_url = 'https://rest.vitally.io/resources'


    def execute(self, context: dict):
        [self._fetch_records(endpoint) for endpoint in ['notes', 'tasks', 'conversations']]

        if not self.tables:
            logging.info('There is no new data to process')
            return

        s3 = S3Interface()
        csv_files = [write_dict_csv(f'{name}.csv', data) for name, data in self.tables.items()]
        copy_sql = prep_copy_file(s3, csv_files, 'vitally')

        return copy_sql


    def _fetch_records(self, endpoint: str):
        headers = {
            'Authorization': aws_secret('VITALLY_AUTH_HEADER')
        }
        last_updated_at = self._get_last_updated_at(f'vitally_{endpoint}')
        cursor = ''

        while cursor is not None:
            endpoint_url = f'{self.base_url}/{endpoint}?limit=100{cursor}'
            logging.info(f'Calling URL {endpoint_url}')

            r: dict = make_request(endpoint_url, headers=headers).json()
            cursor = r.get('next')
            cursor = f'&from={cursor}' if cursor is not None else None

            for result in r.get('results'):
                result: Dict[str, Any] = result

                updated_at = datetime.strptime(result['updatedAt'], '%Y-%m-%dT%H:%M:%S.%fZ')
                if last_updated_at >= updated_at.replace(tzinfo=timezone.utc):
                    cursor = None
                    break

                table_names = self._get_tables(list(result.keys()))
                [self._holder(f'vitally_{table}', result.pop(table))
                    for table in table_names]

                self._holder(f'vitally_{endpoint}', result)
        return


    def _get_last_updated_at(self, table_name: str) -> datetime:
        db = os.getenv('SNOWFLAKE_TRANSFORMATION_DB')
        qry = f'select max(updated_at) from {db}.dbt_vitally.{table_name}'

        with snowflake_connection() as con:
            try:
                last_updated_at = con.cursor().execute(qry).fetchone()[0]
            except ProgrammingError as e:
                logging.error(f'Table {table_name} was not found. Using dummy updated date')
                last_updated_at = datetime.strptime('2000-01-01T00:00:00.000Z', '%Y-%m-%dT%H:%M:%S.%fZ').replace(tzinfo=timezone.utc)

        return last_updated_at


    def _get_tables(self, source_keys: List[str]) -> List[str]:
        tables, keys = [], []
        for key in source_keys:  
            if key in keys:
                continue

            for val in source_keys:      
                if val == key:
                    continue

                if val.startswith(key) and val.lower().endswith('id'):
                    tables.append(key)
                    keys.append(val)
                    break

        return tables


    def _holder(self, table_name: str, data: dict):
        if not data:
            return

        table_name, data = self._process_endpoint(table_name, data)

        self.tables.setdefault(table_name, {'headers': set(), 'rows': []})['headers'].update(data.keys())
        self.tables[table_name]['rows'].append(data)
        return


    def _process_endpoint(self, endpoint_name: str, data: dict) -> Tuple[str, dict]:
        short_ep = endpoint_name.replace('vitally_', '')
        dup_cols = ['mrr', 'name']

        if short_ep in ('account', 'notes'):
            traits = data.pop('traits') if 'traits' in data else {}
            [d.pop(col) for d in [data, traits] for col in dup_cols if col in d]
            return endpoint_name, {**data, **traits}

        if short_ep in ('assignedTo', 'completedBy', 'author'):
            return 'vitally_user', data

        else:
            return endpoint_name, data
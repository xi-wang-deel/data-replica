import os
import csv
import logging
from datetime import datetime
from typing import List, Tuple, Iterable

from airflow.models import Variable
from airflow.models.baseoperator import BaseOperator

from slack_utils import send_slack_file
from aws_utils import (
    S3Interface,
    aws_secret
)
from utils import (
    snowflake_connection,
    make_request,
    write_dict_csv
)


class ZendeskApiOperator(BaseOperator):
    con = snowflake_connection()
    s3 = S3Interface()

    ZENDES_USER = aws_secret('DATA_EMAIL')
    ZENDES_PSWD = aws_secret('ZENDESK_PASSWORD')
    AUDIT_TABLE_NAME = 'zd_ticket_audit'
    JIRA_TABLE_NAME = 'zd_ticket_jira'

    def __init__(self, dataset: str, **kwargs):
        super().__init__(**kwargs)
        
        self.dataset = dataset
        self.base_url = 'https://letsdeel.zendesk.com/api/v2'


    def execute(self, context) -> None:
        if self.dataset == 'audits':
            data = self._get_audits()
            csv_files = set(write_dict_csv(f'{self.AUDIT_TABLE_NAME}_{name}.csv'.replace('_.', '.'), data) 
                for name, data in data.items())

        elif self.dataset == 'jira_links':
            data = self._get_jira_links()
            csv_files = [write_dict_csv(self.JIRA_TABLE_NAME + '.csv', data)]

        else:
            raise ValueError(f'The dataset provided "{self.dataset}" is invalid')

        # Save and load into Snowflake
        copy_sql = 'use schema api;'
        for file_path in csv_files:
            self.s3.archive(file_path, 'zendesk')
            self.s3.stage(file_path)
            
            filename = os.path.basename(file_path)
            table_name = filename.replace('.csv', '')
            headers = self._get_csv_headers(file_path)

            copy_sql += f"""
                truncate table raw.api.{table_name};

                copy into raw.api.{table_name}({headers})
                from @s3_stage/{filename}
                file_format = (format_name = csv_format skip_header = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"');
            """  

        Variable.set('zd_copy_' + self.dataset, copy_sql)
        self.con.close()
        return


    def _get_audits(self):
    
        rerun_id = Variable.get('zendesk_api_rerun_ticket_id', None)

        if not rerun_id:
            endpoint_url = self.base_url + '/ticket_audits'
            stop_date = self.get_last_audit_date()
        else:
            logging.info(f'Rerunning Ticket ID: {rerun_id}')
            Variable.set('zendesk_api_rerun_ticket_id', '')
            endpoint_url = f'{self.base_url}/tickets/{rerun_id}/audits'
            stop_date = datetime.now() # This will only work if there is no more than one page to process

        audit_date = datetime.now()
        holder = self._record_holder() 
        cnt = 1
        while endpoint_url and audit_date >= stop_date:   

            audits = make_request(endpoint_url, auth=(self.ZENDES_USER, self.ZENDES_PSWD)).json()
            endpoint_url = audits.get('before_url')
            after_url = audits.get('after_url')    

            logging.info(f'Looking at page {cnt} from the Zendek API. {endpoint_url}')  

            for audit in audits['audits']:
        
                has_history = False
                audit_date = datetime.strptime(audit['created_at'], '%Y-%m-%dT%H:%M:%SZ')
                id_fields = {
                    'audit_id': audit['id'],
                    'ticket_id': audit['ticket_id'],
                }

                for event in audit['events']:

                    event_values = event.get('value')
                    if not event_values or type(event_values) != dict or not event_values.get('history'):
                        continue
                    
                    if not has_history: has_history = True

                    extra = {
                        **id_fields,
                        'event_id': event['id'],
                        'event_type': event.get('type'),
                        'visitor_id': event_values.get('visitor_id'),
                        'chat_id': event_values.get('chat_id'),
                        'tags': str(event_values.get('tags')),
                    }
                    [holder('event_history', {**extra, **e}) for e in event_values['history']]

                # Create other files if the audit has "history"
                if not has_history:
                    continue

                audit_keys = ['audit_id', 'ticket_id', 'created_at', 'author_id', 'channel']
                audit_vals = [audit['id'], audit['ticket_id'], audit['created_at'], audit['author_id'], audit['via']['channel']]
                audit_tables = holder('', dict(zip(audit_keys, audit_vals)))

            cnt +=1
        return audit_tables

    def _record_holder(self):
        records = dict()

        def add_record(key_name:str, data: dict) -> dict:
            records.setdefault(key_name, {'headers': set(), 'rows': []})['headers'].update(data.keys())
            records[key_name]['rows'].append(data)

            return records
        return add_record

    def _get_jira_links(self) -> dict:
        if Variable.get('zendesk_jira_full_load', None):
            endpoint_url = self.base_url + '/jira/links'
            Variable.set('zendesk_jira_full_load', '')
        else:
            last_id = self._get_last_ticket_id()
            endpoint_url = f'{self.base_url}/jira/links?page[after]={last_id}'

        data = []
        while endpoint_url:
            links = make_request(endpoint_url, auth=(self.ZENDES_USER, self.ZENDES_PSWD)).json()
            endpoint_url = links['meta'].get('after_cursor')
            data += links.get('links')

        if data:
            return {
                'headers': data[0].keys(),
                'rows': data
            }
        return

    def _get_last_audit_date(self) -> datetime:
        # Query Snowflake to get the max audit date to use as a stopping point
        target_db = os.getenv("SNOWFLAKE_TRANSFORMATION_DB")
        qry = f"""
            select 
                to_varchar(ifnull(max(created_at), '2010-01-01'),'yyyy-mm-dd hh:mm:ss') 
            from {target_db}.dbt_zendesk.{self.AUDIT_TABLE_NAME};
        """
        max_date = self.con.cursor().execute(qry).fetchone()[0]

        logging.info(f'Using max audit date as: {max_date}')
        return datetime.strptime(max_date, '%Y-%m-%d %H:%M:%S')

    def _get_last_ticket_id(self) -> str:
        """Get the ID of the oldest open ticket"""
        ana_db = os.getenv("SNOWFLAKE_ANALYTICS_DB")
        # Make table name into var
        qry = f"""
            select id
            from 
                {ana_db}.dbt_zendesk_support.zd_tickets
            where
                status in ('hold', 'open', 'pending', 'new')
            order by created_at
            limit 1
        """
        id = self.con.cursor().execute(qry).fetchone()[0]
        return id
        
    def _get_csv_headers(self, file_path: str) -> str:
        with open(file_path, 'r') as f:
            headers = f.readline()

        return headers.rstrip('\n').upper()
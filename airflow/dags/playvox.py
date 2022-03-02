import os
import logging
from airflow.models import Variable
from airflow.models.baseoperator import BaseOperator

from snowflake_utils import snowflake_connection
from aws_utils import (
    S3Interface,
    aws_secret,
    prep_copy_file
)
from utils import (
    make_request,
    write_dict_csv
)


class PlayvoxOperator(BaseOperator):

    def __init__(self, **kwargs):
        super().__init__(**kwargs)

        self.base_url = 'https://deel.playvox.com/api/v1/'
        self.tables = dict()


    def execute(self, context):

        self._hold_evalutions()
        if not self.tables:
            logging.info('There is no new data to process')
            return

        s3 = S3Interface()
        csv_files = [write_dict_csv(f'{name}.csv', data) for name, data in self.tables.items()]
        copy_sql = prep_copy_file(s3, csv_files, 'playvox')
        
        Variable.set('playvox_copy_evaluations', copy_sql)
        return


    def _holder(self, key_name:str, data: dict):
        self.tables.setdefault(key_name, {'headers': set(), 'rows': []})['headers'].update(data.keys())
        self.tables[key_name]['rows'].append(data)
        
        return


    def _hold_evalutions(self):

        user = aws_secret('PLAYVOX_USER')
        key = aws_secret('PLAYVOX_KEY')

        last_update_date = self._get_last_updated()
        next_page = 1

        while next_page:
            
            logging.info(f'Fetching data from page {next_page}')

            endpoint = f'{self.base_url}evaluations?page={next_page}' + '&query={"updated_at":{"$gt":"' + str(last_update_date) + '"}}'
            evaluations = make_request(endpoint, auth=(user, key)).json()

            if evaluations['success'] == False:
                raise NotImplementedError

            next_page = evaluations.get('next_page')

            for evaluation in evaluations['result']:

                sections = evaluation.get('sections')
                self._hold_sections(evaluation['_id'], sections)

                if sections:
                    del evaluation['sections']

                self._holder('playvox_evaluations', evaluation)
        return


    def _hold_sections(self, evaluation_id: str, sections: dict):
        
        if not sections:
            return

        for section in sections:
            extra_ids = {'evaluation_id': evaluation_id, 'section_id': section['_id']}

            for filed in ('answers', 'custom_fields'):
                if filed in section:
                    if len(section.get(filed)) > 0:
                        [self._holder(f'playvox_{filed}', {**extra_ids, **s}) for s in section[filed]]

                    del section[filed]

            self._holder('playvox_sections', {**{'evaluation_id': evaluation_id}, **section})
        return 


    def _get_last_updated(self) -> str:
        target_db = os.getenv("SNOWFLAKE_TRANSFORMATION_DB")
        qry = f"""
            select 
                to_varchar(ifnull(max(updated_at), '2010-01-01'), 'yyyy-mm-ddThh:mm:ssZ') 
            from {target_db}.dbt_playvox.playvox_evaluations;
        """
        con = snowflake_connection()
        max_date = con.cursor().execute(qry).fetchone()[0]
        con.close()

        logging.info(f'Using max updated date as: {max_date}')
        return max_date

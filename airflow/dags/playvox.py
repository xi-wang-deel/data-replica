import os
import logging
from airflow.models import Variable
from airflow.models.baseoperator import BaseOperator
from snowflake.connector.errors import ProgrammingError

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

        endpoints = ['evaluations', 'users']
        [self._hold_endpoint(endpoint)
            for endpoint in endpoints]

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


    def _hold_endpoint(self, endpoint_name: str):

        user = aws_secret('PLAYVOX_USER')
        key = aws_secret('PLAYVOX_KEY')

        last_update_date = self._get_last_updated_date(endpoint_name)
        next_page = 1

        while next_page:
            
            endpoint = f'{self.base_url}{endpoint_name}?page={next_page}' + '&query={"updated_at":{"$gt":"' + str(last_update_date) + '"}}'
            logging.info(f'Fetching data from {endpoint}')
    
            resuts = make_request(endpoint, auth=(user, key)).json()
            if resuts['success'] == False:
                raise Exception('The API request to {} failed. {}'.format(endpoint, resuts['error']))

            next_page = resuts.get('next_page')

            for result in resuts['result']:

                sections = result.get('sections')
                self._hold_sections(result['_id'], sections)
                if sections: del result['sections']

                self._holder(f'playvox_{endpoint_name}', result)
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


    def _get_last_updated_date(self, table_name: str) -> str:
        target_db = os.getenv("SNOWFLAKE_TRANSFORMATION_DB")
        qry = f"""
            select 
                to_varchar(ifnull(max(updated_at), '2010-01-01'), 'yyyy-mm-ddThh:mm:ssZ') 
            from {target_db}.dbt_playvox.playvox_{table_name};
        """
        con = snowflake_connection()
        try:
            max_date = con.cursor().execute(qry).fetchone()[0]
        except ProgrammingError as e:
            if e.errno == 2003:
                logging.error(e)
                max_date = '2010-01-01T00:01:00Z'
            else:
                raise e
        finally:
            con.close()

        logging.info(f'Using max updated date {max_date} from playvox_{table_name}')
        return max_date
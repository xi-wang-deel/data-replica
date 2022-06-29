import datetime
import logging
from airflow.models import Variable
from airflow.decorators import dag, task

from slack_utils import slack_alert
from snowflake_utils import snowflake_connection


get_long_queries_by_warehouse = """select
            query_id,
            user_name,
            warehouse_name,
            start_time,
            datediff(second, start_time, current_timestamp) as total_elasped_time_in_seconds
        from
            table(SNOWFLAKE.INFORMATION_SCHEMA.QUERY_HISTORY_BY_WAREHOUSE(
                WAREHOUSE_NAME => '{1}',
                END_TIME_RANGE_START => dateadd(second, -{0}, current_timestamp)))
        where
            EXECUTION_STATUS = 'RUNNING'
            and start_time < dateadd(second, -{0}, current_timestamp())"""

destroy_query_by_id = """select SYSTEM$CANCEL_QUERY({0})"""

default_args = {
    'owner': 'Bilal',
    'depends_on_past': False,
    'on_failure_callback': slack_alert,
    'start_date': datetime.datetime(2022, 6, 15),
}


@dag('long_running_queries_killer_dag', schedule_interval='0 */1 * * *', default_args=default_args, catchup=False)
def long_running_queries_killer_dag():

    @task
    def destroy_long_queries():
        long_queries_dict = Variable.get(
            'long_queries_dict', deserialize_json=True)
        threshold = str(int(long_queries_dict['threshold']) *
                        60 if long_queries_dict['threshold'] else 3600)
        name = long_queries_dict['name'] if long_queries_dict['name'] else 'TRANSFORMING'
        query = get_long_queries_by_warehouse.format(threshold, name)

        
        logging.info("The get_long_queries query -> " + query)

        query_ids = []

        with snowflake_connection('dbt') as con:
            for rec in con.cursor().execute(query).fetchall(): 
                results = con.cursor().execute(destroy_query_by_id.format(rec[0])).fetchall()
                logging.info(results[0])



    destroy_long_queries()


dag = long_running_queries_killer_dag()

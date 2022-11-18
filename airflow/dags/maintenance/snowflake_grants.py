import datetime
from airflow import DAG
from airflow.models import Variable
from airflow.operators.dummy_operator import DummyOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from slack_utils import slack_alert



DBS = Variable.get('snowflake_grant_dbs', deserialize_json=True)
default_args = {
    'on_failure_callback': slack_alert,
    'start_date': datetime.datetime(2022,11,13)
}

dag = DAG(
    dag_id='snowflake_grants',
    default_args=default_args,
    schedule_interval='@hourly',
    tags= ['maintenance', 'snowflake', 'grants'],
    description='Grant ownership of tables, schemas, views, functions (Alt of future grants)',
    catchup=False,
)


start_task = DummyOperator(
    task_id='start', 
    dag=dag
)

grant_sql = """

    grant usage on all schemas in database {db} to role {role};
    grant select on all tables in database {db} to role {role};
    grant select on all views in database {db} to role {role};

"""

for db, roles in DBS.items():
    for role in roles.split(','):

        start_task >> SnowflakeOperator(
            task_id='grants_' + db + '_' + role,
            dag=dag, 
            snowflake_conn_id='snowflake_conn', 
            sql=grant_sql.format(db=db,role=role)
        )


    # grant usage on all schemas in database dev_{db} to role transformer;
    # grant all on all tables in database dev_{db} to role transformer;
    # grant all on all views in database dev_{db} to role transformer;
    # grant all on all functions in database dev_{db} to transformer;
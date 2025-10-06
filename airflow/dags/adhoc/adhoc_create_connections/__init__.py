import datetime
import logging
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow import settings
from airflow.models import Connection
from airflow.models import Variable
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name

from deel_custom_packages.utils.aws_utils import Secrets


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime.datetime(2023, 9, 9),
}
snowflake_secret_name = "deel-data-platform-snowflake"


def create_slack_connections():
    slack_conns = Variable.get("slack_connections", deserialize_json=True)
    for conn_id, pass_detail in slack_conns.items():
        try:
            conn = Connection(
                conn_id=conn_id,
                conn_type="HTTP",
                host="https://hooks.slack.com/services",
                password=pass_detail,
            )  # create a connection object
            session = settings.Session()  # get the session
            session.add(conn)
            session.commit()
        except Exception as e:
            logging.error(e)
            continue
    return


def create_snowflake_connections():
    conns = Variable.get("snowflake_connections", deserialize_json=True)
    for conn_id, details in conns.items():
        try:
            extras = details["extra"]
            logging.info(details)
            logging.info(details["extra"])
            if conn_id in ("snowflake_dbt_conn"):
                if "private_key_content" in extras:
                    extras["private_key_content"] = Secrets.get_secret(
                        secret_id=extras["private_key_content"], secret_name=snowflake_secret_name
                    )
                    # extras['private_key_content'] = extras['private_key_content']
                if "private_key_path" in extras:
                    extras["private_key_path"] = Secrets.get_secret(
                        secret_id=extras["private_key_path"], secret_name=snowflake_secret_name
                    )
                    # extras['private_key_path'] = extras['private_key_path']
                if "password" in details:
                    details["password"] = Secrets.get_secret(
                        secret_id=details["password"], secret_name=snowflake_secret_name
                    )
                    # details['password'] = details['password']
                conn = Connection(
                    conn_id=conn_id,
                    conn_type="snowflake",
                    login=details["login"],
                    password=details["password"],
                    extra=extras,
                )  # create a connection object
                session = settings.Session()  # get the session
                session.add(conn)
                session.commit()
            else:
                conn = Connection(
                    conn_id=conn_id,
                    conn_type="snowflake",
                    login=details["login"],
                    password=details["password"],
                    extra=extras,
                )  # create a connection object
                session = settings.Session()  # get the session
                session.add(conn)
                session.commit()
        except Exception as e:
            logging.error(e)

    return


dag = DAG(
    dag_id=get_current_folder_name(),  # adhoc_create_connections
    schedule_interval=None,
    tags=["manual", "connections", "adhoc"],
    default_args=default_args,
    description="Adhoc dag loads, manual executions only",
    catchup=False,
)

create_conn_slack = PythonOperator(
    dag=dag, task_id="create_conn_slack", python_callable=create_slack_connections
)

create_conn_snowflake = PythonOperator(
    dag=dag,
    task_id="create_conn_snowflake",
    python_callable=create_snowflake_connections,
)

create_conn_slack >> create_conn_snowflake

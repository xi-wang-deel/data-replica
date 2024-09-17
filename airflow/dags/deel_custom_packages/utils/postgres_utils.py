from airflow import AirflowException
from deel_custom_packages.utils.aws_utils import Secrets
from psycopg2 import Error
import logging
import pandas.io.sql as sqlio
import psycopg2


def create_conn():
    """
    Create a postgres connection
    """
    conn = psycopg2.connect(
        user=Secrets.get_secret("DEEL_POSTGRES_USER"),
        password=Secrets.get_secret("DEEL_POSTGRES_PASSWORD"),
        host=Secrets.get_secret("DEEL_POSTGRES_HOST"),
        port=Secrets.get_secret("DEEL_POSTGRES_PORT"),
        database=Secrets.get_secret("DEEL_POSTGRES_DB"),
    )

    return conn


def execute_sql(
    query, has_results: bool = False, message: str = "SQL successfully executed"
):
    """
    connect to postgres DB and execute the query/queries provided. If a single query is provided, it is executed and
    a dataframe returned if has_results = True. If a list of queries is provided, they are all run in the same session.
    """
    try:
        # Establish a connection to the Postgres database
        conn = create_conn()
        cur = conn.cursor()

        if isinstance(query, str):
            if has_results:
                # return query results as a dataframe
                logging.info(f"Executing query with results: {query}")
                df = sqlio.read_sql_query(query, conn)

                return df

            else:
                # execute the SQL statement and commit
                logging.info(f"Executing query: {query}")
                cur.execute(query)
                conn.commit()

        elif isinstance(query, list):
            logging.info(f"preparing to run {len(query)} queries...")
            for idx, qry in enumerate(query):
                logging.info(f"Executing query {idx+1}/{len(query)}: {qry}")
                cur.execute(qry)
            conn.commit()
            logging.info("Queries successfully executed and committed")

        else:
            raise ValueError("query is neither a string or a list of strings")

    except (Exception, Error) as error:
        cur.close()
        conn.close()
        raise AirflowException("Error: ", error)

    finally:
        # Close the database connection
        cur.close()
        conn.close()
        if not has_results:
            print(message)

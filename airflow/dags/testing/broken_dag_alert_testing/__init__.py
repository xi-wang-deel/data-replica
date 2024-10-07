import logging

from airflow.decorators import dag, task

import deel_wrong_packages  # On purpose to test import error alerts


@dag(
    dag_id="broken-dag"
)
def main():

    @task
    def start():
        deel_wrong_packages.start()
        logging.info("Staring ML Model Infer Workflow")

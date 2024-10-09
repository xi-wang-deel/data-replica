from airflow.decorators import dag, task

import wrong_deel_package


@dag(
    dag_id="testing_broken_dag"
)
def main():

    @task
    def start():
        wrong_deel_package.dummy()
        print("Testing Broken DAG")


main()

from airflow import DAG
from airflow.hooks.base import BaseHook
from airflow.models.dagbag import DagBag


class AirflowHook(BaseHook):

    def get_airflow_dags(
        self,
        dag_folder: str = None,
        read_dags_from_db: bool = True,
        include_examples: bool = False
    ) -> dict[str, DAG]:
        """
            Finds for Airflow's instance existing DAGs and get them
            from python files as well as from Airflow DB depending on
            the value of the flag get_from_db.

            Args:
                dag_folder (str): A string value containing the default Airflow's DAG folder,
                                  if None, it will assume the directory specified at Airflow's
                                  configuration file. Default: None.
                read_dags_from_db (bool): A boolean value that indicates if the Dags should be fetch from
                                         Airflow DB, when False, the Dags will fetch from DagBag Python
                                         files. Default: True
                include_examples (bool): A boolean value that indicates if the retrieved Dags must include
                                         example Dags.

            Returns:
                A dictionary containing dag objects
        """
        self.log.info("AirflowHook.get_dags Fetching Airflow Dags information.")

        airflow_dag_bag = DagBag(
            dag_folder=dag_folder,
            include_examples=include_examples,
            read_dags_from_db=read_dags_from_db
        )

        if read_dags_from_db:
            self.log.info("Fetching Airflow DAGs from Airflow PostgreSQL db.")
            airflow_dag_bag.collect_dags_from_db()
        else:
            self.log.info("Fetching Airflow DAGs from Airflow Dag's Python files.")
            airflow_dag_bag.collect_dags()

        return airflow_dag_bag.dags

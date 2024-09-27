import logging

from airflow.decorators import dag, task

from deel_custom_packages.utils.os_utils import get_current_folder_name

from ml.config import dag_default_args, tags


@dag(
    dag_id=get_current_folder_name(),  # contractors_withdrawal_forecast_inference
    schedule="0 10 * * *",  # Daily at 10AM UTC
    default_args=dag_default_args,
    tags=tags
)
def main():

    @task
    def start():
        logging.info("Staring ML Model Infer Workflow")

    @task.virtualenv(
        requirements="ml_requirements.txt",
        system_site_packages=True
    )
    def infer():
        from airflow.models.connection import Connection
        from ml.contractors_withdrawal_forecast.infer import Infer
        from deel_custom_packages.utils.aws_utils import Secrets

        snowflake_connection = Connection.get_connection_from_secrets("snowflake_conn")
        snowflake_connection_extras = snowflake_connection.extra_dejson

        snowflake_credentials = {
            "username": snowflake_connection.login,
            "password": snowflake_connection.password,
            "private_key_path": snowflake_connection_extras["private_key_file"],
            "account": f"{snowflake_connection_extras['account']}.{snowflake_connection_extras['region']}",
            "warehouse": "DEV",  # A temporary role due to the current target of connection.
            "role": "DEVELOPER"  # A temporary role due to the current target of connection.
        }

        model_infer_engine = Infer(
            snowflake_credentials=snowflake_credentials,
            s3_models_path=Secrets.get_secret("ML_S3_MODELS_PATH")
        )

        model_infer_engine.run()

    @task
    def end():
        logging.info("Finishing ML Model Infer Workflow")

    start() >> infer() >> end()


main()

import logging

from airflow.decorators import dag, task

from deel_custom_packages.utils.os_utils import get_current_folder_name

from ml.config import dag_default_args, tags, requirements, venv_cache_path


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
        requirements=requirements,
        system_site_packages=True,
        pip_install_options=["--no-cache-dir"],
        venv_cache_path=venv_cache_path
    )
    def infer():
        from deel_custom_packages.utils.aws_utils import Secrets
        from ml.contractors_withdrawal_forecast.infer import Infer
        from ml.config import get_snowflake_credentials

        model_infer_engine = Infer(
            snowflake_credentials=get_snowflake_credentials(),
            s3_models_path=Secrets.get_secret("ML_S3_MODELS_PATH")
        )

        model_infer_engine.run()

    @task
    def end():
        logging.info("Finishing ML Model Infer Workflow")

    start() >> infer() >> end()


main()

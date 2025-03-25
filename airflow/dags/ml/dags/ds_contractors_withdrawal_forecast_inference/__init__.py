import logging

from airflow.decorators import dag, task
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from deel_custom_packages.utils.os_utils import get_current_folder_name

from ml.config import dag_default_args, tags, requirements, venv_cache_path


@dag(
    dag_id=get_current_folder_name(),  # contractors_withdrawal_forecast_inference
    schedule="0 10 * * *",  # Daily at 10AM UTC
    default_args=dag_default_args,
    tags=tags,
    catchup=False,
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

    create_table_daily_payout = SnowflakeOperator(
        task_id="create_table_daily_payout",
        snowflake_conn_id="snowflake_load_conn",
        sql="sql/create_table_daily_payout.sql"
    )

    create_table_daily_payin = SnowflakeOperator(
        task_id="create_table_daily_payin",
        snowflake_conn_id="snowflake_load_conn",
        sql="sql/create_table_daily_payin.sql"
    )

    create_table_monthly_payout = SnowflakeOperator(
        task_id="create_table_monthly_payout",
        snowflake_conn_id="snowflake_load_conn",
        sql="sql/create_table_monthly_payout.sql"
    )

    @task
    def end():
        logging.info("Finishing ML Model Infer Workflow")

    start() >> infer() >> [create_table_daily_payout, create_table_daily_payin, create_table_monthly_payout] >> end()


main()

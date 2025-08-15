import logging

from airflow.decorators import dag, task
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from deel_custom_packages.utils.os_utils import get_current_folder_name

from ml.config import dag_default_args, tags


@dag(
    dag_id=get_current_folder_name(),  # ds_contractors_withdrawal_forecast_summary
    schedule="0 13 * * *",  # Daily at 1PM UTC
    default_args=dag_default_args,
    tags=tags,
    catchup=False,
)
def main():

    @task
    def start():
        logging.info("Staring ML Model Infer Workflow")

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

    start() >> [create_table_daily_payout, create_table_daily_payin, create_table_monthly_payout] >> end()


main()

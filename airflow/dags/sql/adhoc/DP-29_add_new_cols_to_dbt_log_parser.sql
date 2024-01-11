alter table raw.airflow.dbt_log_parser add RUN_TYPE VARCHAR;
alter table raw.airflow.dbt_log_parser add DAG_EXECUTION_AT timestamp_ntz;

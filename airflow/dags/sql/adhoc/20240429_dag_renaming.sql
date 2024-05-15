drop table if exists raw.airflow.dag_renaming;

create table raw.airflow.dag_renaming (
    old_dag_id VARCHAR,
    new_dag_id VARCHAR
)
;

INSERT INTO raw.airflow.dag_renaming (old_dag_id, new_dag_id)
VALUES 
    ('attribution_model', 'dbt_attribution_model'),
    ('bi_daily', 'dbt_core_bi_daily'),
    ('customer_support', 'dbt_core_customer_support'),
    ('dags_info', 'airflow_dags_info'),
    ('deel_databases', 'dbt_core_deel_databases'),
    ('deel_databases_quick_sync', 'dbt_deel_databases_quick_sync'),
    ('eor_ftp', 'send_eor_ftp'),
    ('forex_load', 'read_forex_s3'),
    ('front', 'dbt_front'),
    ('gainsight', 'dbt_gainsight'),
    ('github', 'dbt_github'),
    ('jira', 'dbt_jira'),
    ('jira_api_audit_logs', 'read_jira_audit_logs_api'),
    ('jira_api_custom_field_values', 'read_jira_custom_field_values_api'),
    ('jira_api_users', 'read_jira_useres_api'),
    ('legalpad_models', 'dbt_legalpad_models'),
    ('legalpad_product', 'dbt_legalpad_product'),
    ('load_audit_logs', 'read_audit_logs_postgres'),
    ('mail_db', 'dbt_mail_db'),
    ('mailing_tool', 'dbt_mailing_tool'),
    ('midnight', 'dbt_core_midnight'),
    ('ml', 'dbt_ml'),
    ('monthly', 'dbt_monthly'),
    ('new_deel_columns', 'read_new_deel_columns'),
    ('OKRs', 'dbt_okrs'),
    ('people_analytics', 'dbt_people_analytics'),
    ('psps', 'dbt_psps'),
    ('quarterly', 'dbt_quarterly'),
    ('refresh_dbt_docs', 'dbt_refresh_dbt_docs'),
    ('s3_unload_coralogix', 'send_coralogix_s3'),
    ('s3_unload_daily', 'send_fincrime_s3'),
    ('s3_unload_monthly', 'send_client_scoring_s3'),
    ('sandbox_environments', 'snowflake_sandbox_environments'),
    ('sorted_databases', 'dbt_sorted_databases'),
    ('sys_checks', 'airflow_sys_checks'),
    ('table_repartitioning', 'snowflake_table_repartitioning'),
    ('temp_monthly', 'dbt_temp_monthly'),
    ('testo', 'test_testo'),
    ('twice_a_day', 'dbt_twice_a_day'),
    ('weekly', 'dbt_weekly'),
    ('zavyy', 'dbt_zavvy')
;

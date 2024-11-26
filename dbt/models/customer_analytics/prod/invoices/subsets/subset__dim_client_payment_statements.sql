-- subset__dim_client_payment_statements.sql

{{
  config(
    materialized = 'dynamic_table',
    on_configuration_change = 'apply',
    target_lag = '2 hours',
    snowflake_warehouse = 'TRANSFORMING_S',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_invoices',
    tags = ['ddd', 'ddd_dynamic'],
    )
}}


{{ dynamic_table_secure_filter('dim_client_payment_statements_source') }}

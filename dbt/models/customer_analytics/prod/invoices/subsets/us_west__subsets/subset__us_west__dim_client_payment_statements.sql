-- subset__us_west__dim_client_payment_statements.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_invoices',
    tags = ['ddd', 'ddd_subset'],
    enabled = False
    )
}}


{{ dynamic_table_secure_filter('dim_client_payment_statements_source', 'us-west') }}

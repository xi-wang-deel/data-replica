-- subset__us_west__dim_work_invoices.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_invoices',
    tags = ['ddd', 'ddd_subset'],
    enabled = False
    )
}}


{{ dynamic_table_secure_filter('dim_work_invoices_source', 'us-west', ['invoice_id_internal', 'user_rates']) }}

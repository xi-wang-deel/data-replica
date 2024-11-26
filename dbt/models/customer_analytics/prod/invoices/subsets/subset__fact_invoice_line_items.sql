-- subset__fact_invoice_line_items.sql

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


{{ dynamic_table_secure_filter('fact_invoice_line_items_source', ['public_id', 'report_id']) }}

-- fact_invoice_line_items.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'invoices',
    tags = ['ddd'],
    secure = True
    )
}}

{{ ddd_secure_view_by_organization('subset__fact_invoice_line_items') }}

-- invoice_line_items__us_west.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'invoices_us_west',
    tags = ['ddd'],
    secure = True,
    alias = 'invoice_line_items',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__us_west__fact_invoice_line_items') }}

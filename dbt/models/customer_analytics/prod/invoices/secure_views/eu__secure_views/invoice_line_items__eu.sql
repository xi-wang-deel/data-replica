-- invoice_line_items__eu.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'invoices_eu',
    tags = ['ddd', 'ddd_secure'],
    secure = True,
    alias = 'invoice_line_items'
    )
}}

{{ ddd_secure_view_by_organization('subset__eu__fact_invoice_line_items') }}

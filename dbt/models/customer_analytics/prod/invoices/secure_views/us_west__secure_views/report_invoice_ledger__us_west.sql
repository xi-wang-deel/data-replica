-- report_invoice_ledger__us_west

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'invoices_us_west',
    tags = ['ddd'],
    secure = True,
    alias = 'report_invoice_ledger',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__us_west__report_invoice_ledger') }}
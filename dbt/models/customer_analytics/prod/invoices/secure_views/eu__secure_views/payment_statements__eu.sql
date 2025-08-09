-- payment_statements__eu.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'invoices_eu',
    tags = ['ddd'],
    secure = True,
    alias = 'payment_statements',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__eu__dim_client_payment_statements') }}

-- payment_statements__us_west.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'invoices_us_west',
    tags = ['ddd'],
    secure = True,
    alias = 'payment_statements',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__us_west__dim_client_payment_statements') }}

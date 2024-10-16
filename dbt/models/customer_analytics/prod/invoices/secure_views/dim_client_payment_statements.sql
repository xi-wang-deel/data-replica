-- dim_client_payment_statements.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'invoices',
    tags = ['ddd'],
    secure = True
    )
}}

{{ ddd_secure_view_by_organization('subset__dim_client_payment_statements') }}

-- invoices__eu.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'invoices_eu',
    tags = ['ddd'],
    secure = True,
    alias = 'invoices',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__eu__dim_work_invoices') }}

-- equity__eu.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'equity_eu',
    tags = ['ddd'],
    secure = True,
    alias = 'equity',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__eu__dim_equity') }}
